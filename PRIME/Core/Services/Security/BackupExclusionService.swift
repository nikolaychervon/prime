import Foundation

struct BackupExclusionResult: Equatable, Sendable {
    var path: String
    var excluded: Bool
    var errorDescription: String?
}

/// Marks local sensitive directories as excluded from iCloud/device backup.
enum BackupExclusionService {
    static let mediaFolderName = "PRIMEMedia"
    static let financeExportFolderName = "PRIMEFinance"

    static func documentsDirectory(fileManager: FileManager = .default) -> URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static func mediaDirectoryURL(fileManager: FileManager = .default) -> URL {
        documentsDirectory(fileManager: fileManager)
            .appendingPathComponent(mediaFolderName, isDirectory: true)
    }

    static func financeDirectoryURL(fileManager: FileManager = .default) -> URL {
        documentsDirectory(fileManager: fileManager)
            .appendingPathComponent(financeExportFolderName, isDirectory: true)
    }

    /// Ensures directory exists and applies or clears `isExcludedFromBackup`.
    @discardableResult
    static func applyExclusion(
        to directory: URL,
        exclude: Bool,
        fileManager: FileManager = .default
    ) -> BackupExclusionResult {
        do {
            if !fileManager.fileExists(atPath: directory.path) {
                try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            }
            var values = URLResourceValues()
            values.isExcludedFromBackup = exclude
            var mutable = directory
            try mutable.setResourceValues(values)
            return BackupExclusionResult(path: directory.path, excluded: exclude, errorDescription: nil)
        } catch {
            return BackupExclusionResult(
                path: directory.path,
                excluded: false,
                errorDescription: error.localizedDescription
            )
        }
    }

    static func applyDefaultSensitiveExclusions(
        exclude: Bool,
        fileManager: FileManager = .default
    ) -> [BackupExclusionResult] {
        [
            applyExclusion(to: mediaDirectoryURL(fileManager: fileManager), exclude: exclude, fileManager: fileManager),
            applyExclusion(to: financeDirectoryURL(fileManager: fileManager), exclude: exclude, fileManager: fileManager)
        ]
    }

    /// User-facing warning (Russian).
    static let dataLossWarningRU = """
    Если включено исключение из резервной копии, медиа и финансовые файлы PRIME не попадут в iCloud/компьютерный бэкап. \
    Удаление приложения безвозвратно удалит эти данные. Рекомендуем экспортировать важное вручную.
    """
}
