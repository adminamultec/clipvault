# Security

ClipVault is a public GitHub repository. Anyone can read the source. That is acceptable and useful for transparency. It also means security must live in the implementation.

## Settled posture

- The repository is public: https://github.com/adminamultec/clipvault
- Obscurity is not a control.
- The global shortcut is Control-V.
- The picker is a mixed chronological list of image thumbnails and text snippets.
- History retention is a fixed cap of 200 items, with oldest-first eviction.
- On-disk clipboard history uses authenticated encryption, currently planned as AES-GCM. Ed25519 is not used for history encryption.
- History keys are Keychain-only. The app generates a random key at first launch and stores it in the macOS login Keychain. There is no user-set password fallback.
- If the Keychain entry is lost — Keychain reset, different user account, or a full Mac wipe — the encrypted clipboard history is unrecoverable and the user starts fresh.
- A normal reinstall keeps the Keychain entry, so history survives.
- History keys must not come from source, plists, or committed config.
- No API keys, tokens, credentials, or other secrets may ever be committed.
- Concealed, transient, and auto-generated pasteboard items must be skipped before they are read or stored.
- Concealed or password-manager marked items are skipped. Other copied text is stored.
- Decrypted temp files under the paste temp folder are wiped after paste and on quit.
- The app is ad hoc signed only, with no Developer ID and no notarization.

## Reporting

If you find a security issue, report it privately to the repository owner rather than opening a public issue with exploit details.
