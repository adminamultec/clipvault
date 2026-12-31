import Foundation

enum ClipboardItemKind: String, Codable, Sendable {
    case text
    case richText
    case link
    case image
    case file
}

/// One history row. Payload bytes live in the encrypted store, not in this value.
struct ClipboardItem: Identifiable, Codable, Hashable, Sendable {
    var id: UUID
    var kind: ClipboardItemKind
    var createdAt: Date
    var previewText: String
    var thumbnailRelativePath: String?
    var isPinned: Bool
    var contentHash: String

    init(
        id: UUID = UUID(),
        kind: ClipboardItemKind,
        createdAt: Date = Date(),
        previewText: String,
        thumbnailRelativePath: String? = nil,
        isPinned: Bool = false,
        contentHash: String
    ) {
        self.id = id
        self.kind = kind
        self.createdAt = createdAt
        self.previewText = previewText
        self.thumbnailRelativePath = thumbnailRelativePath
        self.isPinned = isPinned
        self.contentHash = contentHash
    }
}
