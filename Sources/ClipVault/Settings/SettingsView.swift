import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: SettingsStore
    var onLaunchAtLoginChange: () -> Void = {}

    var body: some View {
        Form {
            Toggle("Launch at login", isOn: $settings.launchAtLogin)
                .onChange(of: settings.launchAtLogin) { _, _ in
                    onLaunchAtLoginChange()
                }
            Toggle("Pause capture", isOn: $settings.isCapturePaused)
            Text("Shortcut: Control-V")
            Text("History retention: 200 items, oldest first")
            Text("Encryption: AES-GCM, key in login Keychain")
        }
        .padding()
        .frame(width: 380, height: 220)
    }
}
