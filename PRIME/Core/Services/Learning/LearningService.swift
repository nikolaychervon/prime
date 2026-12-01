import Foundation
import SwiftData

@MainActor
final class LearningService {
    private let context: ModelContext
    private let xpService: XPService?
    private let progressHooks: ProgressHooks?

    init(
        context: ModelContext,
        xpService: XPService? = nil,
        progressHooks: ProgressHooks? = nil
    ) {
        self.context = context
        self.xpService = xpService
        self.progressHooks = progressHooks
    }

    func items() throws -> [LearningItem] {
        try context.fetch(FetchDescriptor<LearningItem>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]))
    }

    func sessions() throws -> [StudySession] {
        try context.fetch(FetchDescriptor<StudySession>(sortBy: [SortDescriptor(\.startedAt, order: .reverse)]))
    }

    func addItem(
        title: String,
        kind: LearningItemKind,
        totalUnits: Int,
        detail: String = ""
    ) throws -> LearningItem {
        let item = LearningItem(title: title, kind: kind, detail: detail, totalUnits: totalUnits)
        context.insert(item)
        try context.save()
        return item
    }

    func updateProgress(_ item: LearningItem, completedUnits: Int) throws {
        item.completedUnits = min(max(completedUnits, 0), item.totalUnits)
        item.updatedAt = .now
        try context.save()
    }

    @discardableResult
    func logSession(
        title: String,
        minutes: Int,
        learningItemId: UUID?,
        awardXP: Bool = true
    ) throws -> StudySession {
        let session = StudySession(
            learningItemId: learningItemId,
            title: title,
            minutes: minutes
        )
        context.insert(session)

        if let learningItemId,
           let item = try items().first(where: { $0.id == learningItemId }) {
            // +1 unit heuristic for a study block (capped).
            try updateProgress(item, completedUnits: item.completedUnits + 1)
        } else {
            try context.save()
        }

        if awardXP, let xpService {
            let xp = max(minutes / 5, 1) * 2
            _ = try xpService.award(
                sourceKey: session.awardSourceKey,
                amount: xp,
                reason: "Учёба: \(title)"
            )
            _ = try progressHooks?.refreshAchievements()
        }
        return session
    }

    func totalMinutes(inLastDays days: Int = 7) throws -> Int {
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now
        return try sessions().filter { $0.startedAt >= cutoff }.map(\.minutes).reduce(0, +)
    }
}
