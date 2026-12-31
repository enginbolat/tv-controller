import Foundation
import Security

/// The RSA identity this app presents to `adbd`.
///
/// Generated on first use and kept in the Keychain, so the TV's "Allow debugging?"
/// dialog is answered once and remembered. The TV stores the key's fingerprint, which
/// is why the key must never be regenerated casually.
struct AdbKey {
    private let privateKey: SecKey

    /// Shown on the TV's authorisation dialog, so it should be recognisable.
    private let label: String

    init(privateKey: SecKey, label: String = AdbConstants.keyLabel) {
        self.privateKey = privateKey
        self.label = label
    }

    /// Loads the stored key, generating one the first time.
    static func loadOrCreate(tag: String = AdbConstants.keychainTag) throws -> AdbKey {
        if let existing = try load(tag: tag) { return AdbKey(privateKey: existing) }
        return AdbKey(privateKey: try create(tag: tag))
    }

    static func load(tag: String) throws -> SecKey? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: Data(tag.utf8),
            kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
            kSecReturnRef as String: true,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        switch status {
        case errSecSuccess:
            return (item as! SecKey)
        case errSecItemNotFound:
            return nil
        default:
            throw AdbKeyError.keychain(status)
        }
    }

    private static func create(tag: String) throws -> SecKey {
        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
            kSecAttrKeySizeInBits as String: AdbConstants.keySizeInBits,
            kSecPrivateKeyAttrs as String: [
                kSecAttrIsPermanent as String: true,
                kSecAttrApplicationTag as String: Data(tag.utf8),
                kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
            ],
        ]
        var error: Unmanaged<CFError>?
        guard let key = SecKeyCreateRandomKey(attributes as CFDictionary, &error) else {
            throw error?.takeRetainedValue() ?? AdbKeyError.generationFailed
        }
        return key
    }

    /// Deletes the stored key. The TV will then prompt again on the next connection.
    static func forget(tag: String = AdbConstants.keychainTag) {
        SecItemDelete([
            kSecClass as String: kSecClassCertificate,
            kSecAttrLabel as String: AdbConstants.tlsIdentityLabel,
        ] as CFDictionary)
        SecItemDelete([
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: Data(tag.utf8),
            kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
        ] as CFDictionary)
    }

    /// Returns a `SecIdentity` pairing this RSA key with a self-signed X.509 certificate
    /// stored in the Keychain, used as the client TLS identity for Android 11+ wireless ADB.
    func tlsIdentity() throws -> SecIdentity {
        if let existing = try loadTlsIdentity() { return existing }

        let certificate = try SelfSignedCertificate.generate(
            commonName: label,
            privateKey: privateKey
        )
        SecItemDelete([
            kSecClass as String: kSecClassCertificate,
            kSecAttrLabel as String: AdbConstants.tlsIdentityLabel,
        ] as CFDictionary)

        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassCertificate,
            kSecValueRef as String: certificate,
            kSecAttrLabel as String: AdbConstants.tlsIdentityLabel,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
        ]
        let status = SecItemAdd(addQuery as CFDictionary, nil)
        guard status == errSecSuccess else { throw AdbKeyError.keychain(status) }

        guard let identity = try loadTlsIdentity() else {
            throw AdbKeyError.generationFailed
        }
        return identity
    }

    private func loadTlsIdentity() throws -> SecIdentity? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassIdentity,
            kSecAttrLabel as String: AdbConstants.tlsIdentityLabel,
            kSecReturnRef as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let raw = item else {
            throw AdbKeyError.keychain(status)
        }
        return (raw as! SecIdentity)
    }

    // MARK: - AUTH

    /// Signs the 20-byte `AUTH TOKEN`.
    ///
    /// `adbd` verifies it with `RSA_verify(NID_sha1, ...)`, so the token is treated as a
    /// SHA-1 digest that is already computed: PKCS#1 v1.5 padding plus the SHA-1 DigestInfo
    /// prefix, and no further hashing. That is exactly `.rsaSignatureDigestPKCS1v15SHA1`.
    func signature(forToken token: Data) throws -> Data {
        guard token.count == AdbConstants.authTokenLength else {
            throw AdbKeyError.unexpectedTokenLength(token.count)
        }
        var error: Unmanaged<CFError>?
        guard let signature = SecKeyCreateSignature(
            privateKey, .rsaSignatureDigestPKCS1v15SHA1, token as CFData, &error
        ) as Data? else {
            throw error?.takeRetainedValue() ?? AdbKeyError.signingFailed
        }
        return signature
    }

    /// The `AUTH RSAPUBLICKEY` payload that makes the TV show its authorisation dialog.
    func authPublicKeyPayload() throws -> Data {
        guard let publicKey = SecKeyCopyPublicKey(privateKey) else {
            throw AdbKeyError.noPublicKey
        }
        var error: Unmanaged<CFError>?
        guard let der = SecKeyCopyExternalRepresentation(publicKey, &error) as Data? else {
            throw error?.takeRetainedValue() ?? AdbKeyError.noPublicKey
        }
        let numbers = try RSAPublicNumbers(pkcs1: der)

        guard let payload = AndroidPublicKey.authPayload(
            modulus: numbers.modulus, exponent: numbers.exponent, label: label
        ) else {
            throw AdbKeyError.unsupportedKeySize(numbers.modulus.count * 8)
        }
        return payload
    }

    enum AdbKeyError: LocalizedError, Equatable {
        case keychain(OSStatus)
        case generationFailed
        case signingFailed
        case noPublicKey
        case unexpectedTokenLength(Int)
        case unsupportedKeySize(Int)

        var errorDescription: String? {
            switch self {
            case .unsupportedKeySize(let bits):
                return L10n.Adb.errorKeySize(bits)
            default:
                return L10n.Adb.errorKey
            }
        }
    }
}
