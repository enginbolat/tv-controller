import XCTest
@testable import TvController

/// `adbd` rejects a malformed public key without saying why, so the arithmetic is pinned
/// against values computed independently for a fixed modulus. The encoder was additionally
/// checked byte-for-byte against a real `~/.android/adbkey.pub` produced by `adb` itself.
final class AndroidPublicKeyTests: XCTestCase {

    /// Deterministic 2048-bit odd modulus. Not a real RSA key; it exercises the maths.
    private let modulusHex = "8B30557A9FC4E90E33587DA2C7EC11365B80A5CAEF14395E83A8CDF2173C6186ABD0F51A3F6489AED3F81D42678CB1D6FB20456A8FB4D9FE23486D92B7DC01264B7095BADF04294E7398BDE2072C51769BC0E50A2F54799EC3E80D32577CA1C6EB10355A7FA4C9EE13385D82A7CCF1163B6085AACFF4193E6388ADD2F71C41668BB0D5FA1F44698EB3D8FD22476C91B6DB00254A6F94B9DE03284D7297BCE1062B50759ABFE4092E53789DC2E70C31567BA0C5EA0F34597EA3C8ED12375C81A6CBF0153A5F84A9CEF3183D6287ACD1F61B40658AAFD4F91E43688DB2D7FC21466B90B5DAFF24496E93B8DD02274C7196BBE0052A4F7499BEE3082D52779CC1E7"
    private let expectedN0inv: UInt32 = 398016041
    private let expectedRRHex = "3660F19E5AC576768E99D4B7893692B7C8C632441B475249E52733C0858F04C21D70AD1A900B912F5F474A8B0ECB0FBF1F10A9892985A66E2D5066E03DB80768725BBEDFCA3F925FC895605273D992BA1363984D20903EA654F73F0E0969D3B52D058915FF3445A4ACF56D85425020FEDD67A42C753BF7F78D4EAF54CEEC1AC05A79235D62CB833A9222E3B16C7843BCBF8F5D64250CEA8945B194655B62BEA7E7999CD0228299B39D0F5A1B0139E9A470D6CFDBB6D1AD74DDA8DF2E5A47DCC6027A6CDEB968CF0BADD40C65658FE5BB2B72E3448964A92080ABF96E5E4CB1A7F122DE1FF42B09CB5BF2CC800FDEEE4EA5362DAF0BC2BD9BB417925A43CF9D48"
    private let expectedBlobBase64 = "QAAAACk+uRfnwZx3Ui0I476ZdE8qBeC7lnFMJwLduJNuSST/2rWQa0Yh/NeyjWhDHvnUr4plQBv20ayHYj0Y886phF86FfDLpoFcNxLtyKN+WTQP6sWge1YxDOfCnXhTLgnkv5p1UCsG4byXck0oA965lG9KJQDbtpFsRyL92LOOaUQf+tWwi2ZBHPfSrYhjPhn0z6qFYDsW8cyngl04E+7JpH9aNRDrxqF8VzIN6MOeeVQvCuXAm3ZRLAfivZhzTikE37qVcEsmAdy3km1II/7ZtI9qRSD71rGMZ0Id+NOuiWQ/GvXQq4ZhPBfyzaiDXjkU78qlgFs2EezHon1YMw7pxJ96VTCLSJ3PQ1qSF7SbvcILry02pU7u3g+AzPJbywkr9B/eIvGnsUxebvmrgCCpZIlE43Iru+WPZWUM1K0Lz2i53mx6AsbcR1ou36jddK3RttvP1nCk6TkBG1oPnbOZgiLQnJnnp75iW2WUsUWJ6gwlZF2Pv7xDeGyx4yKSOoPLYl0jeVrAGuzOVK9Ojff3O3UspGfd/iBQQoVt9aykRTT/FYkFLbXTaQkOP/dUpj6QIE2YYxO6ktlzUmCVyF+SP8rfvltyaAe4PeBmUC1upoUpiakQH78Pyw6LSkdfL5ELkBqtcB3CBI+FwDMn5UlSRxtEMsbIt5I2ibfUmY52dsVanvFgNgEAAQA="

    private var modulus: Data { Data(hexString: modulusHex)! }
    private let exponent = Data([0x01, 0x00, 0x01])

    func testModulusFixtureIs2048Bits() {
        XCTAssertEqual(modulus.count, AndroidPublicKey.modulusBytes)
    }

    /// -(n^-1) mod 2^32, via Newton's iteration on the low word.
    func testN0inv() {
        XCTAssertEqual(AndroidPublicKey.n0inv(modulus: modulus), expectedN0inv)
    }

    /// Multiplying by the result must give 1 modulo 2^32, by definition.
    func testN0invIsTheNegatedInverse() {
        let low = modulus.suffix(4).reduce(into: UInt32(0)) { \/opt/homebrew/bin/zsh = (\/opt/homebrew/bin/zsh << 8) | UInt32(\) }
        let n0inv = AndroidPublicKey.n0inv(modulus: modulus)
        XCTAssertEqual(low &* (0 &- n0inv), 1)
    }

    /// R^2 mod n with R = 2^2048.
    func testMontgomeryRR() {
        XCTAssertEqual(AndroidPublicKey.montgomeryRR(modulus: modulus).hexString, expectedRRHex)
    }

    func testMontgomeryRRIsAlwaysBelowTheModulus() {
        let rr = [UInt8](AndroidPublicKey.montgomeryRR(modulus: modulus))
        let n = [UInt8](modulus)
        XCTAssertTrue(zip(rr, n).first { \/opt/homebrew/bin/zsh != \ }.map { \/opt/homebrew/bin/zsh < \ } ?? false,
                      "rr must be reduced modulo n")
    }

    func testEncodedBlobLayout() throws {
        let blob = try XCTUnwrap(AndroidPublicKey.encode(modulus: modulus, exponent: exponent))

        XCTAssertEqual(blob.count, AndroidPublicKey.encodedLength)
        XCTAssertEqual(Array(blob[0..<4]), [64, 0, 0, 0], "modulus_size_words, little-endian")
        XCTAssertEqual(Array(blob[8..<264]), Array(modulus.reversed()), "modulus is little-endian")
        XCTAssertEqual(Array(blob[520..<524]), [0x01, 0x00, 0x01, 0x00], "exponent 65537")
        XCTAssertEqual(blob.base64EncodedString(), expectedBlobBase64)
    }

    func testAuthPayloadIsBase64PlusLabelPlusNUL() throws {
        let payload = try XCTUnwrap(AndroidPublicKey.authPayload(
            modulus: modulus, exponent: exponent, label: "TvController@iPhone"
        ))

        XCTAssertEqual(payload.last, 0, "adbd expects a NUL terminator")
        XCTAssertEqual(String(decoding: payload.dropLast(), as: UTF8.self),
                       "\(expectedBlobBase64) TvController@iPhone")
    }

    func testRejectsKeySizeOtherThan2048() {
        XCTAssertNil(AndroidPublicKey.encode(modulus: Data(repeating: 1, count: 128), exponent: exponent))
        XCTAssertNil(AndroidPublicKey.encode(modulus: Data(repeating: 1, count: 512), exponent: exponent))
    }
}
