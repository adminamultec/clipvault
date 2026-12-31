import AppKit
import SwiftUI

@MainActor
final class PickerPanelController {
    private let store: HistoryStore
    private let pasteService: PasteService
    private let model: PickerViewModel
    private var panel: NSPanel?
    private var previousApp: NSRunningApplication?
    private var keyMonitor: Any?

    init(store: HistoryStore, pasteService: PasteService) {
        self.store = store
        self.pasteService = pasteService
        self.model = PickerViewModel(store: store)
    }

    func toggle() {
        if panel?.isVisible == true {
            hide()
        } else {
            show()
        }
    }

    func show() {
        previousApp = NSWorkspace.shared.frontmostApplication
        if previousApp?.bundleIdentifier == Bundle.main.bundleIdentifier {
            previousApp = nil
        }
        model.query = ""
        model.reload()
        let panel = panel ?? makePanel()
        self.panel = panel
        position(panel)
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        installKeyMonitor()
    }

    func hide() {
        removeKeyMonitor()
        panel?.orderOut(nil)
    }

    func reloadIfVisible() {
        if panel?.isVisible == true {
            model.reload()
        }
    }

    private func installKeyMonitor() {
        removeKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, self.panel?.isVisible == true else { return event }
            switch event.keyCode {
            case 126:
                self.model.moveSelection(-1)
                return nil
            case 125:
                self.model.moveSelection(1)
                return nil
            case 36:
                if let item = self.model.selectedItem {
                    self.pasteSelected(item, plainText: event.modifierFlags.contains(.shift))
                }
                return nil
            case 51 where event.modifierFlags.contains(.command):
                self.model.deleteSelected()
                return nil
            case 53:
                self.hide()
                self.previousApp?.activate(options: [.activateIgnoringOtherApps])
                return nil
            default:
                return event
            }
        }
    }

    private func removeKeyMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
        }
        keyMonitor = nil
    }

    private func pasteSelected(_ item: ClipboardItem, plainText: Bool) {
        hide()
        try? pasteService.paste(item, into: previousApp, plainText: plainText)
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 440, height: 540),
            styleMask: [.titled, .closable, .fullSizeContentView, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.title = "ClipVault"
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.contentView = NSHostingView(
            rootView: PickerView(
                model: model,
                onPaste: { [weak self] item, plain in
                    self?.pasteSelected(item, plainText: plain)
                },
                onClose: { [weak self] in
                    self?.hide()
                    self?.previousApp?.activate(options: [.activateIgnoringOtherApps])
                }
            )
        )
        return panel
    }

    private func position(_ panel: NSPanel) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) }) ?? NSScreen.main
        guard let visible = screen?.visibleFrame else {
            panel.center()
            return
        }
        let size = panel.frame.size
        let origin = NSPoint(
            x: visible.midX - size.width / 2,
            y: visible.midY - size.height / 2
        )
        panel.setFrameOrigin(origin)
    }
}
