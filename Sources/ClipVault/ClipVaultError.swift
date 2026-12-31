import Foundation

enum ClipVaultError: Error, Equatable {
    case notImplemented(String)
    case notFound(UUID)
}
