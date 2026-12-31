import SwiftUI

struct PickerView: View {
    @ObservedObject var model: PickerViewModel
    var onPaste: (ClipboardItem, Bool) -> Void
    var onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Filter clipboard history", text: $model.query)
                .textFieldStyle(.roundedBorder)
                .padding([.horizontal, .top])

            if model.filteredItems.isEmpty {
                Spacer()
                Text("No clipboard history yet")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                Spacer()
            } else {
                List(model.filteredItems, selection: $model.selectedID) { item in
                    ClipRowView(item: item, thumbnail: model.thumbnails[item.id])
                        .tag(item.id)
                        .contentShape(Rectangle())
                        .onTapGesture(count: 2) {
                            onPaste(item, false)
                        }
                }
            }
        }
        .frame(minWidth: 420, minHeight: 520)
        .onAppear { model.reload() }
        .onExitCommand(perform: onClose)
        .onMoveCommand { direction in
            switch direction {
            case .up: model.moveSelection(-1)
            case .down: model.moveSelection(1)
            default: break
            }
        }
        .onSubmit {
            if let item = model.selectedItem {
                onPaste(item, false)
            }
        }
    }
}
