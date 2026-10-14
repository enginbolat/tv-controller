import XCTest
@testable import TvController

final class ClientIdentityTests: XCTestCase {

    func testLoadsIdentityFromAppBundle() throws {
        let identity = try ClientIdentity.loadFromBundle(.main)
        XCTAssertNotNil(SecCertificateCopySubjectSummary(identity.certificate))
    }

    /// The pairing hash feeds the modulus in as raw unsigned bytes, so a 2048-bit key must be
    /// exactly 256 bytes with the DER sign byte removed.
    func testModulusIs256BytesWithoutSignByte() throws {
        let numbers = try ClientIdentity.loadFromBundle(.main).publicKeyNumbers()

        XCTAssertEqual(numbers.modulus.count, 256)
        XCTAssertGreaterThanOrEqual(try XCTUnwrap(numbers.modulus.first), 0x80)
    }

    func testExponentIs65537() throws {
        let numbers = try ClientIdentity.loadFromBundle(.main).publicKeyNumbers()
        XCTAssertEqual(numbers.exponent, Data([0x01, 0x00, 0x01]))
    }

    func testStripsLeadingZeroFromDERInteger() throws {
        // SEQUENCE { INTEGER 0x00FF, INTEGER 0x010001 }
        let der = Data([0x30, 0x0B, 0x02, 0x02, 0x00, 0xFF, 0x02, 0x03, 0x01, 0x00, 0x01])
        let numbers = try RSAPublicNumbers(pkcs1: der)

        XCTAssertEqual(numbers.modulus, Data([0xFF]))
        XCTAssertEqual(numbers.exponent, Data([0x01, 0x00, 0x01]))
    }

    func testKeepsASingleZeroByte() throws {
        // SEQUENCE { INTEGER 0, INTEGER 1 }
        let der = Data([0x30, 0x06, 0x02, 0x01, 0x00, 0x02, 0x01, 0x01])
        let numbers = try RSAPublicNumbers(pkcs1: der)

        XCTAssertEqual(numbers.modulus, Data([0x00]))
        XCTAssertEqual(numbers.exponent, Data([0x01]))
    }

    func testRejectsMalformedDER() {
        XCTAssertThrowsError(try RSAPublicNumbers(pkcs1: Data([0x31, 0x00])))
    }

    func testRejectsWrongPassphrase() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "client", withExtension: "p12"))
        let data = try Data(contentsOf: url)
        XCTAssertThrowsError(try ClientIdentity.load(pkcs12: data, passphrase: "wrong"))
    }
}
