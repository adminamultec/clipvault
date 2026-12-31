import AppKit
import SwiftUI

/// Composition root for the menu bar app. Wires the stubbed services together.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let settings = SettingsStore()
    let keyStore: KeychainKeyStore
    let cipher: HistoryCipher
    let historyStore: HistoryStore
    let pasteboardMonitor: PasteboardMonitor
    let hotKey: GlobalHotKey
    let picker: PickerPanelController

    override init() {
        let keyStore = KeychainKeyStore()
        let cipher = AESGCMHistoryCipher(keyStore: keyStore)
        let historyStore = EncryptedHistoryStore(cipher: cipher)
        self.keyStore = keyStore
        self.cipher = cipher
        self.historyStore = historyStore
        self.pasteboardMonitor = PasteboardMonitor(store: historyStore, settings: settings)
        self.hotKey = GlobalHotKey()
        self.picker = PickerPanelController(store: historyStore)
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        pasteboardMonitor.start()
        hotKey.registerControlV { [weak self] in
            self?.picker.toggle()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotKey.unregister()
        pasteboardMonitor.stop()
    }
}
