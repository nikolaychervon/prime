import XCTest
@testable import PRIME

final class DataWipeConfirmationTests: XCTestCase {
    func testConfirmationPhraseIsDeleteInRussian() {
        XCTAssertEqual(DataWipeService.confirmationPhrase, "УДАЛИТЬ")
    }

    func testUXNoteMentionsOnboarding() {
        XCTAssertTrue(DataWipeService.uxNoteRU.lowercased().contains("онборд") || DataWipeService.uxNoteRU.contains("онбординг"))
    }
}
