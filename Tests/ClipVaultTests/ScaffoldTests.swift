import XCTest
@testable import ClipVault

final class ScaffoldTests: XCTestCase {
    func testPreviewItemsAreChronologicalKinds() {
        let kinds = Set(PickerView.previewItems.map(\.kind))
        XCTAssertTrue(kinds.contains(.image))
        XCTAssertTrue(kinds.contains(.text))
    }

    func testRetentionConstantsMatchSpec() {
        XCTAssertEqual(EncryptedHistoryStore.retentionDays, 7)
        XCTAssertEqual(EncryptedHistoryStore.maxBytes, 1_000_000_000)
        XCTAssertEqual(EncryptedHistoryStore.maxFileBytes, 100_000_000)
    }

    func testCipherIsAESGCMStub() {
        let cipher = AESGCMHistoryCipher(keyStore: KeychainKeyStore())
        XCTAssertThrowsError(try cipher.seal(Data("clip".utf8)))
    }
}
