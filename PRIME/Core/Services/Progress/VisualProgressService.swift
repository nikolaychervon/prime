import Foundation
import SwiftData

enum VisualProgressError: Error, LocalizedError {
    case invalidData
    case fileWriteFailed

    var errorDescription: String? {
        switch self {
        case .invalidData: return "Пустые медиаданные"
        case .fileWriteFailed: return "Не удалось сохранить файл локально"
        }
    }
}

@MainActor
final class VisualProgressService {
    private let context: ModelContext
    private let fileManager: FileManager

    init(context: ModelContext, fileManager: FileManager = .default) {
        self.context = context
        self.fileManager = fileManager
    }

    func assets() throws -> [MediaAsset] {
        try context.fetch(FetchDescriptor<MediaAsset>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))
    }

    func comparisons() throws -> [ProgressComparison] {
        try context.fetch(
            FetchDescriptor<ProgressComparison>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        )
    }

    /// Saves raw bytes into Documents/PRIMEMedia and registers SwiftData row.
    func importMedia(
        data: Data,
        kind: MediaKind,
        fileExtension: String,
        caption: String,
        area: LifeAreaKind?
    ) throws -> MediaAsset {
        guard !data.isEmpty else { throw VisualProgressError.invalidData }
        let folder = try mediaDirectory()
        let filename = "\(UUID().uuidString).\(fileExtension)"
        let url = folder.appendingPathComponent(filename)
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            throw VisualProgressError.fileWriteFailed
        }
        let asset = MediaAsset(
            kind: kind,
            relativePath: filename,
            caption: caption,
            area: area,
            fileSizeBytes: Int64(data.count)
        )
        context.insert(asset)
        try context.save()
        return asset
    }

    /// Registers an already-copied local file (used when PhotosPicker unavailable on Linux review).
    func registerExistingFile(
        relativePath: String,
        kind: MediaKind,
        caption: String,
        area: LifeAreaKind?,
        fileSizeBytes: Int64
    ) throws -> MediaAsset {
        let asset = MediaAsset(
            kind: kind,
            relativePath: relativePath,
            caption: caption,
            area: area,
            fileSizeBytes: fileSizeBytes
        )
        context.insert(asset)
        try context.save()
        return asset
    }

    func createComparison(title: String, before: MediaAsset, after: MediaAsset, notes: String = "") throws -> ProgressComparison {
        let row = ProgressComparison(
            title: title,
            beforeAssetId: before.id,
            afterAssetId: after.id,
            notes: notes
        )
        context.insert(row)
        try context.save()
        return row
    }

    func absoluteURL(for asset: MediaAsset) throws -> URL {
        try mediaDirectory().appendingPathComponent(asset.relativePath)
    }

    func deleteAsset(_ asset: MediaAsset) throws {
        let url = try absoluteURL(for: asset)
        if fileManager.fileExists(atPath: url.path) {
            try? fileManager.removeItem(at: url)
        }
        context.delete(asset)
        try context.save()
    }

    private func mediaDirectory() throws -> URL {
        let dir = BackupExclusionService.mediaDirectoryURL(fileManager: fileManager)
        if !fileManager.fileExists(atPath: dir.path) {
            try fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        // Default: exclude from backup (settings can re-apply on launch).
        _ = BackupExclusionService.applyExclusion(to: dir, exclude: true, fileManager: fileManager)
        return dir
    }
}
