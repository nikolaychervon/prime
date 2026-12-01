import XCTest
@testable import PRIME

final class SkillTreeLogicTests: XCTestCase {
    func testCatalogHasBranchesAndPrereqs() {
        XCTAssertFalse(SkillDefinition.catalog.isEmpty)
        let focus2 = SkillDefinition.definition(id: "focus_2")
        XCTAssertEqual(focus2?.prerequisiteSkillIds, ["focus_1"])
    }

    func testUnlockKindsCoverProgressSignals() {
        let kinds = Set(SkillDefinition.catalog.map(\.unlockKind))
        XCTAssertTrue(kinds.contains(.reachLevel))
        XCTAssertTrue(kinds.contains(.habitStreak))
        XCTAssertTrue(kinds.contains(.completeQuests))
    }
}
