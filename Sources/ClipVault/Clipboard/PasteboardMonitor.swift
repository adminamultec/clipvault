import AppKit
import Foundation

/// Polls `NSPasteboard.general` and stores captured clips in encrypted history.
@MainActor
final class PasteboardMonitor {
    private let pasteboard: NSPasteboard
    private let store: HistoryStore
    private let settings: SettingsStore
    private var timer: Timer?
    private var lastChangeCount: Int
    var onChange: (() -> Void)?

    init(
        pasteboard: NSPasteboard = .general,
        store: HistoryStore,
        settings: SettingsStore
    ) {
        self.pasteboard = pasteboard
        self.store = store
        self.settings = settings
        self.lastChangeCount = pasteboard.changeCount
    }

    func start() {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.poll()
            }
        }
        if let timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func ignoreNextChange() {
        lastChangeCount = pasteboard.changeCount
    }

    func shouldSkipCurrentContents() -> Bool {
        if settings.isCapturePaused {
            return true
        }
        if let bundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier,
           settings.excludedBundleIdentifiers.contains(bundleID) {
            return true
        }
        return PasteboardCapture.shouldSkip(pasteboard)
    }

    private func poll() {
        let changeCount = pasteboard.changeCount
        guard changeCount != lastChangeCount else { return }
        lastChangeCount = changeCount
        guard !shouldSkipCurrentContents() else { return }
        guard let captured = try? PasteboardCapture.capture(from: pasteboard) else { return }
        try? store.upsert(item: captured.item, payload: captured.payload, thumbnail: captured.thumbnail)
        onChange?()
    }
}
