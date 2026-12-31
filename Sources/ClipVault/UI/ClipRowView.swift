import SwiftUI

struct ClipRowView: View {
    let item: ClipboardItem

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            thumbnail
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
    private var thumbnail: some View {
        switch item.kind {
        case .image:
            RoundedRectangle(cornerRadius: 6)
                .fill(.quaternary)
                .frame(width: 44, height: 44)
                .overlay(Image(systemName: "photo"))
        case .file:
            Image(systemName: "doc")
                .frame(width: 44, height: 44)
        case .link:
            Image(systemName: "link")
                .frame(width: 44, height: 44)
        case .text, .richText:
            Image(systemName: "text.alignleft")
                .frame(width: 44, height: 44)
        }
    }
}
