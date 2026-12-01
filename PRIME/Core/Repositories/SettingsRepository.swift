import Foundation
import SwiftData

protocol SettingsRepository: AnyObject {
    func fetchSettings() throws -> AppSettings?
    func saveSettings(_ settings: AppSettings) throws
}

@MainActor
final class SwiftDataSettingsRepository: SettingsRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchSettings() throws -> AppSettings? {
        var descriptor = FetchDescriptor<AppSettings>()
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func saveSettings(_ settings: AppSettings) throws {
        settings.updatedAt = .now
        if settings.modelContext == nil {
            context.insert(settings)
        }
        try context.save()
    }
}
