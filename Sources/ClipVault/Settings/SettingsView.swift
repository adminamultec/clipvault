import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: SettingsStore

    var body: some View {
        Form {
            Toggle("Launch at login", isOn: $settings.launchAtLogin)
            Toggle("Pause capture", isOn: $settings.isCapturePaused)
            Text("Shortcut: Control-V")
            Text("History retention: 7 days, 1 GB cap")
        }
        .padding()
        .frame(width: 360, height: 180)
    }
}
