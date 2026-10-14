import XCTest
@testable import TvController

/// Lengths called out in STEP2 Task 2.
private let interestingLengths = [0, 1, 127, 128, 300, 16384]

final class MessageFramingTests: XCTestCase {

    private func payload(ofLength length: Int) -> Data {
        Data((0..<length).map { UInt8($0 % 251) })
    }

    func testRoundTripForInterestingLengths() throws {
        for length in interestingLengths {
            let message = payload(ofLength: length)
            var decoder = MessageFramingDecoder()
            let decoded = try decoder.append(MessageFraming.encode(message))

            XCTAssertEqual(decoded, [message], "length \(length)")
            XCTAssertEqual(decoder.bufferedByteCount, 0, "length \(length) left bytes buffered")
        }
    }

    func testVarintMatchesProtobufEncoding() {
        XCTAssertEqual(MessageFraming.varint(0), Data([0x00]))
        XCTAssertEqual(MessageFraming.varint(1), Data([0x01]))
        XCTAssertEqual(MessageFraming.varint(127), Data([0x7F]))
        XCTAssertEqual(MessageFraming.varint(128), Data([0x80, 0x01]))
        XCTAssertEqual(MessageFraming.varint(300), Data([0xAC, 0x02]))
        XCTAssertEqual(MessageFraming.varint(16384), Data([0x80, 0x80, 0x01]))
    }

    /// The split must be allowed to land inside the varint itself.
    func testMessageSplitAcrossThreeChunks() throws {
        let message = payload(ofLength: 16384)
        let framed = MessageFraming.encode(message)
        var decoder = MessageFramingDecoder()

        XCTAssertEqual(try decoder.append(framed.prefix(2)), [])
        XCTAssertEqual(try decoder.append(framed.dropFirst(2).prefix(5000)), [])
        XCTAssertEqual(try decoder.append(framed.dropFirst(5002)), [message])
        XCTAssertEqual(decoder.bufferedByteCount, 0)
    }

    func testSeveralMessagesInOneChunkWithTrailingPartial() throws {
        let alpha = Data("alpha".utf8)
        let beta = Data("beta".utf8)
        let gamma = MessageFraming.encode(Data("gamma".utf8))

        var chunk = MessageFraming.encode(alpha)
        chunk.append(MessageFraming.encode(beta))
        chunk.append(gamma.prefix(3))

        var decoder = MessageFramingDecoder()
        XCTAssertEqual(try decoder.append(chunk), [alpha, beta])
        XCTAssertEqual(try decoder.append(gamma.dropFirst(3)), [Data("gamma".utf8)])
    }

    func testEmptyChunkYieldsNothing() throws {
        var decoder = MessageFramingDecoder()
        XCTAssertEqual(try decoder.append(Data()), [])
    }

    func testMalformedVarintThrows() {
        var decoder = MessageFramingDecoder()
        XCTAssertThrowsError(try decoder.append(Data(repeating: 0xFF, count: 11))) { error in
            XCTAssertEqual(error as? MessageFraming.FramingError, .malformedVarint)
        }
    }

    func testOversizedLengthThrows() {
        var decoder = MessageFramingDecoder()
        let tooLong = UInt64(AppConstants.maxMessageLength) + 1
        XCTAssertThrowsError(try decoder.append(MessageFraming.varint(tooLong))) { error in
            XCTAssertEqual(error as? MessageFraming.FramingError, .messageTooLarge(tooLong))
        }
    }
}
