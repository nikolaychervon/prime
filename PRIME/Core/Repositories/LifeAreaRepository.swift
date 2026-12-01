import Foundation
import SwiftData

protocol LifeAreaRepository: AnyObject {
    func fetchAreas() throws -> [LifeAreaRecord]
    func fetchSignals(for area: LifeAreaKind) throws -> [LifeAreaSignal]
    func upsertArea(_ record: LifeAreaRecord) throws
    func insertSignal(_ signal: LifeAreaSignal) throws
    func save() throws
}

@MainActor
final class SwiftDataLifeAreaRepository: LifeAreaRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchAreas() throws -> [LifeAreaRecord] {
        let descriptor = FetchDescriptor<LifeAreaRecord>(
            sortBy: [SortDescriptor(\.areaRaw, order: .forward)]
        )
        return try context.fetch(descriptor)
    }

    func fetchSignals(for area: LifeAreaKind) throws -> [LifeAreaSignal] {
        let raw = area.rawValue
        let predicate = #Predicate<LifeAreaSignal> { signal in
            signal.areaRaw == raw && signal.isSystemTemplate == false
        }
        return try context.fetch(
            FetchDescriptor<LifeAreaSignal>(
                predicate: predicate,
                sortBy: [SortDescriptor(\.recordedAt, order: .reverse)]
            )
        )
    }

    func upsertArea(_ record: LifeAreaRecord) throws {
        if record.modelContext == nil {
            context.insert(record)
        }
        try context.save()
    }

    func insertSignal(_ signal: LifeAreaSignal) throws {
        context.insert(signal)
        try context.save()
    }

    func save() throws {
        try context.save()
    }
}
