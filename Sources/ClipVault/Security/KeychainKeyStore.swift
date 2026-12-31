import Foundation

/// Loads or creates the history data key from the login Keychain.
/// Scaffold only: the real implementation will store a 256-bit key, this-device-only.
final class KeychainKeyStore {
    static let service = "app.clipvault.history"
    static let account = "history-data-key"

    func loadOrCreateKey() throws -> Data {
        throw ClipVaultError.notImplemented("KeychainKeyStore.loadOrCreateKey")
    }
}
