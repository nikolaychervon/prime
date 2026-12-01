import Foundation

enum XPServiceError: Error, Equatable, LocalizedError {
    case alreadyAwarded(sourceKey: String)
    case invalidAmount(Int)
    case characterMissing

    var errorDescription: String? {
        switch self {
        case .alreadyAwarded(let key):
            return "Награда уже выдана для ключа \(key)"
        case .invalidAmount(let amount):
            return "Некорректное количество XP: \(amount)"
        case .characterMissing:
            return "Профиль персонажа не найден"
        }
    }
}

enum XPAwardResult: Equatable {
    case awarded(amount: Int, newTotalXP: Int, newLevel: Int)
    case alreadyAwarded
}

/// Central XP authority. All awards must go through here with a stable `sourceKey`.
@MainActor
final class XPService {
    private let characterRepository: CharacterRepository?
    private let ledgerStore: XPAwardLedgerStore
    private let curve: LevelCurve
    private var inMemoryCharacter: CharacterProgressSnapshot?

    struct CharacterProgressSnapshot: Equatable {
        var level: Int
        var totalXP: Int
        var rank: CharacterRank
    }

    /// Production path — persists via repositories.
    init(
        characterRepository: CharacterRepository,
        ledgerStore: XPAwardLedgerStore,
        curve: LevelCurve = .standard
    ) {
        self.characterRepository = characterRepository
        self.ledgerStore = ledgerStore
        self.curve = curve
        self.inMemoryCharacter = nil
    }

    /// Test path — no SwiftData, pure in-memory character + ledger.
    init(
        initialCharacter: CharacterProgressSnapshot,
        ledgerStore: XPAwardLedgerStore,
        curve: LevelCurve = .standard
    ) {
        self.characterRepository = nil
        self.ledgerStore = ledgerStore
        self.curve = curve
        self.inMemoryCharacter = initialCharacter
    }

    func award(
        sourceKey: String,
        amount: Int,
        reason: String,
        at date: Date = .now
    ) throws -> XPAwardResult {
        guard amount > 0 else { throw XPServiceError.invalidAmount(amount) }

        if try ledgerStore.hasAward(sourceKey: sourceKey) {
            return .alreadyAwarded
        }

        try ledgerStore.recordAward(
            sourceKey: sourceKey,
            amount: amount,
            reason: reason,
            at: date
        )

        if var snapshot = inMemoryCharacter {
            snapshot.totalXP += amount
            let progress = curve.progress(forTotalXP: snapshot.totalXP)
            snapshot.level = progress.level
            snapshot.rank = CharacterRank.forLevel(progress.level)
            inMemoryCharacter = snapshot
            return .awarded(amount: amount, newTotalXP: snapshot.totalXP, newLevel: snapshot.level)
        }

        guard let characterRepository else {
            throw XPServiceError.characterMissing
        }
        guard let character = try characterRepository.fetchCharacter() else {
            throw XPServiceError.characterMissing
        }

        character.totalXP += amount
        let progress = curve.progress(forTotalXP: character.totalXP)
        character.level = progress.level
        character.rank = CharacterRank.forLevel(progress.level)
        try characterRepository.saveCharacter(character)

        return .awarded(
            amount: amount,
            newTotalXP: character.totalXP,
            newLevel: character.level
        )
    }

    func currentSnapshot() throws -> CharacterProgressSnapshot {
        if let inMemoryCharacter {
            return inMemoryCharacter
        }
        guard let character = try characterRepository?.fetchCharacter() else {
            throw XPServiceError.characterMissing
        }
        return CharacterProgressSnapshot(
            level: character.level,
            totalXP: character.totalXP,
            rank: character.rank
        )
    }

    func progressBreakdown(forTotalXP totalXP: Int) -> (level: Int, intoLevel: Int, forNext: Int) {
        curve.progress(forTotalXP: totalXP)
    }
}
