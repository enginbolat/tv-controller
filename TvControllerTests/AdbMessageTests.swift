import XCTest
@testable import TvController

final class AdbMessageTests: XCTestCase {

    // MARK: - Header layout

    /// Each command is four ASCII letters read little-endian; getting one wrong
    /// desynchronises the whole stream, so pin every value.
    func testCommandWordsSpellTheirNames() {
        let expected: [(AdbCommand, String)] = [
            (.sync, "SYNC"), (.connect, "CNXN"), (.auth, "AUTH"), (.open, "OPEN"),
            (.okay, "OKAY"), (.close, "CLSE"), (.write, "WRTE"), (.startTLS, "STLS"),
        ]
        for (command, name) in expected {
            XCTAssertEqual(command.name, name)
        }
        XCTAssertEqual(AdbCommand.allCases.count, expected.count, "a new command needs a test")
    }

    func testEncodedHeaderMatchesTheWireFormat() throws {
        let banner = Data(AdbConstants.banner.utf8)
        let message = AdbMessage(
            command: .connect,
            arg0: AdbConstants.version,
            arg1: AdbConstants.maxPayload,
            payload: banner
        )
        let bytes = [UInt8](message.encoded())

        XCTAssertEqual(bytes.count, AdbMessage.headerLength + banner.count)
        XCTAssertEqual(Array(bytes[0..<4]), Array("CNXN".utf8))
        XCTAssertEqual(Array(bytes[12..<16]), [UInt8(banner.count), 0, 0, 0])

        let magic = bytes[20..<24].enumerated().reduce(UInt32(0)) { $0 | UInt32($1.element) << (8 * $1.offset) }
        XCTAssertEqual(magic, AdbCommand.connect.rawValue ^ 0xFFFF_FFFF)
    }

    /// Named data_crc32 on the wire, but it is a plain byte sum.
    func testChecksumSumsBytes() {
        XCTAssertEqual(AdbMessage.checksum(of: Data()), 0)
        XCTAssertEqual(AdbMessage.checksum(of: Data([1, 2, 3])), 6)
        XCTAssertEqual(AdbMessage.checksum(of: Data(repeating: 0xFF, count: 4)), 1020)
    }

    func testPayloadStringStopsAtNUL() {
        var payload = Data("device::ro.product.name=tv".utf8)
        payload.append(0)
        XCTAssertEqual(AdbMessage(command: .connect, payload: payload).payloadString,
                       "device::ro.product.name=tv")
    }

    // MARK: - Decoding

    func testRoundTripForEmptySmallAndMaximumPayloads() throws {
        for size in [0, 1, 1024, Int(AdbConstants.maxPayload)] {
            let message = AdbMessage(
                command: .write, arg0: 7, arg1: 9,
                payload: Data((0..<size).map { UInt8($0 % 251) })
            )
            var decoder = AdbMessageDecoder()

            XCTAssertEqual(try decoder.append(message.encoded()), [message], "size \(size)")
            XCTAssertEqual(decoder.bufferedByteCount, 0, "size \(size)")
        }
    }

    /// The split is allowed to land inside the 24-byte header.
    func testPacketSplitAcrossThreeChunks() throws {
        let message = AdbMessage(command: .write, arg0: 1, arg1: 2,
                                 payload: Data(repeating: 0xAB, count: 5000))
        let wire = message.encoded()
        var decoder = AdbMessageDecoder()

        XCTAssertEqual(try decoder.append(wire.prefix(10)), [])
        XCTAssertEqual(try decoder.append(wire.dropFirst(10).prefix(2000)), [])
        XCTAssertEqual(try decoder.append(wire.dropFirst(2010)), [message])
    }

    func testSeveralPacketsInOneChunkWithTrailingPartial() throws {
        let okay = AdbMessage(command: .okay, arg0: 1, arg1: 2)
        let close = AdbMessage(command: .close, arg0: 3, arg1: 4)
        let write = AdbMessage(command: .write, arg0: 5, arg1: 6, payload: Data("hi".utf8))

        var chunk = okay.encoded()
        chunk.append(close.encoded())
        chunk.append(write.encoded().prefix(14))

        var decoder = AdbMessageDecoder()
        XCTAssertEqual(try decoder.append(chunk), [okay, close])
        XCTAssertEqual(try decoder.append(write.encoded().dropFirst(14)), [write])
    }

    func testBadMagicThrows() {
        var corrupt = [UInt8](AdbMessage(command: .okay).encoded())
        corrupt[20] ^= 0xFF

        var decoder = AdbMessageDecoder()
        XCTAssertThrowsError(try decoder.append(Data(corrupt))) { error in
            guard case AdbMessage.DecodeError.badMagic = error else {
                return XCTFail("expected badMagic, got \(error)")
            }
        }
    }

    func testOversizedPayloadThrows() {
        var header = [UInt8](AdbMessage(command: .write).encoded())
        header.replaceSubrange(12..<16, with: [0xFF, 0xFF, 0xFF, 0xFF])

        var decoder = AdbMessageDecoder()
        XCTAssertThrowsError(try decoder.append(Data(header))) { error in
            guard case AdbMessage.DecodeError.payloadTooLarge = error else {
                return XCTFail("expected payloadTooLarge, got \(error)")
            }
        }
    }

    func testUnknownCommandThrows() {
        var bogus = Data()
        let command: UInt32 = 0xDEAD_BEEF
        for value in [command, 0, 0, 0, 0, command ^ 0xFFFF_FFFF] {
            withUnsafeBytes(of: value.littleEndian) { bogus.append(contentsOf: $0) }
        }

        var decoder = AdbMessageDecoder()
        XCTAssertThrowsError(try decoder.append(bogus)) { error in
            XCTAssertEqual(error as? AdbMessage.DecodeError, .unknownCommand(command))
        }
    }
}
