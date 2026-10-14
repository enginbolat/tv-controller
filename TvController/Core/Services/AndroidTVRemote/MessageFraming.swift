import Foundation

/// Every message on the wire is a protobuf varint length prefix followed by that many bytes.
/// Ported from `reference/androidtvremote2/src/androidtvremote2/base.py`.
enum MessageFraming {
    /// Bits of payload carried by one varint byte.
    private static let varintPayloadBits: UInt64 = 7
    /// Mask for the payload bits of a varint byte.
    private static let varintPayloadMask: UInt8 = 0x7F
    /// Set on every varint byte except the last.
    private static let varintContinuationBit: UInt8 = 0x80
    /// A 64-bit varint never needs more than 10 bytes.
    static let maxVarintLength = 10

    /// Length-prefixes `payload` so it can be written to the socket.
    static func encode(_ payload: Data) -> Data {
        var framed = varint(UInt64(payload.count))
        framed.append(payload)
        return framed
    }

    /// Encodes `value` as a protobuf base-128 varint.
    static func varint(_ value: UInt64) -> Data {
        var remainder = value
        var bytes = Data()
        repeat {
            var byte = UInt8(remainder & UInt64(varintPayloadMask))
            remainder >>= varintPayloadBits
            if remainder != 0 { byte |= varintContinuationBit }
            bytes.append(byte)
        } while remainder != 0
        return bytes
    }

    /// Reads a varint from the front of `bytes`.
    /// - Returns: the value and how many bytes it used, or `nil` if the varint is not fully buffered yet.
    /// - Throws: `FramingError.malformedVarint` when the prefix cannot be a valid varint.
    static func readVarint(from bytes: Data) throws -> (value: UInt64, byteCount: Int)? {
        var value: UInt64 = 0
        var shift: UInt64 = 0

        for (offset, byte) in bytes.enumerated() {
            if offset >= maxVarintLength { throw FramingError.malformedVarint }
            value |= UInt64(byte & varintPayloadMask) << shift
            if byte & varintContinuationBit == 0 {
                return (value, offset + 1)
            }
            shift += varintPayloadBits
        }
        // Ran out of buffered bytes mid-varint; wait for more.
        return nil
    }

    enum FramingError: Error, Equatable {
        case malformedVarint
        case messageTooLarge(UInt64)
    }
}

/// Accepts arbitrary chunks off the socket and hands back whole messages.
/// A chunk may hold part of a message, several messages, or split anywhere — including inside the varint.
struct MessageFramingDecoder {
    private var buffer = Data()
    private let maxMessageLength: Int

    init(maxMessageLength: Int = AppConstants.maxMessageLength) {
        self.maxMessageLength = maxMessageLength
    }

    var bufferedByteCount: Int { buffer.count }

    /// Appends `chunk` and returns every message that is now complete, in order.
    mutating func append(_ chunk: Data) throws -> [Data] {
        buffer.append(chunk)
        var messages: [Data] = []

        while !buffer.isEmpty {
            guard let (length, prefixLength) = try MessageFraming.readVarint(from: buffer) else {
                break // length prefix not fully received yet
            }
            guard length <= UInt64(maxMessageLength) else {
                throw MessageFraming.FramingError.messageTooLarge(length)
            }

            let end = prefixLength + Int(length)
            guard buffer.count >= end else {
                break // payload not fully received yet
            }

            messages.append(buffer.subdata(in: prefixLength..<end))
            buffer.removeSubrange(0..<end)
        }

        return messages
    }

    /// Drops everything buffered. Used after a framing error, when the stream cannot be resynchronized.
    mutating func reset() {
        buffer.removeAll(keepingCapacity: false)
    }
}
