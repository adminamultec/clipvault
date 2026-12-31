import Foundation

@MainActor
final class SettingsStore: ObservableObject {
    @Published var isCapturePaused = false
    @Published var launchAtLogin = true
    @Published var excludedBundleIdentifiers: Set<String> = [
        "com.1password.1password",
        "com.agilebits.onepassword7",
        "com.bitwarden.desktop"
    ]
}
