import Foundation

enum ClipVaultError: Error, Equatable {
    case notFound(UUID)
    case keychain(OSStatus)
    case encryptionFailed
    case payloadTooLarge
    case emptyPasteboard
}
