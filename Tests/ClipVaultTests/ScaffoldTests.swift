import CryptoKit
import XCTest
@testable import ClipVault

final class ScaffoldTests: XCTestCase {
    func testAESGCMRoundTrip() throws {
        let cipher = AESGCMHistoryCipher(keyStore: InMemoryKeyStore())
        let sealed = try cipher.seal(Data("clip".utf8))
        XCTAssertNotEqual(sealed, Data("clip".utf8))
        XCTAssertEqual(try cipher.open(sealed), Data("clip".utf8))
    }

    func testRetentionKeepsNewestTwoHundred() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = EncryptedHistoryStore(
            cipher: AESGCMHistoryCipher(keyStore: InMemoryKeyStore()),
            directory: directory
        )
        for index in 0..<205 {
            let text = "item-\(index)"
            let data = Data(text.utf8)
            let item = ClipboardItem(
                kind: .text,
                createdAt: Date().addingTimeInterval(TimeInterval(index)),
                previewText: text,
                contentHash: ContentHasher.hash(data),
                byteCount: data.count
            )
            try store.upsert(
                item: item,
                payload: ClipPayload(
                    representations: [StoredRepresentation(type: "public.utf8-plain-text", data: data)],
                    fileNames: []
                ),
                thumbnail: nil
            )
        }
        let items = try store.loadItems()
        XCTAssertEqual(items.count, 200)
        XCTAssertEqual(items.first?.previewText, "item-204")
        XCTAssertFalse(items.contains(where: { $0.previewText == "item-0" }))
    }

    func testRetentionConstantsMatchSpec() {
        XCTAssertEqual(EncryptedHistoryStore.maxItemCount, 200)
        XCTAssertEqual(EncryptedHistoryStore.maxFileBytes, 100_000_000)
    }

    func testPasswordLikeStringsAreTreatedAsConcealed() {
        XCTAssertTrue(PasteboardCapture.looksLikePassword("Tr0ub4dor&3xtra"))
        XCTAssertTrue(PasteboardCapture.looksLikePassword("correcthorsebatterystaple1"))
        XCTAssertFalse(PasteboardCapture.looksLikePassword("hello world"))
        XCTAssertFalse(PasteboardCapture.looksLikePassword("https://example.com/login"))
        XCTAssertFalse(PasteboardCapture.looksLikePassword("ClipVault"))
    }
}
