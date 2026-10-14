import XCTest
@testable import TvController

/// Vector generated from the reference implementation's own hash
/// (`reference/androidtvremote2/src/androidtvremote2/pairing.py`) over fixed public numbers.
final class PairingSecretTests: XCTestCase {

    private let clientModulus = Data((0..<256).map { UInt8(0x80 + ($0 % 0x7F)) })
    private let serverModulus = Data((0..<256).map { UInt8(0xC0 ^ ($0 % 0xFF)) })
    private let exponent = Data([0x01, 0x00, 0x01])

    private let code = "E40000"
    private let expectedDigest = "E4D6D3B9D9BF9400AD6F4EAECC3AA3D0745E54B8D4582E66A5DF7A7E32B311B7"

    private var client: RSAPublicNumbers { RSAPublicNumbers(modulus: clientModulus, exponent: exponent) }
    private var server: RSAPublicNumbers { RSAPublicNumbers(modulus: serverModulus, exponent: exponent) }

    func testDigestMatchesReferenceImplementation() throws {
        let digest = try PairingSecret.compute(code: code, client: client, server: server)

        XCTAssertEqual(digest.hexString, expectedDigest)
        XCTAssertEqual(digest.count, 32)
    }

    func testAcceptsLowercaseCode() throws {
        let digest = try PairingSecret.compute(code: code.lowercased(), client: client, server: server)
        XCTAssertEqual(digest.hexString, expectedDigest)
    }

    /// The leading byte of the code is a checksum over the digest; a wrong one means the user
    /// mistyped, so we must not send a secret the TV will reject.
    func testRejectsCodeWithWrongChecksumByte() {
        XCTAssertThrowsError(try PairingSecret.compute(code: "FF0000", client: client, server: server)) {
            XCTAssertEqual($0 as? PairingSecret.PairingError, .codeMismatch)
        }
    }

    func testRejectsWrongLength() {
        for bad in ["", "ABC", "ABCDEFA"] {
            XCTAssertThrowsError(try PairingSecret.compute(code: bad, client: client, server: server)) {
                XCTAssertEqual($0 as? PairingSecret.PairingError, .codeWrongLength, bad)
            }
        }
    }

    func testRejectsNonHex() {
        XCTAssertThrowsError(try PairingSecret.compute(code: "ZZZZZZ", client: client, server: server)) {
            XCTAssertEqual($0 as? PairingSecret.PairingError, .codeNotHex)
        }
    }

    func testHexRoundTrip() {
        XCTAssertEqual(Data(hexString: "00FF10")?.hexString, "00FF10")
        XCTAssertNil(Data(hexString: "ABC"), "odd length must be rejected")
        XCTAssertNil(Data(hexString: "GG"))
    }
}
