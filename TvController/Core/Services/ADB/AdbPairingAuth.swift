#if !APP_STORE_BUILD
import CryptoKit
import Foundation

/// Swift wrapper around BoringSSL's SPAKE25519 + HKDF-SHA256 + AES-128-GCM matching AOSP's
/// `packages/modules/adb/pairing_auth/pairing_auth.cpp` and `aes_128_gcm.cpp` byte-for-byte.
nonisolated final class AdbPairingAuth {
    enum Role {
        case client
        case server
    }

    enum AuthError: Error, Equatable {
        case contextCreationFailed
        case messageGenerationFailed
        case invalidPeerMessage
        case cipherNotInitialized
        case encryptionFailed
        case decryptionFailed
    }

    // Note: AOSP uses `sizeof(kClientName)` / `sizeof(kServerName)` which INCLUDES the trailing NUL byte.
    private static let clientName = Data("adb pair client\0".utf8)
    private static let serverName = Data("adb pair server\0".utf8)
    // Note: AOSP uses `sizeof(info) - 1` which EXCLUDES the trailing NUL byte.
    private static let hkdfInfo = Data("adb pairing_auth aes-128-gcm key".utf8)
    private static let aesKeyLength = 16
    private static let gcmNonceLength = 12
    private static let gcmTagLength = 16

    private var ctx: OpaquePointer?
    private var symmetricKey: SymmetricKey?
    private var encSequence: UInt64 = 0
    private var decSequence: UInt64 = 0
    private(set) var ourMessage = Data()

    init(role: Role, password: Data) throws {
        let spakeRole: spake2_role_t = role == .client ? spake2_role_alice : spake2_role_bob
        let myName = role == .client ? Self.clientName : Self.serverName
        let theirName = role == .client ? Self.serverName : Self.clientName

        let created: OpaquePointer? = myName.withUnsafeBytes { myPtr in
            theirName.withUnsafeBytes { theirPtr in
                SPAKE2_CTX_new(
                    spakeRole,
                    myPtr.bindMemory(to: UInt8.self).baseAddress,
                    myName.count,
                    theirPtr.bindMemory(to: UInt8.self).baseAddress,
                    theirName.count
                )
            }
        }
        guard let created else { throw AuthError.contextCreationFailed }
        self.ctx = created

        var msg = Data(count: Int(SPAKE2_MAX_MSG_SIZE))
        var msgLen: Int = 0
        let status: Int32 = msg.withUnsafeMutableBytes { outPtr in
            password.withUnsafeBytes { pwPtr in
                SPAKE2_generate_msg(
                    created,
                    outPtr.bindMemory(to: UInt8.self).baseAddress,
                    &msgLen,
                    Int(SPAKE2_MAX_MSG_SIZE),
                    pwPtr.bindMemory(to: UInt8.self).baseAddress,
                    password.count
                )
            }
        }
        guard status == 1, msgLen > 0 else { throw AuthError.messageGenerationFailed }
        ourMessage = msg.prefix(msgLen)
    }

    deinit {
        if let ctx {
            SPAKE2_CTX_free(ctx)
        }
    }

    func initCipher(theirMessage: Data) throws {
        guard let ctx else { throw AuthError.contextCreationFailed }
        guard !theirMessage.isEmpty, theirMessage.count <= Int(SPAKE2_MAX_MSG_SIZE) else {
            throw AuthError.invalidPeerMessage
        }

        var keyMaterial = Data(count: Int(SPAKE2_MAX_KEY_SIZE))
        var keyLen: Int = 0
        let status: Int32 = keyMaterial.withUnsafeMutableBytes { outPtr in
            theirMessage.withUnsafeBytes { inPtr in
                SPAKE2_process_msg(
                    ctx,
                    outPtr.bindMemory(to: UInt8.self).baseAddress,
                    &keyLen,
                    Int(SPAKE2_MAX_KEY_SIZE),
                    inPtr.bindMemory(to: UInt8.self).baseAddress,
                    theirMessage.count
                )
            }
        }
        guard status == 1, keyLen > 0 else { throw AuthError.invalidPeerMessage }

        let ikm = SymmetricKey(data: keyMaterial.prefix(keyLen))
        symmetricKey = HKDF<SHA256>.deriveKey(
            inputKeyMaterial: ikm,
            salt: Data(),
            info: Self.hkdfInfo,
            outputByteCount: Self.aesKeyLength
        )
    }

    func encrypt(_ plaintext: Data) throws -> Data {
        guard let symmetricKey else { throw AuthError.cipherNotInitialized }
        let nonce = try AES.GCM.Nonce(data: makeNonce(sequence: encSequence))
        let sealed = try AES.GCM.seal(plaintext, using: symmetricKey, nonce: nonce)
        encSequence += 1
        var out = Data()
        out.reserveCapacity(sealed.ciphertext.count + sealed.tag.count)
        out.append(sealed.ciphertext)
        out.append(sealed.tag)
        return out
    }

    func decrypt(_ ciphertextWithTag: Data) throws -> Data {
        guard let symmetricKey else { throw AuthError.cipherNotInitialized }
        guard ciphertextWithTag.count >= Self.gcmTagLength else {
            throw AuthError.decryptionFailed
        }
        let split = ciphertextWithTag.count - Self.gcmTagLength
        let ciphertext = ciphertextWithTag.prefix(split)
        let tag = ciphertextWithTag.suffix(Self.gcmTagLength)
        let nonce = try AES.GCM.Nonce(data: makeNonce(sequence: decSequence))
        let box = try AES.GCM.SealedBox(nonce: nonce, ciphertext: ciphertext, tag: tag)
        let plaintext = try AES.GCM.open(box, using: symmetricKey)
        decSequence += 1
        return plaintext
    }

    private func makeNonce(sequence: UInt64) -> Data {
        var nonce = Data(count: Self.gcmNonceLength)
        var le = sequence.littleEndian
        withUnsafeBytes(of: &le) { bytes in
            nonce.replaceSubrange(0..<8, with: bytes)
        }
        return nonce
    }
}
#endif
