import Foundation
import Security

/// Remembers the SHA-256 fingerprint of each paired TV so later sessions can pin it.
/// Stored in the keychain rather than UserDefaults: it is the only thing standing between
/// us and a machine-in-the-middle on the local network.
nonisolated struct TVCertificateStore {
    private let service: String

    init(service: String = AppConstants.keychainService) {
        self.service = service
    }

    func fingerprint(for tvName: String) -> Data? {
        var result: AnyObject?
        let status = SecItemCopyMatching(query(for: tvName, returningData: true) as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    func save(_ fingerprint: Data, for tvName: String) throws {
        SecItemDelete(query(for: tvName) as CFDictionary)

        var attributes = query(for: tvName)
        attributes[kSecValueData as String] = fingerprint
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

        let status = SecItemAdd(attributes as CFDictionary, nil)
        guard status == errSecSuccess else { throw StoreError.keychain(status) }
    }

    func forget(_ tvName: String) {
        SecItemDelete(query(for: tvName) as CFDictionary)
    }

    private func query(for tvName: String, returningData: Bool = false) -> [String: Any] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: tvName,
        ]
        if returningData {
            query[kSecReturnData as String] = true
            query[kSecMatchLimit as String] = kSecMatchLimitOne
        }
        return query
    }

    enum StoreError: Error {
        case keychain(OSStatus)
    }
}
