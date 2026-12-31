import CryptoKit
import Foundation

protocol HistoryCipher: AnyObject {
    func seal(_ plaintext: Data) throws -> Data
    func open(_ sealed: Data) throws -> Data
}

/// AES-GCM authenticated encryption for history at rest.
final class AESGCMHistoryCipher: HistoryCipher {
    private let keyStore: HistoryKeyStoring

    init(keyStore: HistoryKeyStoring) {
        self.keyStore = keyStore
    }

    func seal(_ plaintext: Data) throws -> Data {
        let key = try keyStore.loadOrCreateKey()
        let box = try AES.GCM.seal(plaintext, using: key)
        guard let combined = box.combined else {
            throw ClipVaultError.encryptionFailed
        }
        return combined
    }

    func open(_ sealed: Data) throws -> Data {
        let key = try keyStore.loadOrCreateKey()
        let box = try AES.GCM.SealedBox(combined: sealed)
        return try AES.GCM.open(box, using: key)
    }
}
