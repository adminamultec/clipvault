import Foundation

/// Loads or creates the history data key from the login Keychain.
/// Settled decision: Keychain-only. Generate a random key at first launch.
/// No user-set password fallback. If the Keychain entry is lost, history is unrecoverable.
/// A normal reinstall keeps the Keychain entry, so history survives.
/// Scaffold only: the real implementation will store a 256-bit key, this-device-only.
final class KeychainKeyStore {
    static let service = "app.clipvault.history"
    static let account = "history-data-key"

    func loadOrCreateKey() throws -> Data {
        throw ClipVaultError.notImplemented("KeychainKeyStore.loadOrCreateKey")
    }
}
