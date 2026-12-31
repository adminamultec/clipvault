# Security

ClipVault is a public GitHub repository. Anyone can read the source. That is acceptable and useful for transparency. It also means security must live in the implementation.

## Settled posture

- The repository is public.
- Obscurity is not a control.
- On-disk clipboard history must use authenticated encryption, currently planned as AES-GCM.
- History keys must come from the user's login Keychain, not from source, plists, or committed config.
- No API keys, tokens, credentials, or other secrets may ever be committed.
- Concealed, transient, and auto-generated pasteboard items must be skipped before they are read or stored.

## Reporting

If you find a security issue, report it privately to the repository owner rather than opening a public issue with exploit details.
