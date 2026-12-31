import Foundation

/// Authenticated encryption for history at rest. AES-GCM is the chosen primitive.
/// Ed25519 is not used here: it signs, it does not encrypt.
protocol HistoryCipher: AnyObject {
    func seal(_ plaintext: Data) throws -> Data
    func open(_ sealed: Data) throws -> Data
}

final class AESGCMHistoryCipher: HistoryCipher {
    private let keyStore: KeychainKeyStore

    init(keyStore: KeychainKeyStore) {
        self.keyStore = keyStore
    }

    func seal(_ plaintext: Data) throws -> Data {
        _ = try keyStore.loadOrCreateKey()
        _ = plaintext
        throw ClipVaultError.notImplemented("AESGCMHistoryCipher.seal")
    }

    func open(_ sealed: Data) throws -> Data {
        _ = try keyStore.loadOrCreateKey()
        _ = sealed
        throw ClipVaultError.notImplemented("AESGCMHistoryCipher.open")
    }
}
