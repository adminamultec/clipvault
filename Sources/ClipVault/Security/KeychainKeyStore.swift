import CryptoKit
import Foundation
import Security

protocol HistoryKeyStoring: AnyObject {
    func loadOrCreateKey() throws -> SymmetricKey
}

/// Keychain-only history key. A random 256-bit key is created at first launch
/// and stored in the login Keychain. There is no password fallback.
final class KeychainKeyStore: HistoryKeyStoring {
    static let service = "app.clipvault.history"
    static let account = "history-data-key"

    func loadOrCreateKey() throws -> SymmetricKey {
        if let existing = try readKey() {
            return SymmetricKey(data: existing)
        }
        let key = SymmetricKey(size: .bits256)
        let data = key.withUnsafeBytes { Data($0) }
        try saveKey(data)
        return key
    }

    private func readKey() throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.service,
            kSecAttrAccount as String: Self.account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess, let data = item as? Data, data.count == 32 else {
            throw ClipVaultError.keychain(status)
        }
        return data
    }

    private func saveKey(_ data: Data) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.service,
            kSecAttrAccount as String: Self.account,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            kSecValueData as String: data
        ]
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw ClipVaultError.keychain(status)
        }
    }
}

final class InMemoryKeyStore: HistoryKeyStoring {
    private var key: SymmetricKey?

    func loadOrCreateKey() throws -> SymmetricKey {
        if let key {
            return key
        }
        let created = SymmetricKey(size: .bits256)
        key = created
        return created
    }
}
