import Foundation
import SwiftData

enum FinanceDirection: String, Codable, CaseIterable, Sendable {
    case income
    case expense

    var titleRU: String {
        switch self {
        case .income: return "Доход"
        case .expense: return "Расход"
        }
    }
}

@Model
final class FinanceCategory {
    @Attribute(.unique) var id: UUID
    var name: String
    var directionRaw: String
    var isSystemTemplate: Bool

    var direction: FinanceDirection {
        get { FinanceDirection(rawValue: directionRaw) ?? .expense }
        set { directionRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        name: String,
        direction: FinanceDirection,
        isSystemTemplate: Bool = false
    ) {
        self.id = id
        self.name = name
        self.directionRaw = direction.rawValue
        self.isSystemTemplate = isSystemTemplate
    }
}

@Model
final class FinanceTransaction {
    @Attribute(.unique) var id: UUID
    var amount: Double
    var directionRaw: String
    var categoryId: UUID?
    var note: String
    var occurredAt: Date
    var createdAt: Date

    var direction: FinanceDirection {
        get { FinanceDirection(rawValue: directionRaw) ?? .expense }
        set { directionRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        amount: Double,
        direction: FinanceDirection,
        categoryId: UUID? = nil,
        note: String = "",
        occurredAt: Date = .now,
        createdAt: Date = .now
    ) {
        self.id = id
        self.amount = amount
        self.directionRaw = direction.rawValue
        self.categoryId = categoryId
        self.note = note
        self.occurredAt = occurredAt
        self.createdAt = createdAt
    }
}

@Model
final class BudgetLimit {
    @Attribute(.unique) var id: UUID
    var categoryId: UUID?
    var monthlyLimit: Double
    var label: String
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        categoryId: UUID? = nil,
        monthlyLimit: Double,
        label: String = "Общий бюджет",
        updatedAt: Date = .now
    ) {
        self.id = id
        self.categoryId = categoryId
        self.monthlyLimit = monthlyLimit
        self.label = label
        self.updatedAt = updatedAt
    }
}

@Model
final class SavingsGoal {
    @Attribute(.unique) var id: UUID
    var title: String
    var targetAmount: Double
    var currentAmount: Double
    var deadline: Date?
    var createdAt: Date

    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(max(currentAmount / targetAmount, 0), 1)
    }

    init(
        id: UUID = UUID(),
        title: String,
        targetAmount: Double,
        currentAmount: Double = 0,
        deadline: Date? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.deadline = deadline
        self.createdAt = createdAt
    }
}

@Model
final class InvestmentHolding {
    @Attribute(.unique) var id: UUID
    var name: String
    var ticker: String
    var quantity: Double
    var buyPrice: Double
    var currentPrice: Double
    var notes: String
    var updatedAt: Date

    var marketValue: Double { quantity * currentPrice }
    var costBasis: Double { quantity * buyPrice }
    var unrealizedPnL: Double { marketValue - costBasis }

    init(
        id: UUID = UUID(),
        name: String,
        ticker: String = "",
        quantity: Double,
        buyPrice: Double,
        currentPrice: Double,
        notes: String = "",
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.ticker = ticker
        self.quantity = quantity
        self.buyPrice = buyPrice
        self.currentPrice = currentPrice
        self.notes = notes
        self.updatedAt = updatedAt
    }
}
