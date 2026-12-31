import Foundation

protocol HistoryStore: AnyObject {
    func loadItems() throws -> [ClipboardItem]
    func upsert(_ item: ClipboardItem, payload: Data) throws
    func payload(for id: UUID) throws -> Data
    func delete(id: UUID) throws
    func clearUnpinned() throws
    func applyRetention(now: Date) throws
}
