import XCTest
@testable import PRIME

final class RankConfigTests: XCTestCase {
    func testThresholds() {
        XCTAssertEqual(RankConfig.rank(forLevel: 1), .recruit)
        XCTAssertEqual(RankConfig.rank(forLevel: 4), .recruit)
        XCTAssertEqual(RankConfig.rank(forLevel: 5), .hunter)
        XCTAssertEqual(RankConfig.rank(forLevel: 15), .elite)
        XCTAssertEqual(RankConfig.rank(forLevel: 30), .apex)
        XCTAssertEqual(RankConfig.rank(forLevel: 50), .legend)
    }

    func testCharacterRankUsesConfig() {
        XCTAssertEqual(CharacterRank.forLevel(12), .hunter)
        XCTAssertEqual(CharacterRank.forLevel(40), .apex)
    }
}
