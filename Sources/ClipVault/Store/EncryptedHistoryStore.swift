import Foundation

/// Encrypted on-disk history store. Scaffold keeps items in memory and leaves
/// AES-GCM file I/O for the next pass.
final class EncryptedHistoryStore: HistoryStore {
    /// Settled default. Eviction is oldest-first when this count is reached.
    /// Scaffold still uses the old time-based stub until retention is implemented.
    static let maxItemCount = 200
    static let maxFileBytes = 100_000_000

    private let cipher: HistoryCipher
    private let directory: URL
    private var items: [ClipboardItem] = []
    private var payloads: [UUID: Data] = [:]

    init(cipher: HistoryCipher, directory: URL = EncryptedHistoryStore.defaultDirectory()) {
        self.cipher = cipher
        self.directory = directory
    }

    static func defaultDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return base.appendingPathComponent("ClipVault", isDirectory: true)
    }

    func loadItems() throws -> [ClipboardItem] {
        items.sorted { $0.createdAt > $1.createdAt }
    }

    func upsert(_ item: ClipboardItem, payload: Data) throws {
        _ = cipher
        _ = directory
        if let index = items.firstIndex(where: { $0.contentHash == item.contentHash }) {
            items.remove(at: index)
        }
        items.insert(item, at: 0)
        payloads[item.id] = payload
    }

    func payload(for id: UUID) throws -> Data {
        guard let payload = payloads[id] else {
            throw ClipVaultError.notFound(id)
        }
        return payload
    }

    func delete(id: UUID) throws {
        items.removeAll { $0.id == id }
        payloads[id] = nil
    }

    func clearUnpinned() throws {
        let pinned = Set(items.filter(\.isPinned).map(\.id))
        items.removeAll { !$0.isPinned }
        payloads = payloads.filter { pinned.contains($0.key) }
    }

    func applyRetention(now: Date = Date()) throws {
        _ = now
        // Scaffold: oldest-first eviction at maxItemCount is not implemented yet.
    }
}
