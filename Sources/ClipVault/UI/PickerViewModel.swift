import AppKit
import Foundation
import SwiftUI

@MainActor
final class PickerViewModel: ObservableObject {
    @Published var query = ""
    @Published var items: [ClipboardItem] = []
    @Published var selectedID: UUID?
    @Published var thumbnails: [UUID: NSImage] = [:]

    private let store: HistoryStore

    init(store: HistoryStore) {
        self.store = store
    }

    var filteredItems: [ClipboardItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return items }
        return items.filter {
            $0.previewText.localizedCaseInsensitiveContains(trimmed)
                || $0.searchText.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var selectedItem: ClipboardItem? {
        filteredItems.first(where: { $0.id == selectedID }) ?? filteredItems.first
    }

    func reload() {
        items = (try? store.loadItems()) ?? []
        if selectedID == nil || !items.contains(where: { $0.id == selectedID }) {
            selectedID = items.first?.id
        }
        loadThumbnails()
    }

    func moveSelection(_ delta: Int) {
        let list = filteredItems
        guard !list.isEmpty else { return }
        let current = list.firstIndex(where: { $0.id == selectedItem?.id }) ?? 0
        let next = min(max(current + delta, 0), list.count - 1)
        selectedID = list[next].id
    }

    func deleteSelected() {
        guard let id = selectedItem?.id else { return }
        try? store.delete(id: id)
        reload()
    }

    private func loadThumbnails() {
        var next: [UUID: NSImage] = [:]
        for item in items where item.kind == .image || item.kind == .pdf || item.kind == .file {
            if let data = try? store.thumbnail(for: item.id), let image = NSImage(data: data) {
                next[item.id] = image
            }
        }
        thumbnails = next
    }
}
