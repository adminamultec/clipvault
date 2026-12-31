import Foundation

protocol HistoryStore: AnyObject {
    func loadItems() throws -> [ClipboardItem]
    func upsert(item: ClipboardItem, payload: ClipPayload, thumbnail: Data?) throws
    func payload(for id: UUID) throws -> ClipPayload
    func thumbnail(for id: UUID) throws -> Data?
    func delete(id: UUID) throws
    func clearHistory() throws
    func applyRetention() throws
}
