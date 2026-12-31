import Foundation

/// Accepts arbitrary chunks off the socket and hands back whole ADB packets.
/// A chunk may split anywhere, including inside the 24-byte header.
struct AdbMessageDecoder {
    private var buffer = Data()
    private let maxPayloadLength: UInt32

    init(maxPayloadLength: UInt32 = AdbConstants.maxPayload) {
        self.maxPayloadLength = maxPayloadLength
    }

    var bufferedByteCount: Int { buffer.count }

    mutating func append(_ chunk: Data) throws -> [AdbMessage] {
        buffer.append(chunk)
        var messages: [AdbMessage] = []

        while buffer.count >= AdbMessage.headerLength {
            let rawCommand = readUInt32(at: 0)
            let arg0 = readUInt32(at: 4)
            let arg1 = readUInt32(at: 8)
            let length = readUInt32(at: 12)
            let magic = readUInt32(at: 20)

            guard rawCommand ^ 0xFFFF_FFFF == magic else {
                throw AdbMessage.DecodeError.badMagic(command: rawCommand, magic: magic)
            }
            guard length <= maxPayloadLength else {
                throw AdbMessage.DecodeError.payloadTooLarge(length)
            }
            guard let command = AdbCommand(rawValue: rawCommand) else {
                throw AdbMessage.DecodeError.unknownCommand(rawCommand)
            }

            let end = AdbMessage.headerLength + Int(length)
            guard buffer.count >= end else { break } // payload still arriving

            let payload = buffer.subdata(in: AdbMessage.headerLength..<end)
            buffer.removeSubrange(0..<end)
            messages.append(AdbMessage(command: command, arg0: arg0, arg1: arg1, payload: payload))
        }

        return messages
    }

    /// Drops everything buffered. Used after a bad magic, when the stream cannot be resynchronized.
    mutating func reset() {
        buffer.removeAll(keepingCapacity: false)
    }

    private func readUInt32(at offset: Int) -> UInt32 {
        let start = buffer.startIndex + offset
        return buffer[start..<(start + 4)].reversed().reduce(into: UInt32(0)) { value, byte in
            value = (value << 8) | UInt32(byte)
        }
    }
}

nonisolated enum AdbConstants {
    /// Port `adbd` listens on once network debugging is enabled.
    static let port: UInt16 = 5555
    /// Protocol version that introduced the 256 KiB payload and made the checksum optional.
    static let version: UInt32 = 0x0100_0001
    static let maxPayload: UInt32 = 256 * 1024
    /// Chunk size the sync service accepts for file data.
    static let syncChunkSize = 64 * 1024
    static let banner = "host::features=cmd,shell_v2"
    static let stagingDirectory = "/data/local/tmp"
    /// rw-r--r--, which is what `adb push` uses.
    static let pushedFileMode: UInt32 = 0o644
    static let logCategory = "ADB"
    static let keychainTag = "dev.enginbolat.TvController.adb-key"
    static let keySizeInBits = 2048
    /// adbd sends a 20-byte token, the size of a SHA-1 digest.
    static let authTokenLength = 20
    /// Appended to the public key and shown on the TV's authorisation dialog.
    static let keyLabel = "TvController@iPhone"
    /// adbd answers each handshake step itself.
    /// Opening the socket. A TV in standby never answers and never refuses.
    static let connectTimeout: Duration = .seconds(8)
    static let handshakeTimeout: Duration = .seconds(10)
    /// The authorisation dialog waits on a person, so give it room.
    static let authorizationTimeout: Duration = .seconds(120)
    /// A long-running stream may legitimately sit quiet, for instance a big install.
    static let streamIdleTimeout: Duration = .seconds(600)
    /// Bonjour types for Android 11+ wireless debugging.
    static let tlsPairingService = "_adb-tls-pairing._tcp"
    static let tlsConnectService = "_adb-tls-connect._tcp"
    static let tlsIdentityLabel = "dev.enginbolat.TvController.adb-tls-identity"
    static let tlsDiscoveryTimeout: Duration = .seconds(3)
    static let pairingTimeout: Duration = .seconds(15)
}
