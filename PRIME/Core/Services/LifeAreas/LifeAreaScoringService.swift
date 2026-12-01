import Foundation

struct LifeAreaSignalInput: Equatable, Sendable {
    let key: String
    let value: Double
    let weight: Double
    let recordedAt: Date

    init(key: String, value: Double, weight: Double = 1, recordedAt: Date = .now) {
        self.key = key
        self.value = value
        self.weight = weight
        self.recordedAt = recordedAt
    }
}

struct LifeAreaScoreResult: Equatable, Sendable {
    let area: LifeAreaKind
    /// Final score clamped to 0...100.
    let score: Double
    /// Keys that contributed after latest-per-key selection.
    let contributingKeys: [String]
    /// True when no user signals existed and baseline was applied.
    let usedBaseline: Bool
}

/// Deterministic life-area scoring.
///
/// Rules:
/// 1. Group signals by `key`; keep only the latest by `recordedAt` per key.
/// 2. Clamp each value to 0...100.
/// 3. Ignore non-positive weights.
/// 4. Weighted average = Σ(value × weight) / Σ(weight).
/// 5. If no valid signals → baseline `50` (honest neutral, not random).
/// 6. Final score rounded to 1 decimal, then clamped 0...100.
@MainActor
final class LifeAreaScoringService {
    static let baselineScore: Double = 50

    private let repository: LifeAreaRepository?

    init(repository: LifeAreaRepository) {
        self.repository = repository
    }

    /// Pure calculator for unit tests (no persistence).
    init() {
        self.repository = nil
    }

    func calculate(area: LifeAreaKind, signals: [LifeAreaSignalInput]) -> LifeAreaScoreResult {
        let latestPerKey = Self.selectLatestPerKey(signals)
        let valid = latestPerKey.filter { $0.weight > 0 }

        guard !valid.isEmpty else {
            return LifeAreaScoreResult(
                area: area,
                score: Self.baselineScore,
                contributingKeys: [],
                usedBaseline: true
            )
        }

        let totalWeight = valid.reduce(0.0) { $0 + $1.weight }
        let weightedSum = valid.reduce(0.0) { partial, signal in
            partial + Self.clamp(signal.value) * signal.weight
        }
        let raw = weightedSum / totalWeight
        let score = (Self.clamp(raw) * 10).rounded() / 10

        return LifeAreaScoreResult(
            area: area,
            score: score,
            contributingKeys: valid.map(\.key).sorted(),
            usedBaseline: false
        )
    }

    func recalculateAndPersist(area: LifeAreaKind) throws -> LifeAreaScoreResult {
        guard let repository else {
            return calculate(area: area, signals: [])
        }

        let stored = try repository.fetchSignals(for: area)
        let inputs = stored.map {
            LifeAreaSignalInput(
                key: $0.key,
                value: $0.value,
                weight: $0.weight,
                recordedAt: $0.recordedAt
            )
        }
        let result = calculate(area: area, signals: inputs)

        let areas = try repository.fetchAreas()
        if let record = areas.first(where: { $0.area == area }) {
            record.scoreCache = result.score
            record.updatedAt = .now
            try repository.upsertArea(record)
        } else {
            let record = LifeAreaRecord(area: area, scoreCache: result.score)
            try repository.upsertArea(record)
        }

        return result
    }

    func recalculateAll() throws -> [LifeAreaScoreResult] {
        try LifeAreaKind.allCases.map { try recalculateAndPersist(area: $0) }
    }

    // MARK: - Pure helpers (testable)

    static func selectLatestPerKey(_ signals: [LifeAreaSignalInput]) -> [LifeAreaSignalInput] {
        var best: [String: LifeAreaSignalInput] = [:]
        for signal in signals {
            if let existing = best[signal.key] {
                if signal.recordedAt >= existing.recordedAt {
                    best[signal.key] = signal
                }
            } else {
                best[signal.key] = signal
            }
        }
        return Array(best.values)
    }

    static func clamp(_ value: Double) -> Double {
        min(max(value, 0), 100)
    }
}
