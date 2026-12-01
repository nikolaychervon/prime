import Foundation

enum QuestServiceError: Error, LocalizedError, Equatable {
    case alreadyCompleted
    case invalidTitle

    var errorDescription: String? {
        switch self {
        case .alreadyCompleted: return "Квест уже выполнен"
        case .invalidTitle: return "Название квеста пустое"
        }
    }
}

struct QuestCompletionResult: Equatable {
    let xp: XPAwardResult
    let newlyUnlocked: [String]
}

@MainActor
final class QuestService {
    private let repository: QuestRepository
    private let xpService: XPService
    private let progressHooks: ProgressHooks

    init(
        repository: QuestRepository,
        xpService: XPService,
        progressHooks: ProgressHooks
    ) {
        self.repository = repository
        self.xpService = xpService
        self.progressHooks = progressHooks
    }

    func list() throws -> [Quest] {
        try repository.fetchQuests()
    }

    func create(
        title: String,
        detail: String,
        xpReward: Int,
        area: LifeAreaKind?,
        dueDate: Date?
    ) throws -> Quest {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw QuestServiceError.invalidTitle }
        let quest = Quest(
            title: trimmed,
            detail: detail,
            status: .active,
            xpReward: max(xpReward, 1),
            area: area,
            dueDate: dueDate
        )
        try repository.save(quest)
        return quest
    }

    func activate(_ quest: Quest) throws {
        guard quest.status != .completed else { throw QuestServiceError.alreadyCompleted }
        quest.status = .active
        try repository.save(quest)
    }

    @discardableResult
    func complete(_ quest: Quest, at date: Date = .now) throws -> QuestCompletionResult {
        guard quest.status != .completed else { throw QuestServiceError.alreadyCompleted }

        let xpResult = try xpService.award(
            sourceKey: quest.awardSourceKey,
            amount: quest.xpReward,
            reason: "Квест: \(quest.title)",
            at: date
        )

        // Even if XP was already awarded (ledger hit), mark completed once.
        quest.status = .completed
        quest.completedAt = date
        try repository.save(quest)

        let unlocked = try progressHooks.refreshAchievements(at: date)
        return QuestCompletionResult(
            xp: xpResult,
            newlyUnlocked: unlocked.map(\.id)
        )
    }

    func delete(_ quest: Quest) throws {
        try repository.delete(quest)
    }
}
