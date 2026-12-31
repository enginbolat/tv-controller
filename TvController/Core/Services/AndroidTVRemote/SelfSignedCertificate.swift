import Foundation
import Security

/// Builds a self-signed X.509v3 certificate for an RSA private key using pure DER encoding.
///
/// Mirrors `reference/androidtvremote2/src/androidtvremote2/certificate_generator.py`:
/// RSA 2048, SHA-256, serial 1000, ten-year validity, `CA:TRUE, pathlen:0`, and a
/// `subjectAltName` matching the common name.
nonisolated enum SelfSignedCertificate {
    enum GenerationError: Error {
        case publicKeyExtractionFailed
        case signingFailed(Error?)
        case invalidCertificateData
    }

    static func generate(
        commonName: String,
        privateKey: SecKey,
        validDays: Int = 3650,
        serialNumber: UInt64 = 1000,
        now: Date = Date()
    ) throws -> SecCertificate {
        let der = try generateDER(
            commonName: commonName,
            privateKey: privateKey,
            validDays: validDays,
            serialNumber: serialNumber,
            now: now
        )
        guard let certificate = SecCertificateCreateWithData(nil, der as CFData) else {
            throw GenerationError.invalidCertificateData
        }
        return certificate
    }

    static func generateDER(
        commonName: String,
        privateKey: SecKey,
        validDays: Int = 3650,
        serialNumber: UInt64 = 1000,
        now: Date = Date()
    ) throws -> Data {
        guard let publicKey = SecKeyCopyPublicKey(privateKey) else {
            throw GenerationError.publicKeyExtractionFailed
        }
        var exportError: Unmanaged<CFError>?
        guard let pkcs1PublicKey = SecKeyCopyExternalRepresentation(publicKey, &exportError) as Data? else {
            throw GenerationError.publicKeyExtractionFailed
        }

        let sha256WithRSA = DER.sequence([
            DER.oid([1, 2, 840, 113549, 1, 1, 11]),
            DER.null(),
        ])

        let rsaEncryption = DER.sequence([
            DER.oid([1, 2, 840, 113549, 1, 1, 1]),
            DER.null(),
        ])

        let name = DER.sequence([
            DER.set([
                DER.sequence([
                    DER.oid([2, 5, 4, 3]), // commonName
                    DER.utf8String(commonName),
                ])
            ])
        ])

        let notBefore = now.addingTimeInterval(-60 * 60)
        let notAfter = now.addingTimeInterval(TimeInterval(validDays) * 24 * 60 * 60)
        let validity = DER.sequence([
            DER.time(notBefore),
            DER.time(notAfter),
        ])

        let spki = DER.sequence([
            rsaEncryption,
            DER.bitString(pkcs1PublicKey),
        ])

        // basicConstraints = CA:TRUE, pathlen:0
        let basicConstraints = DER.sequence([
            DER.oid([2, 5, 29, 19]),
            DER.octetString(
                DER.sequence([
                    DER.boolean(true),
                    DER.integer(0),
                ])
            ),
        ])

        // subjectAltName = DNS:<commonName> (tag [2] IMPLICIT IA5String = 0x82)
        let subjectAltName = DER.sequence([
            DER.oid([2, 5, 29, 17]),
            DER.octetString(
                DER.sequence([
                    DER.tlv(tag: 0x82, value: Data(commonName.utf8))
                ])
            ),
        ])

        let extensions = DER.explicitTag(3, DER.sequence([basicConstraints, subjectAltName]))

        let tbsCertificate = DER.sequence([
            DER.explicitTag(0, DER.integer(2)), // X.509 v3
            DER.integer(serialNumber),
            sha256WithRSA,
            name,
            validity,
            name,
            spki,
            extensions,
        ])

        var signError: Unmanaged<CFError>?
        guard let signature = SecKeyCreateSignature(
            privateKey,
            .rsaSignatureMessagePKCS1v15SHA256,
            tbsCertificate as CFData,
            &signError
        ) as Data? else {
            throw GenerationError.signingFailed(signError?.takeRetainedValue())
        }

        return DER.sequence([
            tbsCertificate,
            sha256WithRSA,
            DER.bitString(signature),
        ])
    }
}

/// Minimal ASN.1 DER encoder covering only the tags needed for an X.509v3 certificate.
private nonisolated enum DER {
    static func tlv(tag: UInt8, value: Data) -> Data {
        var out = Data([tag])
        out.append(encodeLength(value.count))
        out.append(value)
        return out
    }

    static func sequence(_ items: [Data]) -> Data {
        tlv(tag: 0x30, value: items.reduce(into: Data(), +=))
    }

    static func set(_ items: [Data]) -> Data {
        tlv(tag: 0x31, value: items.reduce(into: Data(), +=))
    }

    static func explicitTag(_ number: UInt8, _ inner: Data) -> Data {
        tlv(tag: 0xA0 | number, value: inner)
    }

    static func boolean(_ value: Bool) -> Data {
        tlv(tag: 0x01, value: Data([value ? 0xFF : 0x00]))
    }

    static func integer(_ value: UInt64) -> Data {
        var bytes: [UInt8] = []
        var remaining = value
        repeat {
            bytes.insert(UInt8(remaining & 0xFF), at: 0)
            remaining >>= 8
        } while remaining > 0
        if let first = bytes.first, first & 0x80 != 0 {
            bytes.insert(0x00, at: 0)
        }
        return tlv(tag: 0x02, value: Data(bytes))
    }

    static func bitString(_ bytes: Data) -> Data {
        var value = Data([0x00]) // zero unused bits
        value.append(bytes)
        return tlv(tag: 0x03, value: value)
    }

    static func octetString(_ bytes: Data) -> Data {
        tlv(tag: 0x04, value: bytes)
    }

    static func null() -> Data {
        Data([0x05, 0x00])
    }

    static func utf8String(_ string: String) -> Data {
        tlv(tag: 0x0C, value: Data(string.utf8))
    }

    static func oid(_ components: [UInt32]) -> Data {
        precondition(components.count >= 2)
        var bytes = Data([UInt8(components[0] * 40 + components[1])])
        for component in components.dropFirst(2) {
            bytes.append(contentsOf: base128(component))
        }
        return tlv(tag: 0x06, value: bytes)
    }

    static func time(_ date: Date) -> Data {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let year = calendar.component(.year, from: date)

        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)

        if year >= 1950 && year <= 2049 {
            formatter.dateFormat = "yyMMddHHmmss'Z'"
            return tlv(tag: 0x17, value: Data(formatter.string(from: date).utf8)) // UTCTime
        } else {
            formatter.dateFormat = "yyyyMMddHHmmss'Z'"
            return tlv(tag: 0x18, value: Data(formatter.string(from: date).utf8)) // GeneralizedTime
        }
    }

    private static func encodeLength(_ length: Int) -> Data {
        if length < 0x80 {
            return Data([UInt8(length)])
        }
        var bytes: [UInt8] = []
        var remaining = length
        while remaining > 0 {
            bytes.insert(UInt8(remaining & 0xFF), at: 0)
            remaining >>= 8
        }
        return Data([0x80 | UInt8(bytes.count)] + bytes)
    }

    private static func base128(_ value: UInt32) -> [UInt8] {
        var chunks: [UInt8] = [UInt8(value & 0x7F)]
        var remaining = value >> 7
        while remaining > 0 {
            chunks.insert(UInt8((remaining & 0x7F) | 0x80), at: 0)
            remaining >>= 7
        }
        return chunks
    }
}
