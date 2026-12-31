import AppKit
import ApplicationServices
import Foundation

@MainActor
final class PasteService {
    private let store: HistoryStore
    private let monitor: PasteboardMonitor

    init(store: HistoryStore, monitor: PasteboardMonitor) {
        self.store = store
        self.monitor = monitor
    }

    static var pasteTempDirectory: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("ClipVaultPaste", isDirectory: true)
    }

    static func wipePasteTempDirectory() {
        let url = pasteTempDirectory
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        try? FileManager.default.removeItem(at: url)
    }

    func paste(_ item: ClipboardItem, into target: NSRunningApplication?, plainText: Bool = false) throws {
        try writeToPasteboard(item, plainText: plainText)
        monitor.ignoreNextChange()
        activateAndPaste(target, wipeTempAfterPaste: item.kind == .file && !plainText)
    }

    func writeToPasteboard(_ item: ClipboardItem, plainText: Bool) throws {
        let payload = try store.payload(for: item.id)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        if plainText, let text = plainTextString(from: payload, item: item) {
            pasteboard.setString(text, forType: .string)
            return
        }

        if item.kind == .file {
            try writeFiles(payload, to: pasteboard)
            return
        }

        let pasteboardItem = NSPasteboardItem()
        for representation in payload.representations {
            pasteboardItem.setData(representation.data, forType: NSPasteboard.PasteboardType(representation.type))
        }
        pasteboard.writeObjects([pasteboardItem])
    }

    private func writeFiles(_ payload: ClipPayload, to pasteboard: NSPasteboard) throws {
        Self.wipePasteTempDirectory()
        let tempRoot = Self.pasteTempDirectory
        try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
        var urls: [URL] = []
        for name in payload.fileNames {
            guard let bytes = payload.representations.first(where: { $0.type == "app.clipvault.file-bytes.\(name)" })?.data else {
                continue
            }
            let url = tempRoot.appendingPathComponent(name)
            try bytes.write(to: url, options: .atomic)
            urls.append(url)
        }
        pasteboard.writeObjects(urls as [NSURL])
    }

    private func plainTextString(from payload: ClipPayload, item: ClipboardItem) -> String? {
        if let data = payload.representations.first(where: { $0.type == NSPasteboard.PasteboardType.string.rawValue })?.data {
            return String(data: data, encoding: .utf8)
        }
        return item.previewText
    }

    private func activateAndPaste(_ target: NSRunningApplication?, wipeTempAfterPaste: Bool) {
        target?.activate()
        guard AXIsProcessTrusted() else {
            promptForAccessibility()
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            Self.postCommandV()
            if wipeTempAfterPaste {
                // Give the target app time to read the temporary file URLs.
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    Self.wipePasteTempDirectory()
                }
            }
        }
    }

    /// The system accessibility prompt must run on the main actor.
    /// `kAXTrustedCheckOptionPrompt` is imported as a mutable C global, so the
    /// documented option name is used instead of reading that shared var.
    @MainActor
    private func promptForAccessibility() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    private static func postCommandV() {
        let source = CGEventSource(stateID: .hidSystemState)
        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 9, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 9, keyDown: false)
        keyDown?.flags = .maskCommand
        keyUp?.flags = .maskCommand
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }
}
