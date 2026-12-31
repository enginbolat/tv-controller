#if !APP_STORE_BUILD
import Foundation
import Network
import OSLog
import Security

/// Performs Android 11+ wireless ADB pairing (`_adb-tls-pairing._tcp`) directly from iOS:
/// TLS 1.3 + RFC 5705 exported keying material + SPAKE25519 + AES-128-GCM PeerInfo exchange.
@MainActor
final class AdbPairingClient {
    enum PairingError: LocalizedError {
        case serviceNotFound
        case invalidCode
        case tlsExportFailed
        case protocolMismatch
        case authenticationFailed
        case connectionClosed

        var errorDescription: String? {
            switch self {
            case .serviceNotFound: return L10n.Adb.errorPairingNotFound
            case .invalidCode: return L10n.Adb.errorPairingCode
            case .tlsExportFailed, .protocolMismatch: return L10n.Adb.errorPairingFailed
            case .authenticationFailed: return L10n.Adb.errorPairingCodeWrong
            case .connectionClosed: return L10n.Adb.errorClosed
            }
        }
    }

    private static let packetVersion: UInt8 = 1
    private static let headerSize = 6
    private static let peerInfoSize = 8192
    private static let exportedKeySize = 64
    private static let exportedKeyLabel = "adb-label"
    private static let typeSpake2Msg: UInt8 = 0
    private static let typePeerInfo: UInt8 = 1
    private static let peerInfoRsaPubKey: UInt8 = 0

    private let host: NWEndpoint.Host
    private let port: NWEndpoint.Port
    private let key: AdbKey
    private let logger = Logger(subsystem: AppConstants.logSubsystem, category: AdbConstants.logCategory)

    private var connection: NWConnection?
    private var buffer = Data()

    init(host: NWEndpoint.Host, port: NWEndpoint.Port, key: AdbKey) {
        self.host = host
        self.port = port
        self.key = key
    }

    func pair(code: String) async throws {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count == 6, trimmed.allSatisfy(\.isNumber) else {
            throw PairingError.invalidCode
        }

        let identity = try key.tlsIdentity()
        let connection = makeTLSConnection(identity: identity)
        self.connection = connection
        defer {
            connection.cancel()
            self.connection = nil
        }

        try await withTimeout(AdbConstants.pairingTimeout) { @MainActor [self] in
            try await connect(connection)
            let exported = try exportKeyingMaterial(from: connection)
            var password = Data(trimmed.utf8)
            password.append(exported)

            let auth = try AdbPairingAuth(role: .client, password: password)

            // 1. Exchange SPAKE2 messages
            try await sendPacket(type: Self.typeSpake2Msg, payload: auth.ourMessage, over: connection)
            let (spakeType, theirSpake) = try await readPacket(over: connection)
            guard spakeType == Self.typeSpake2Msg else { throw PairingError.protocolMismatch }
            do {
                try auth.initCipher(theirMessage: theirSpake)
            } catch {
                throw PairingError.authenticationFailed
            }

            // 2. Exchange encrypted PeerInfo (8192 bytes)
            let ourPeerInfo = try buildPeerInfo()
            let encryptedPeerInfo = try auth.encrypt(ourPeerInfo)
            try await sendPacket(type: Self.typePeerInfo, payload: encryptedPeerInfo, over: connection)

            let (infoType, theirEncryptedInfo) = try await readPacket(over: connection)
            guard infoType == Self.typePeerInfo else { throw PairingError.protocolMismatch }
            do {
                let decrypted = try auth.decrypt(theirEncryptedInfo)
                guard decrypted.count == Self.peerInfoSize else {
                    throw PairingError.protocolMismatch
                }
            } catch let error as PairingError {
                throw error
            } catch {
                throw PairingError.authenticationFailed
            }

            logger.info("ADB wireless pairing succeeded with \(self.host.addressText ?? "TV", privacy: .public)")
        }
    }

    // MARK: - TLS

    private func makeTLSConnection(identity: SecIdentity) -> NWConnection {
        let tls = NWProtocolTLS.Options()
        sec_protocol_options_set_min_tls_protocol_version(tls.securityProtocolOptions, .TLSv13)
        if let secIdentity = sec_identity_create(identity) {
            sec_protocol_options_set_local_identity(tls.securityProtocolOptions, secIdentity)
        }
        sec_protocol_options_set_verify_block(tls.securityProtocolOptions, { _, _, completion in
            // ADB pairing uses ephemeral self-signed certs; authenticity comes from SPAKE2 + EKM.
            completion(true)
        }, .main)

        let params = NWParameters(tls: tls)
        return NWConnection(to: .hostPort(host: host, port: port), using: params)
    }

    private func connect(_ connection: NWConnection) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            var resumed = false
            let finish: (Result<Void, Error>) -> Void = { result in
                guard !resumed else { return }
                resumed = true
                continuation.resume(with: result)
            }
            connection.stateUpdateHandler = { state in
                switch state {
                case .ready: finish(.success(()))
                case .failed(let error): finish(.failure(error))
                case .cancelled: finish(.failure(PairingError.connectionClosed))
                default: break
                }
            }
            connection.start(queue: .main)
        }
    }

    private func exportKeyingMaterial(from connection: NWConnection) throws -> Data {
        guard let metadata = connection.metadata(definition: NWProtocolTLS.definition) as? NWProtocolTLS.Metadata else {
            throw PairingError.tlsExportFailed
        }
        // AOSP passes `sizeof("adb-label")` = 10 bytes (including trailing NUL).
        let labelBytes = Data(Self.exportedKeyLabel.utf8) + Data([0x00])
        let exported: dispatch_data_t? = labelBytes.withUnsafeBytes { raw in
            guard let base = raw.bindMemory(to: CChar.self).baseAddress else { return nil }
            return sec_protocol_metadata_create_secret(
                metadata.securityProtocolMetadata,
                labelBytes.count,
                base,
                Self.exportedKeySize
            )
        }
        guard let exported else { throw PairingError.tlsExportFailed }
        return Data(exported as AnyObject as! NSData)
    }

    // MARK: - Framing

    private func buildPeerInfo() throws -> Data {
        var peerInfo = Data(count: Self.peerInfoSize)
        peerInfo[0] = Self.peerInfoRsaPubKey
        let pubKey = try key.authPublicKeyPayload()
        let copyLen = min(pubKey.count, Self.peerInfoSize - 1)
        peerInfo.replaceSubrange(1..<(1 + copyLen), with: pubKey.prefix(copyLen))
        return peerInfo
    }

    private func sendPacket(type: UInt8, payload: Data, over connection: NWConnection) async throws {
        var frame = Data(capacity: Self.headerSize + payload.count)
        frame.append(Self.packetVersion)
        frame.append(type)
        var lengthBE = UInt32(payload.count).bigEndian
        withUnsafeBytes(of: &lengthBE) { frame.append(contentsOf: $0) }
        frame.append(payload)

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            connection.send(content: frame, completion: .contentProcessed { error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume() }
            })
        }
    }

    private func readPacket(over connection: NWConnection) async throws -> (UInt8, Data) {
        let header = try await readExactly(Self.headerSize, over: connection)
        guard header[0] == Self.packetVersion else { throw PairingError.protocolMismatch }
        let type = header[1]
        let length = header.subdata(in: 2..<6).withUnsafeBytes {
            UInt32(bigEndian: $0.load(as: UInt32.self))
        }
        guard length > 0, length <= UInt32(Self.peerInfoSize * 2) else {
            throw PairingError.protocolMismatch
        }
        let payload = try await readExactly(Int(length), over: connection)
        return (type, payload)
    }

    private func readExactly(_ count: Int, over connection: NWConnection) async throws -> Data {
        while buffer.count < count {
            let chunk: Data = try await withCheckedThrowingContinuation { continuation in
                connection.receive(minimumIncompleteLength: 1, maximumLength: 16 * 1024) { data, _, isComplete, error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else if let data, !data.isEmpty {
                        continuation.resume(returning: data)
                    } else if isComplete {
                        continuation.resume(throwing: PairingError.connectionClosed)
                    } else {
                        continuation.resume(returning: Data())
                    }
                }
            }
            if chunk.isEmpty { throw PairingError.connectionClosed }
            buffer.append(chunk)
        }
        let out = Data(buffer.prefix(count))
        buffer.removeFirst(count)
        return out
    }
}
#endif
