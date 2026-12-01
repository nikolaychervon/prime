import Foundation
import SwiftData

struct FinanceMonthSummary: Equatable, Sendable {
    var income: Double
    var expense: Double
    var net: Double { income - expense }
}

@MainActor
final class FinanceService {
    private let context: ModelContext
    private let calendar: Calendar

    init(context: ModelContext, calendar: Calendar = .current) {
        self.context = context
        self.calendar = calendar
    }

    func categories() throws -> [FinanceCategory] {
        try context.fetch(FetchDescriptor<FinanceCategory>(sortBy: [SortDescriptor(\.name)]))
    }

    func transactions() throws -> [FinanceTransaction] {
        try context.fetch(
            FetchDescriptor<FinanceTransaction>(sortBy: [SortDescriptor(\.occurredAt, order: .reverse)])
        )
    }

    func budgets() throws -> [BudgetLimit] {
        try context.fetch(FetchDescriptor<BudgetLimit>(sortBy: [SortDescriptor(\.label)]))
    }

    func savingsGoals() throws -> [SavingsGoal] {
        try context.fetch(FetchDescriptor<SavingsGoal>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))
    }

    func investments() throws -> [InvestmentHolding] {
        try context.fetch(FetchDescriptor<InvestmentHolding>(sortBy: [SortDescriptor(\.name)]))
    }

    func addTransaction(
        amount: Double,
        direction: FinanceDirection,
        categoryId: UUID?,
        note: String,
        at date: Date = .now
    ) throws -> FinanceTransaction {
        let tx = FinanceTransaction(
            amount: abs(amount),
            direction: direction,
            categoryId: categoryId,
            note: note,
            occurredAt: date
        )
        context.insert(tx)
        try context.save()
        return tx
    }

    func addSavingsGoal(title: String, target: Double, current: Double = 0) throws -> SavingsGoal {
        let goal = SavingsGoal(title: title, targetAmount: target, currentAmount: current)
        context.insert(goal)
        try context.save()
        return goal
    }

    func contribute(to goal: SavingsGoal, amount: Double) throws {
        goal.currentAmount += abs(amount)
        try context.save()
    }

    func upsertBudget(label: String, monthlyLimit: Double, categoryId: UUID? = nil) throws -> BudgetLimit {
        let budget = BudgetLimit(categoryId: categoryId, monthlyLimit: monthlyLimit, label: label)
        context.insert(budget)
        try context.save()
        return budget
    }

    func addInvestment(
        name: String,
        ticker: String,
        quantity: Double,
        buyPrice: Double,
        currentPrice: Double
    ) throws -> InvestmentHolding {
        let holding = InvestmentHolding(
            name: name,
            ticker: ticker,
            quantity: quantity,
            buyPrice: buyPrice,
            currentPrice: currentPrice
        )
        context.insert(holding)
        try context.save()
        return holding
    }

    func updateInvestmentPrice(_ holding: InvestmentHolding, currentPrice: Double) throws {
        holding.currentPrice = currentPrice
        holding.updatedAt = .now
        try context.save()
    }

    func monthSummary(for date: Date = .now) throws -> FinanceMonthSummary {
        let comps = calendar.dateComponents([.year, .month], from: date)
        guard let start = calendar.date(from: comps),
              let end = calendar.date(byAdding: .month, value: 1, to: start) else {
            return FinanceMonthSummary(income: 0, expense: 0)
        }
        let predicate = #Predicate<FinanceTransaction> { tx in
            tx.occurredAt >= start && tx.occurredAt < end
        }
        let rows = try context.fetch(FetchDescriptor(predicate: predicate))
        var income = 0.0
        var expense = 0.0
        for row in rows {
            switch row.direction {
            case .income: income += row.amount
            case .expense: expense += row.amount
            }
        }
        return FinanceMonthSummary(income: income, expense: expense)
    }

    func budgetRemaining(_ budget: BudgetLimit, in date: Date = .now) throws -> Double {
        max(budget.monthlyLimit - (try spentAgainstBudget(budget, in: date)), 0)
    }

    func spentAgainstBudget(_ budget: BudgetLimit, in date: Date = .now) throws -> Double {
        let comps = calendar.dateComponents([.year, .month], from: date)
        guard let start = calendar.date(from: comps),
              let end = calendar.date(byAdding: .month, value: 1, to: start) else { return 0 }
        let expenseRaw = FinanceDirection.expense.rawValue
        let categoryId = budget.categoryId
        let rows = try context.fetch(FetchDescriptor<FinanceTransaction>(
            predicate: #Predicate { tx in
                tx.occurredAt >= start && tx.occurredAt < end && tx.directionRaw == expenseRaw
            }
        ))
        if let categoryId {
            return rows.filter { $0.categoryId == categoryId }.map(\.amount).reduce(0, +)
        }
        return rows.map(\.amount).reduce(0, +)
    }

    func seedCategoriesIfNeeded() throws {
        let existing = try categories()
        guard !existing.contains(where: \.isSystemTemplate) else { return }

        let expense = ["Еда", "Транспорт", "Жильё", "Здоровье", "Развлечения", "Подписки"]
        let income = ["Зарплата", "Фриланс", "Инвестиции"]
        for name in expense {
            context.insert(FinanceCategory(name: name, direction: .expense, isSystemTemplate: true))
        }
        for name in income {
            context.insert(FinanceCategory(name: name, direction: .income, isSystemTemplate: true))
        }
        context.insert(BudgetLimit(monthlyLimit: 80_000, label: "Месячный бюджет"))
        try context.save()
    }
}
