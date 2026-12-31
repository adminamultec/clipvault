import CryptoKit
import Foundation

/// Encrypted on-disk history. Metadata, payloads, and thumbnails are AES-GCM sealed.
final class EncryptedHistoryStore: HistoryStore {
    static let maxItemCount = 200
    static let maxFileBytes = 100_000_000

    private let cipher: HistoryCipher
    private let directory: URL
    private let fileManager: FileManager
    private var items: [ClipboardItem] = []

    init(
        cipher: HistoryCipher,
        directory: URL = EncryptedHistoryStore.defaultDirectory(),
        fileManager: FileManager = .default
    ) {
        self.cipher = cipher
        self.directory = directory
        self.fileManager = fileManager
        try? prepareDirectory()
        try? loadFromDisk()
    }

    static func defaultDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return base.appendingPathComponent("ClipVault", isDirectory: true)
    }

    func loadItems() throws -> [ClipboardItem] {
        items.sorted { $0.createdAt > $1.createdAt }
    }

    func upsert(item: ClipboardItem, payload: ClipPayload, thumbnail: Data?) throws {
        if let existing = items.first(where: { $0.contentHash == item.contentHash }) {
            try delete(id: existing.id)
        }

        var stored = item
        stored.createdAt = Date()
        try writeSealed(payload, to: payloadURL(for: stored.id))
        if let thumbnail {
            try writeSealed(thumbnail, to: thumbnailURL(for: stored.id))
        }
        items.insert(stored, at: 0)
        try applyRetention()
        try persistIndex()
    }

    func payload(for id: UUID) throws -> ClipPayload {
        try readSealed(ClipPayload.self, from: payloadURL(for: id))
    }

    func thumbnail(for id: UUID) throws -> Data? {
        let url = thumbnailURL(for: id)
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        return try cipher.open(Data(contentsOf: url))
    }

    func delete(id: UUID) throws {
        items.removeAll { $0.id == id }
        try? fileManager.removeItem(at: payloadURL(for: id))
        try? fileManager.removeItem(at: thumbnailURL(for: id))
        try persistIndex()
    }

    func clearHistory() throws {
        items.removeAll()
        if fileManager.fileExists(atPath: directory.path) {
            try fileManager.removeItem(at: directory)
        }
        try prepareDirectory()
        try persistIndex()
    }

    func applyRetention() throws {
        let ordered = items.sorted { $0.createdAt > $1.createdAt }
        guard ordered.count > Self.maxItemCount else {
            items = ordered
            return
        }

        var kept: [ClipboardItem] = []
        var evicted: [ClipboardItem] = []
        for item in ordered {
            if kept.count < Self.maxItemCount {
                kept.append(item)
            } else {
                evicted.append(item)
            }
        }

        // Prefer keeping pinned items: if a newer unpinned item filled the cap,
        // swap the oldest unpinned kept item out for a pinned overflow item.
        var keptPinnedAware = kept
        for pinned in evicted where pinned.isPinned {
            if let index = keptPinnedAware.lastIndex(where: { !$0.isPinned }) {
                evicted.append(keptPinnedAware.remove(at: index))
                keptPinnedAware.append(pinned)
            }
        }

        let keptIDs = Set(keptPinnedAware.map(\.id))
        for item in items where !keptIDs.contains(item.id) {
            try? fileManager.removeItem(at: payloadURL(for: item.id))
            try? fileManager.removeItem(at: thumbnailURL(for: item.id))
        }
        items = keptPinnedAware.sorted { $0.createdAt > $1.createdAt }
    }

    private func prepareDirectory() throws {
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        try fileManager.createDirectory(at: payloadsDirectory, withIntermediateDirectories: true)
        try fileManager.createDirectory(at: thumbnailsDirectory, withIntermediateDirectories: true)
    }

    private func loadFromDisk() throws {
        let url = indexURL
        guard fileManager.fileExists(atPath: url.path) else {
            items = []
            return
        }
        do {
            items = try readSealed([ClipboardItem].self, from: url)
        } catch {
            // Lost or unreadable Keychain key: history is unrecoverable, start fresh.
            try clearHistory()
        }
    }

    private func persistIndex() throws {
        try prepareDirectory()
        try writeSealed(items, to: indexURL)
    }

    private func writeSealed<T: Encodable>(_ value: T, to url: URL) throws {
        let encoded = try JSONEncoder.clipVault.encode(value)
        let sealed = try cipher.seal(encoded)
        try sealed.write(to: url, options: .atomic)
    }

    private func writeSealed(_ data: Data, to url: URL) throws {
        let sealed = try cipher.seal(data)
        try sealed.write(to: url, options: .atomic)
    }

    private func readSealed<T: Decodable>(_ type: T.Type, from url: URL) throws -> T {
        let sealed = try Data(contentsOf: url)
        let opened = try cipher.open(sealed)
        return try JSONDecoder.clipVault.decode(type, from: opened)
    }

    private var indexURL: URL { directory.appendingPathComponent("index.sealed") }
    private var payloadsDirectory: URL { directory.appendingPathComponent("payloads", isDirectory: true) }
    private var thumbnailsDirectory: URL { directory.appendingPathComponent("thumbnails", isDirectory: true) }

    private func payloadURL(for id: UUID) -> URL {
        payloadsDirectory.appendingPathComponent("\(id.uuidString).sealed")
    }

    private func thumbnailURL(for id: UUID) -> URL {
        thumbnailsDirectory.appendingPathComponent("\(id.uuidString).sealed")
    }
}

extension JSONEncoder {
    static let clipVault: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
}

extension JSONDecoder {
    static let clipVault: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}

enum ContentHasher {
    static func hash(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
