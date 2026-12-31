import SwiftUI

@main
struct ClipVaultApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("ClipVault", systemImage: "clipboard") {
            MenuBarMenu(appDelegate: appDelegate)
        }

        Settings {
            SettingsView(settings: appDelegate.settings) {
                appDelegate.applyLaunchAtLogin()
            }
        }
    }
}
