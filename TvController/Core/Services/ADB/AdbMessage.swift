import Foundation

/// One ADB packet: a fixed 24-byte header followed by an optional payload.
///
/// Every header field is a little-endian UInt32:
///   command, arg0, arg1, data_length, data_checksum, magic
/// where `magic == command ^ 0xFFFFFFFF`, which is how a desynchronised stream is caught.
struct AdbMessage: Equatable {
    let command: AdbCommand
    let arg0: UInt32
    let arg1: UInt32
    let payload: Data

    init(command: AdbCommand, arg0: UInt32 = 0, arg1: UInt32 = 0, payload: Data = Data()) {
        self.command = command
        self.arg0 = arg0
        self.arg1 = arg1
        self.payload = payload
    }

    static let headerLength = 24

    /// Despite the field name this is a plain sum of the payload bytes, not a CRC.
    /// `adbd` stopped checking it once the connection version reached 0x01000001, but
    /// sending the real value keeps older devices happy.
    static func checksum(of payload: Data) -> UInt32 {
        payload.reduce(into: UInt32(0)) { sum, byte in sum &+= UInt32(byte) }
    }

    func encoded() -> Data {
        var out = Data(capacity: AdbMessage.headerLength + payload.count)
        out.appendLittleEndian(command.rawValue)
        out.appendLittleEndian(arg0)
        out.appendLittleEndian(arg1)
        out.appendLittleEndian(UInt32(payload.count))
        out.appendLittleEndian(AdbMessage.checksum(of: payload))
        out.appendLittleEndian(command.rawValue ^ 0xFFFF_FFFF)
        out.append(payload)
        return out
    }

    /// Payload interpreted as the NUL-terminated string ADB uses for banners and services.
    var payloadString: String {
        let bytes = payload.prefix { $0 != 0 }
        return String(decoding: bytes, as: UTF8.self)
    }
}

/// The ADB command words, each four ASCII bytes read little-endian.
enum AdbCommand: UInt32, CaseIterable {
    case sync = 0x434E_5953 // SYNC
    case connect = 0x4E58_4E43 // CNXN
    case auth = 0x4854_5541 // AUTH
    case open = 0x4E45_504F // OPEN
    case okay = 0x5941_4B4F // OKAY
    case close = 0x4553_4C43 // CLSE
    case write = 0x4554_5257 // WRTE
    case startTLS = 0x534C_5453 // STLS

    /// The four-letter name as `adb` itself prints it in traces.
    var name: String {
        String(decoding: Swift.withUnsafeBytes(of: rawValue.littleEndian) { Data($0) }, as: UTF8.self)
    }
}

extension AdbMessage {
    enum DecodeError: Error, Equatable {
        case badMagic(command: UInt32, magic: UInt32)
        case unknownCommand(UInt32)
        case payloadTooLarge(UInt32)
    }
}

private extension Data {
    mutating func appendLittleEndian(_ value: UInt32) {
        Swift.withUnsafeBytes(of: value.littleEndian) { append(contentsOf: $0) }
    }
}
