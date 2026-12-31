import SwiftUI

struct MenuBarMenu: View {
    let appDelegate: AppDelegate

    var body: some View {
        Button("Show Clipboard History") {
            appDelegate.picker.show()
        }
        Button(appDelegate.settings.isCapturePaused ? "Resume Capture" : "Pause Capture") {
            appDelegate.settings.isCapturePaused.toggle()
        }
        Divider()
        Button("Clear History") {
            try? appDelegate.historyStore.clearUnpinned()
        }
        SettingsLink()
        Divider()
        Button("Quit ClipVault") {
            NSApp.terminate(nil)
        }
    }
}
