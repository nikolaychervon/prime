import Foundation
import SwiftData

enum MediaKind: String, Codable, CaseIterable, Sendable {
    case photo
    case video

    var titleRU: String {
        switch self {
        case .photo: return "Фото"
        case .video: return "Видео"
        }
    }
}

/// Local-only media reference. Stores relative path under Documents/PRIMEMedia.
@Model
final class MediaAsset {
    @Attribute(.unique) var id: UUID
    var kindRaw: String
    var relativePath: String
    var caption: String
    var areaRaw: String?
    var createdAt: Date
    var fileSizeBytes: Int64

    var kind: MediaKind {
        get { MediaKind(rawValue: kindRaw) ?? .photo }
        set { kindRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        kind: MediaKind,
        relativePath: String,
        caption: String = "",
        area: LifeAreaKind? = nil,
        createdAt: Date = .now,
        fileSizeBytes: Int64 = 0
    ) {
        self.id = id
        self.kindRaw = kind.rawValue
        self.relativePath = relativePath
        self.caption = caption
        self.areaRaw = area?.rawValue
        self.createdAt = createdAt
        self.fileSizeBytes = fileSizeBytes
    }
}

@Model
final class ProgressComparison {
    @Attribute(.unique) var id: UUID
    var title: String
    var beforeAssetId: UUID
    var afterAssetId: UUID
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        beforeAssetId: UUID,
        afterAssetId: UUID,
        notes: String = "",
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.beforeAssetId = beforeAssetId
        self.afterAssetId = afterAssetId
        self.notes = notes
        self.createdAt = createdAt
    }
}
