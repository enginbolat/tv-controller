import Foundation
import Security

/// The client certificate this app presents to the TV during pairing and on every remote session.
///
/// The pairing secret is hashed over the RSA public numbers of both certificates, so the modulus and
/// exponent must come out byte-for-byte the way the reference computes them in
/// `reference/androidtvremote2/src/androidtvremote2/pairing.py`:
/// the modulus as its unsigned big-endian bytes (no DER sign byte) and the exponent as `01 00 01`.
struct ClientIdentity {
    let identity: SecIdentity
    let certificate: SecCertificate

    private static let resourceName = "client"
    private static let resourceExtension = "p12"
    /// The PKCS#12 is shipped in the app bundle, so this passphrase only unwraps a file the
    /// device already has. It is not a secret; see the note in STEP2 follow-ups.
    private static let passphrase = "tvcontroller"

    /// Loads the device's per-install client identity from the Keychain, generating a fresh
    /// 2048-bit RSA keypair and self-signed certificate on first launch.
    static func loadOrCreate() throws -> ClientIdentity {
        if let existing = try loadFromKeychain() {
            return existing
        }
        return try createInKeychain()
    }

    private static func loadFromKeychain() throws -> ClientIdentity? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassIdentity,
            kSecAttrLabel as String: AppConstants.clientIdentityLabel,
            kSecReturnRef as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let rawIdentity = item else {
            throw IdentityError.importFailed(status)
        }
        let identity = rawIdentity as! SecIdentity
        var certificate: SecCertificate?
        let certStatus = SecIdentityCopyCertificate(identity, &certificate)
        guard certStatus == errSecSuccess, let certificate else {
            throw IdentityError.importFailed(certStatus)
        }
        return ClientIdentity(identity: identity, certificate: certificate)
    }

    private static func createInKeychain() throws -> ClientIdentity {
        let tag = Data(AppConstants.clientIdentityKeyTag.utf8)

        // Clean up any orphaned key or certificate left by an interrupted setup.
        SecItemDelete([
            kSecClass as String: kSecClassCertificate,
            kSecAttrLabel as String: AppConstants.clientIdentityLabel,
        ] as CFDictionary)
        SecItemDelete([
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: tag,
        ] as CFDictionary)

        let keyAttributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
            kSecAttrKeySizeInBits as String: 2048,
            kSecPrivateKeyAttrs as String: [
                kSecAttrIsPermanent as String: true,
                kSecAttrApplicationTag as String: tag,
                kSecAttrLabel as String: AppConstants.clientIdentityLabel,
                kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            ],
        ]

        var keyError: Unmanaged<CFError>?
        guard let privateKey = SecKeyCreateRandomKey(keyAttributes as CFDictionary, &keyError) else {
            throw IdentityError.keyGenerationFailed
        }

        let certificate = try SelfSignedCertificate.generate(
            commonName: AppConstants.clientName,
            privateKey: privateKey
        )

        let addCertQuery: [String: Any] = [
            kSecClass as String: kSecClassCertificate,
            kSecValueRef as String: certificate,
            kSecAttrLabel as String: AppConstants.clientIdentityLabel,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]
        let addStatus = SecItemAdd(addCertQuery as CFDictionary, nil)
        guard addStatus == errSecSuccess else {
            throw IdentityError.importFailed(addStatus)
        }

        guard let created = try loadFromKeychain() else {
            throw IdentityError.noIdentityInArchive
        }
        return created
    }

    static func loadFromBundle(_ bundle: Bundle = .main) throws -> ClientIdentity {
        guard let url = bundle.url(forResource: resourceName, withExtension: resourceExtension) else {
            throw IdentityError.missingBundleResource
        }
        return try load(pkcs12: try Data(contentsOf: url))
    }

    static func load(pkcs12 data: Data, passphrase: String = ClientIdentity.passphrase) throws -> ClientIdentity {
        var items: CFArray?
        let status = SecPKCS12Import(
            data as CFData,
            [kSecImportExportPassphrase as String: passphrase] as CFDictionary,
            &items
        )
        guard status == errSecSuccess else { throw IdentityError.importFailed(status) }

        guard let entries = items as? [[String: Any]],
              let first = entries.first,
              let rawIdentity = first[kSecImportItemIdentity as String]
        else {
            throw IdentityError.noIdentityInArchive
        }

        let identity = rawIdentity as! SecIdentity

        var certificate: SecCertificate?
        let certStatus = SecIdentityCopyCertificate(identity, &certificate)
        guard certStatus == errSecSuccess, let certificate else {
            throw IdentityError.importFailed(certStatus)
        }

        return ClientIdentity(identity: identity, certificate: certificate)
    }

    /// RSA public numbers of the client certificate, in the form the pairing hash consumes.
    func publicKeyNumbers() throws -> RSAPublicNumbers {
        try RSAPublicNumbers(certificate: certificate)
    }

    enum IdentityError: Error {
        case missingBundleResource
        case importFailed(OSStatus)
        case noIdentityInArchive
        case keyGenerationFailed
    }
}

/// Modulus and exponent of an RSA public key as unsigned big-endian bytes.
struct RSAPublicNumbers: Equatable {
    let modulus: Data
    let exponent: Data

    init(modulus: Data, exponent: Data) {
        self.modulus = modulus
        self.exponent = exponent
    }

    init(certificate: SecCertificate) throws {
        guard let key = SecCertificateCopyKey(certificate) else {
            throw Error.noPublicKey
        }
        var cfError: Unmanaged<CFError>?
        guard let der = SecKeyCopyExternalRepresentation(key, &cfError) as Data? else {
            throw cfError?.takeRetainedValue() ?? Error.noPublicKey as Swift.Error
        }
        self = try RSAPublicNumbers(pkcs1: der)
    }

    /// Parses a PKCS#1 `RSAPublicKey ::= SEQUENCE { modulus INTEGER, publicExponent INTEGER }`,
    /// which is what `SecKeyCopyExternalRepresentation` returns for an RSA key.
    init(pkcs1 der: Data) throws {
        var reader = DERReader(der)
        try reader.expectSequence()
        modulus = try reader.readIntegerBytes()
        exponent = try reader.readIntegerBytes()
    }

    enum Error: Swift.Error {
        case noPublicKey
        case malformedDER
    }
}

/// Just enough DER to read `SEQUENCE { INTEGER, INTEGER }`.
private struct DERReader {
    private let bytes: [UInt8]
    private var index = 0

    private static let sequenceTag: UInt8 = 0x30
    private static let integerTag: UInt8 = 0x02
    private static let longFormBit: UInt8 = 0x80

    init(_ data: Data) { bytes = Array(data) }

    mutating func expectSequence() throws {
        guard next() == DERReader.sequenceTag else { throw RSAPublicNumbers.Error.malformedDER }
        _ = try readLength()
    }

    /// Reads an INTEGER and strips the DER sign byte, so a 2048-bit modulus comes back as 256 bytes
    /// rather than 257. This is the leading-zero handling the reference relies on.
    mutating func readIntegerBytes() throws -> Data {
        guard next() == DERReader.integerTag else { throw RSAPublicNumbers.Error.malformedDER }
        let length = try readLength()
        guard index + length <= bytes.count else { throw RSAPublicNumbers.Error.malformedDER }

        var slice = Array(bytes[index..<(index + length)])
        index += length
        if slice.first == 0x00, slice.count > 1 { slice.removeFirst() }
        return Data(slice)
    }

    private mutating func next() -> UInt8? {
        guard index < bytes.count else { return nil }
        defer { index += 1 }
        return bytes[index]
    }

    private mutating func readLength() throws -> Int {
        guard let first = next() else { throw RSAPublicNumbers.Error.malformedDER }
        if first & DERReader.longFormBit == 0 { return Int(first) }

        let byteCount = Int(first & ~DERReader.longFormBit)
        guard byteCount > 0, byteCount <= MemoryLayout<Int>.size, index + byteCount <= bytes.count else {
            throw RSAPublicNumbers.Error.malformedDER
        }
        var value = 0
        for _ in 0..<byteCount {
            value = (value << 8) | Int(next()!)
        }
        return value
    }
}
