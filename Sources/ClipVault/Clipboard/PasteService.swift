import AppKit

/// Writes a chosen history item back to the pasteboard and later pastes into the previous app.
/// Auto-paste is stubbed until Accessibility handling lands.
@MainActor
final class PasteService {
    func copyToPasteboard(_ item: ClipboardItem) throws {
        _ = item
        throw ClipVaultError.notImplemented("PasteService.copyToPasteboard")
    }

    func pasteIntoPreviousApp() throws {
        throw ClipVaultError.notImplemented("PasteService.pasteIntoPreviousApp")
    }
}
