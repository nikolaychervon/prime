import XCTest
@testable import PRIME

final class BackupExclusionServiceTests: XCTestCase {
    func testApplyExclusionCreatesDirectoryAndMarksFlag() throws {
        let fm = FileManager.default
        let temp = fm.temporaryDirectory.appendingPathComponent("PRIME-backup-test-\(UUID().uuidString)", isDirectory: true)
        defer { try? fm.removeItem(at: temp) }

        let result = BackupExclusionService.applyExclusion(to: temp, exclude: true, fileManager: fm)
        XCTAssertNil(result.errorDescription)
        XCTAssertTrue(result.excluded)
        XCTAssertTrue(fm.fileExists(atPath: temp.path))

        var url = temp
        let values = try url.resourceValues(forKeys: [.isExcludedFromBackupKey])
        XCTAssertEqual(values.isExcludedFromBackup, true)
    }

    func testWarningCopyIsNonEmptyRussian() {
        let text = BackupExclusionService.dataLossWarningRU
        XCTAssertFalse(text.isEmpty)
        XCTAssertTrue(text.contains("удал") || text.contains("бэкап") || text.contains("резерв"))
    }
}
