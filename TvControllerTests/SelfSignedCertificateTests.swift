import XCTest
import Security
@testable import TvController

final class SelfSignedCertificateTests: XCTestCase {

    func testGeneratesValid2048BitCertificate() throws {
        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
            kSecAttrKeySizeInBits as String: 2048,
        ]
        var error: Unmanaged<CFError>?
        let privateKey = try XCTUnwrap(SecKeyCreateRandomKey(attributes as CFDictionary, &error))

        let cert = try SelfSignedCertificate.generate(
            commonName: AppConstants.clientName,
            privateKey: privateKey
        )

        XCTAssertEqual(SecCertificateCopySubjectSummary(cert) as String?, AppConstants.clientName)

        let numbers = try RSAPublicNumbers(certificate: cert)
        XCTAssertEqual(numbers.modulus.count, 256)
        XCTAssertGreaterThanOrEqual(try XCTUnwrap(numbers.modulus.first), 0x80)
        XCTAssertEqual(numbers.exponent, Data([0x01, 0x00, 0x01]))
    }
}
