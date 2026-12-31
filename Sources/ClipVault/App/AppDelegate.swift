import AppKit
import ServiceManagement
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let settings = SettingsStore()
    let keyStore: KeychainKeyStore
    let cipher: HistoryCipher
    let historyStore: EncryptedHistoryStore
    let pasteboardMonitor: PasteboardMonitor
    let pasteService: PasteService
    let hotKey: GlobalHotKey
    let picker: PickerPanelController

    override init() {
        let keyStore = KeychainKeyStore()
        let cipher = AESGCMHistoryCipher(keyStore: keyStore)
        let historyStore = EncryptedHistoryStore(cipher: cipher)
        let monitor = PasteboardMonitor(store: historyStore, settings: settings)
        let pasteService = PasteService(store: historyStore, monitor: monitor)
        self.keyStore = keyStore
        self.cipher = cipher
        self.historyStore = historyStore
        self.pasteboardMonitor = monitor
        self.pasteService = pasteService
        self.hotKey = GlobalHotKey()
        self.picker = PickerPanelController(store: historyStore, pasteService: pasteService)
        super.init()
        monitor.onChange = { [weak self] in
            self?.picker.reloadIfVisible()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        PasteService.wipePasteTempDirectory()
        applyLaunchAtLogin()
        pasteboardMonitor.start()
        hotKey.registerControlV { [weak self] in
            self?.picker.toggle()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotKey.unregister()
        pasteboardMonitor.stop()
        PasteService.wipePasteTempDirectory()
    }

    func applyLaunchAtLogin() {
        do {
            if settings.launchAtLogin {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            // Launch at login can fail for an unsigned SwiftPM binary; ignore during development.
        }
    }
}
