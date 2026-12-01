import Foundation

/// Configurable XP curve: XP required to go from level L → L+1.
struct LevelCurve: Sendable {
    /// Base XP for level 1→2.
    var base: Int
    /// Growth factor per level (integer math to keep tests stable).
    var growthNumerator: Int
    var growthDenominator: Int

    static let standard = LevelCurve(base: 100, growthNumerator: 12, growthDenominator: 10)

    /// XP needed to advance from `level` to `level + 1`.
    func xpToAdvance(from level: Int) -> Int {
        precondition(level >= 1)
        var requirement = base
        if level == 1 { return requirement }
        for _ in 2...level {
            requirement = (requirement * growthNumerator) / growthDenominator
        }
        return max(requirement, 1)
    }

    /// Total XP required to *reach* a given level (level 1 = 0).
    func cumulativeXP(toReach level: Int) -> Int {
        precondition(level >= 1)
        guard level > 1 else { return 0 }
        var total = 0
        for l in 1..<level {
            total += xpToAdvance(from: l)
        }
        return total
    }

    func level(forTotalXP totalXP: Int) -> Int {
        precondition(totalXP >= 0)
        var level = 1
        var remaining = totalXP
        while true {
            let need = xpToAdvance(from: level)
            if remaining < need { return level }
            remaining -= need
            level += 1
            if level > 10_000 { return level }
        }
    }

    func progress(forTotalXP totalXP: Int) -> (level: Int, intoLevel: Int, forNext: Int) {
        let level = level(forTotalXP: totalXP)
        let into = totalXP - cumulativeXP(toReach: level)
        let forNext = xpToAdvance(from: level)
        return (level, into, forNext)
    }
}
