import Foundation
import SwiftData

protocol XPAwardLedgerStore: AnyObject {
    func hasAward(sourceKey: String) throws -> Bool
    func recordAward(sourceKey: String, amount: Int, reason: String, at date: Date) throws
}

/// In-memory ledger for pure unit tests without SwiftData runtime.
final class InMemoryXPAwardLedgerStore: XPAwardLedgerStore, @unchecked Sendable {
    private var keys: Set<String> = []
    private var entries: [(sourceKey: String, amount: Int, reason: String, at: Date)] = []
    private let lock = NSLock()

    func hasAward(sourceKey: String) throws -> Bool {
        lock.lock(); defer { lock.unlock() }
        return keys.contains(sourceKey)
    }

    func recordAward(sourceKey: String, amount: Int, reason: String, at date: Date) throws {
        lock.lock(); defer { lock.unlock() }
        guard !keys.contains(sourceKey) else {
            throw XPServiceError.alreadyAwarded(sourceKey: sourceKey)
        }
        keys.insert(sourceKey)
        entries.append((sourceKey, amount, reason, date))
    }

    var recordedKeys: [String] {
        lock.lock(); defer { lock.unlock() }
        return entries.map(\.sourceKey)
    }
}

@MainActor
final class SwiftDataXPAwardLedgerStore: XPAwardLedgerStore {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func hasAward(sourceKey: String) throws -> Bool {
        let key = sourceKey
        let predicate = #Predicate<XPAwardLedgerEntry> { entry in
            entry.sourceKey == key
        }
        var descriptor = FetchDescriptor<XPAwardLedgerEntry>(predicate: predicate)
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first != nil
    }

    func recordAward(sourceKey: String, amount: Int, reason: String, at date: Date) throws {
        if try hasAward(sourceKey: sourceKey) {
            throw XPServiceError.alreadyAwarded(sourceKey: sourceKey)
        }
        let entry = XPAwardLedgerEntry(
            sourceKey: sourceKey,
            amount: amount,
            reason: reason,
            awardedAt: date
        )
        context.insert(entry)
        try context.save()
    }
}
