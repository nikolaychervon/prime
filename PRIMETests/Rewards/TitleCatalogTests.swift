import XCTest
@testable import PRIME

final class TitleCatalogTests: XCTestCase {
    func testNoviceAtLevelOne() {
        XCTAssertEqual(TitleDefinition.catalog.first?.minLevel, 1)
    }

    func testTitlesIncreaseInLevel() {
        let levels = TitleDefinition.catalog.map(\.minLevel)
        XCTAssertEqual(levels, levels.sorted())
    }
}
