# ClipVault

ClipVault is a native macOS clipboard manager for Apple Silicon, including the M5. It keeps a mixed history of text, rich text, links, images, screenshots, and files, then lets you call that history up with a shortcut and paste the item you choose.

This repository is the standalone ClipVault project. It is separate from any other service repos. The GitHub repository is public: [adminamultec/clipvault](https://github.com/adminamultec/clipvault).

## Status

This tree is a working first implementation. ClipVault watches the pasteboard, stores encrypted history, opens with Control-V, and pastes the chosen item back into the previous app.

## What it is meant to do

- Live in the menu bar.
- Watch the Mac pasteboard with AppKit `NSPasteboard`.
- Open a picker with **Control-V** (`⌃V`).
- Show one time-ordered list of image thumbnails and text snippets.
- Filter as you type, including later on-device OCR of image text.
- Paste the selected item into the app you were using. **Shift-Return** pastes plain text.
- Preview with **Space**, delete with **Delete**.
- Keep a fixed history of at most 200 items. When the cap is reached, evict the oldest item to make room. Time-based expiry and unlimited retention are out of scope.
- Keep encrypted copies of files up to 100 MB.
- Skip concealed, transient, auto-generated, and password-manager marked pasteboard items. Allow pause and an app exclude list.
- Store other copied text, including ordinary secrets such as API keys.
- Encrypt history on disk with authenticated encryption: AES-GCM, key in the Keychain.
- Wipe decrypted temp files under the paste temp folder after paste and on quit.

Ed25519 is out of scope for the history store. Signatures are the wrong tool for local clipboard encryption.

## Architecture

| Layer | Role | Technology |
| --- | --- | --- |
| App shell | Menu bar lifetime, launch wiring | SwiftUI `App` + AppKit `NSApplicationDelegate` |
| Clipboard monitor | Detect pasteboard changes and classify items | AppKit `NSPasteboard` |
| Hotkey | Global Control-V handler | Carbon `RegisterEventHotKey` |
| Picker | Mixed chronological list | SwiftUI in an AppKit panel |
| History store | Persist clips and apply retention | Encrypted on-disk store |
| Cipher | Seal and open stored bytes | CryptoKit AES-GCM |
| Key store | Load or create the history key | Keychain, login session |

AppKit owns the system plumbing: pasteboard, panel, menu bar, hotkey, and paste-back. SwiftUI owns the picker UI.

## Project layout

```
Sources/ClipVault/
  ClipVaultApp.swift          App entry point
  App/                        Delegate, menu bar, composition root
  Clipboard/                  NSPasteboard monitor, item model, paste stub
  HotKey/                     Control-V global shortcut
  UI/                         SwiftUI picker and mixed clip rows
  Store/                      History store protocol and encrypted store stub
  Security/                   AES-GCM cipher stub and Keychain key stub
  Settings/                   User settings model
Tests/ClipVaultTests/         Placeholder tests for the store and cipher contracts
```

## Requirements

- macOS 14 or later
- Apple Silicon Mac, including M5
- Xcode 16 or later, or a Swift 6 toolchain with the macOS SDK

This scaffold is meant to be opened and built on a Mac. A Linux environment can hold the sources, but it cannot compile AppKit or SwiftUI.

## Build on a Mac

```bash
swift build
swift run ClipVault
```

On first launch the app creates a random history key and stores it in the login Keychain. Grant Accessibility when asked so ClipVault can paste into the previous app. If Accessibility is denied, the chosen item is still placed on the clipboard.

## Security notes

The source is public. Transparency is intended. Security cannot depend on hiding the code.

- History files are meant to be ciphertext, not plaintext JSON or image dumps.
- On-disk history uses authenticated encryption (AES-GCM). Keys come from the login Keychain, not from source, config files, or compiled-in secrets.
- Key handling is Keychain-only: a random key is created at first launch and stored in the login Keychain. There is no user password fallback. If that Keychain entry is lost, history cannot be recovered. A normal reinstall keeps the entry, so history survives.
- No API keys, tokens, credentials, or other secrets may be committed.
- Concealed pasteboard markers must be checked before any clip is read or stored.
- Concealed or password-manager marked items are skipped. Other copied text is stored.
- Decrypted temp files under the paste temp folder are wiped after paste and on quit.
- Local Mac builds of the app are ad hoc signed only, with no Developer ID and no notarization.
- Auto-paste will need Accessibility permission in a later pass. This scaffold does not request it.

## License

This project is open source under the MIT license. See [LICENSE](LICENSE).
