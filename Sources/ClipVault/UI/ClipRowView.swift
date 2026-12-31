import AppKit
import SwiftUI

struct ClipRowView: View {
    let item: ClipboardItem
    let thumbnail: NSImage?

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            thumbnailView
            VStack(alignment: .leading, spacing: 2) {
                Text(item.previewText)
                    .lineLimit(2)
                Text(item.kind.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if item.isPinned {
                Image(systemName: "pin.fill")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var thumbnailView: some View {
        if let thumbnail {
            Image(nsImage: thumbnail)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        } else {
            Image(systemName: symbolName)
                .frame(width: 44, height: 44)
        }
    }

    private var symbolName: String {
        switch item.kind {
        case .image: return "photo"
        case .file: return "doc"
        case .pdf: return "doc.richtext"
        case .link: return "link"
        case .text, .richText: return "text.alignleft"
        }
    }
}
