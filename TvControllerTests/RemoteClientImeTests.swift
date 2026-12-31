import XCTest
@testable import TvController

final class RemoteClientImeTests: XCTestCase {

    func testRequestedFeaturesIncludeIme() {
        XCTAssertTrue(RemoteFeature.requested.contains(.ime))
    }

    func testMakeTextMessagePopulatesBatchEditFields() {
        let message = RemoteClient.makeTextMessage("hello", imeCounter: 3, fieldCounter: 7)

        XCTAssertTrue(message.hasRemoteImeBatchEdit)
        let batch = message.remoteImeBatchEdit
        XCTAssertEqual(batch.imeCounter, 3)
        XCTAssertEqual(batch.fieldCounter, 7)
        XCTAssertEqual(batch.editInfo.count, 1)

        let edit = batch.editInfo[0]
        XCTAssertEqual(edit.insert, 1)
        XCTAssertEqual(edit.textFieldStatus.value, "hello")
        XCTAssertEqual(edit.textFieldStatus.start, 4)
        XCTAssertEqual(edit.textFieldStatus.end, 4)
    }

    func testMakeTextMessageSingleCharacterUsesZeroIndices() {
        let message = RemoteClient.makeTextMessage("a", imeCounter: 0, fieldCounter: 0)
        let status = message.remoteImeBatchEdit.editInfo[0].textFieldStatus

        XCTAssertEqual(status.start, 0)
        XCTAssertEqual(status.end, 0)
        XCTAssertEqual(status.value, "a")
    }
}
