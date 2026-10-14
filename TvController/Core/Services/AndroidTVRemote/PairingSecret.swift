import CryptoKit
import Foundation

/// Computes the pairing secret exactly the way the reference does in
/// `reference/androidtvremote2/src/androidtvremote2/pairing.py`:
///
/// ```python
/// h.update(bytes.fromhex(f"{client_modulus:X}"))
/// h.update(bytes.fromhex(f"0{client_exponent:X}"))
/// h.update(bytes.fromhex(f"{server_modulus:X}"))
/// h.update(bytes.fromhex(f"0{server_exponent:X}"))
/// h.update(bytes.fromhex(pairing_code[2:]))
/// ```
///
/// The reference hex-formats each number and converts back to bytes; feeding the unsigned
/// big-endian bytes straight in is the same thing, and does not break on a modulus whose
/// top nibble is zero.
enum PairingSecret {
    /// The TV always shows a 6 hex digit code.
    static let codeLength = 6
    /// The first byte of the code is a checksum over the hash, not part of the nonce.
    static let checksumHexLength = 2

    static func compute(
        code: String,
        client: RSAPublicNumbers,
        server: RSAPublicNumbers
    ) throws -> Data {
        let code = code.trimmingCharacters(in: .whitespaces).uppercased()
        guard code.count == codeLength else { throw PairingError.codeWrongLength }
        guard let codeBytes = Data(hexString: code) else { throw PairingError.codeNotHex }

        let nonce = codeBytes.dropFirst(checksumHexLength / 2)

        var hasher = SHA256()
        hasher.update(data: client.modulus)
        hasher.update(data: client.exponent)
        hasher.update(data: server.modulus)
        hasher.update(data: server.exponent)
        hasher.update(data: nonce)
        let digest = Data(hasher.finalize())

        // The TV derived the same digest; its first byte is what it printed as the leading hex pair.
        guard let expected = codeBytes.first, digest.first == expected else {
            throw PairingError.codeMismatch
        }
        return digest
    }

    enum PairingError: LocalizedError, Equatable {
        case codeWrongLength
        case codeNotHex
        case codeMismatch

        var errorDescription: String? {
            switch self {
            case .codeWrongLength: return L10n.Pairing.errorCodeLength
            case .codeNotHex: return L10n.Pairing.errorCodeHex
            case .codeMismatch: return L10n.Pairing.errorCodeMismatch
            }
        }
    }
}

extension Data {
    /// Parses an even-length hex string. Returns nil for odd lengths or non-hex characters.
    init?(hexString: String) {
        let characters = Array(hexString)
        guard characters.count.isMultiple(of: 2) else { return nil }

        var bytes = Data(capacity: characters.count / 2)
        for pair in stride(from: 0, to: characters.count, by: 2) {
            guard let byte = UInt8(String(characters[pair...(pair + 1)]), radix: 16) else { return nil }
            bytes.append(byte)
        }
        self = bytes
    }

    var hexString: String {
        map { String(format: "%02X", $0) }.joined()
    }
}
