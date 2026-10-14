import Foundation

/// Encodes an RSA public key the way `adbd` expects it in an `AUTH RSAPUBLICKEY` payload.
///
/// This is not DER. `system/core/libcrypto_utils/android_pubkey.c` defines a packed struct
/// that mirrors the Montgomery form the bootloader verifier uses:
///
///     uint32 modulus_size_words   // always 64 for a 2048-bit key
///     uint32 n0inv                // -(n^-1) mod 2^32
///     uint8  modulus[256]         // little-endian
///     uint8  rr[256]              // R^2 mod n, R = 2^2048, little-endian
///     uint32 exponent             // 65537
///
/// 524 bytes, base64-encoded, followed by a space and a `user@host` label.
enum AndroidPublicKey {
    static let modulusBytes = 256
    static let modulusWords = UInt32(modulusBytes / 4)
    static let encodedLength = 4 + 4 + modulusBytes + modulusBytes + 4

    /// The full `AUTH RSAPUBLICKEY` payload, including the trailing NUL `adbd` expects.
    static func authPayload(modulus: Data, exponent: Data, label: String) -> Data? {
        guard let blob = encode(modulus: modulus, exponent: exponent) else { return nil }
        var payload = Data("\(blob.base64EncodedString()) \(label)".utf8)
        payload.append(0)
        return payload
    }

    /// The 524-byte struct. `modulus` and `exponent` are unsigned big-endian, as
    /// `RSAPublicNumbers` produces them.
    static func encode(modulus: Data, exponent: Data) -> Data? {
        guard modulus.count == modulusBytes else { return nil }
        let exponentValue = exponent.reduce(into: UInt32(0)) { $0 = ($0 << 8) | UInt32($1) }

        var blob = Data(capacity: encodedLength)
        blob.appendLittleEndian(modulusWords)
        blob.appendLittleEndian(n0inv(modulus: modulus))
        blob.append(Data(modulus.reversed()))              // little-endian
        blob.append(Data(montgomeryRR(modulus: modulus).reversed()))
        blob.appendLittleEndian(exponentValue)
        return blob
    }

    /// `-(n^-1) mod 2^32`, computed on the low word alone.
    /// Newton's iteration doubles the number of correct bits each round, and the seed is
    /// already correct modulo 8 for any odd modulus, so five rounds cover 32 bits.
    static func n0inv(modulus: Data) -> UInt32 {
        let low = modulus.suffix(4).reduce(into: UInt32(0)) { $0 = ($0 << 8) | UInt32($1) }
        var inverse = low
        for _ in 0..<5 {
            inverse = inverse &* (2 &- low &* inverse)
        }
        return 0 &- inverse
    }

    /// `R^2 mod n` where `R = 2^2048`, i.e. `2^4096 mod n`, as 256 big-endian bytes.
    /// Doubling with a conditional subtract keeps every intermediate below `n`, so no
    /// general big-integer division is needed.
    static func montgomeryRR(modulus: Data) -> Data {
        var value = [UInt8](repeating: 0, count: modulusBytes)
        value[modulusBytes - 1] = 1 // value = 1
        let n = [UInt8](modulus)

        for _ in 0..<(modulusBytes * 8 * 2) {
            let overflowed = value.doubleInPlace()
            if overflowed || value.isGreaterOrEqual(to: n) {
                value.subtractInPlace(n)
            }
        }
        return Data(value)
    }
}

// MARK: - Fixed-width big-endian helpers

private extension [UInt8] {
    /// Doubles in place, returning true when the value overflowed the fixed width.
    mutating func doubleInPlace() -> Bool {
        var carry: UInt8 = 0
        for index in stride(from: count - 1, through: 0, by: -1) {
            let doubled = UInt16(self[index]) << 1 | UInt16(carry)
            self[index] = UInt8(doubled & 0xFF)
            carry = UInt8(doubled >> 8)
        }
        return carry != 0
    }

    func isGreaterOrEqual(to other: [UInt8]) -> Bool {
        for index in indices where self[index] != other[index] {
            return self[index] > other[index]
        }
        return true
    }

    mutating func subtractInPlace(_ other: [UInt8]) {
        var borrow: Int16 = 0
        for index in stride(from: count - 1, through: 0, by: -1) {
            let difference = Int16(self[index]) - Int16(other[index]) - borrow
            self[index] = UInt8(bitPattern: Int8(truncatingIfNeeded: difference))
            borrow = difference < 0 ? 1 : 0
        }
    }
}

private extension Data {
    mutating func appendLittleEndian(_ value: UInt32) {
        Swift.withUnsafeBytes(of: value.littleEndian) { append(contentsOf: $0) }
    }
}
