import SwiftUI

/// Mixed chronological picker: image thumbnails and text snippets in one time-ordered list.
struct PickerView: View {
    let store: HistoryStore
    @State private var query = ""
    @State private var items: [ClipboardItem] = PickerView.previewItems

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Filter clipboard history", text: $query)
                .textFieldStyle(.roundedBorder)
                .padding([.horizontal, .top])

            List(filteredItems) { item in
                ClipRowView(item: item)
            }
        }
        .frame(minWidth: 420, minHeight: 520)
        .onAppear(perform: reload)
    }

    private var filteredItems: [ClipboardItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return items }
        return items.filter { $0.previewText.localizedCaseInsensitiveContains(trimmed) }
    }

    private func reload() {
        if let loaded = try? store.loadItems(), !loaded.isEmpty {
            items = loaded
        }
    }

    /// Placeholder rows so the mixed list layout is visible before capture works.
    static let previewItems: [ClipboardItem] = [
        ClipboardItem(kind: .image, previewText: "Screenshot", contentHash: "preview-image"),
        ClipboardItem(kind: .text, previewText: "Copied text snippet", contentHash: "preview-text"),
        ClipboardItem(kind: .file, previewText: "Notes.pdf", contentHash: "preview-file"),
        ClipboardItem(kind: .link, previewText: "https://example.com", contentHash: "preview-link")
    ]
}
