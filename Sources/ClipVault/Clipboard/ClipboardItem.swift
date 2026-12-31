import Foundation

enum ClipboardItemKind: String, Codable, Sendable {
    case text
    case richText
    case link
    case image
    case pdf
    case file
}

struct ClipboardItem: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var kind: ClipboardItemKind
    var createdAt: Date
    var previewText: String
    var searchText: String
    var isPinned: Bool
    var contentHash: String
    var byteCount: Int

    init(
        id: UUID = UUID(),
        kind: ClipboardItemKind,
        createdAt: Date = Date(),
        previewText: String,
        searchText: String? = nil,
        isPinned: Bool = false,
        contentHash: String,
        byteCount: Int
    ) {
        self.id = id
        self.kind = kind
        self.createdAt = createdAt
        self.previewText = previewText
        self.searchText = searchText ?? previewText
        self.isPinned = isPinned
        self.contentHash = contentHash
        self.byteCount = byteCount
    }
}

struct StoredRepresentation: Codable, Sendable {
    var type: String
    var data: Data
}

struct ClipPayload: Codable, Sendable {
    var representations: [StoredRepresentation]
    var fileNames: [String]
}
