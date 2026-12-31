import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: SettingsStore

    var body: some View {
        Form {
            Toggle("Launch at login", isOn: $settings.launchAtLogin)
            Toggle("Pause capture", isOn: $settings.isCapturePaused)
            Text("Shortcut: Control-V")
            Text("History retention: 200 items, oldest first")
        }
        .padding()
        .frame(width: 360, height: 180)
    }
}
