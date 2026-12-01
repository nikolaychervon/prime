import SwiftUI
import SwiftData

struct FinanceCenterView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \FinanceTransaction.occurredAt, order: .reverse) private var transactions: [FinanceTransaction]
    @Query(sort: \FinanceCategory.name) private var categories: [FinanceCategory]
    @Query private var budgets: [BudgetLimit]
    @Query(sort: \SavingsGoal.createdAt, order: .reverse) private var savings: [SavingsGoal]
    @Query(sort: \InvestmentHolding.name) private var investments: [InvestmentHolding]

    @State private var summary = FinanceMonthSummary(income: 0, expense: 0)
    @State private var amount = 1000.0
    @State private var direction: FinanceDirection = .expense
    @State private var categoryId: UUID?
    @State private var note = ""
    @State private var banner: String?
    @State private var savingsTitle = "Подушка"
    @State private var savingsTarget = 100_000.0
    @State private var investName = "ETF"
    @State private var investQty = 10.0
    @State private var investBuy = 100.0
    @State private var investNow = 105.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Финансы", subtitle: "Ручной учёт, без банковских API")
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }

                HStack(spacing: PRIMESpacing.sm) {
                    StatCard(title: "Доход мес.", value: money(summary.income))
                    StatCard(title: "Расход мес.", value: money(summary.expense))
                }
                StatCard(title: "Баланс месяца", value: money(summary.net), subtitle: "доходы − расходы")

                if let budget = budgets.first {
                    let spent = (try? container.financeService.spentAgainstBudget(budget)) ?? 0
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
                            Text(budget.label).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                            Text(String(format: "%.0f / %.0f", spent, budget.monthlyLimit))
                                .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                            ProgressBar(progress: budget.monthlyLimit > 0 ? min(spent / budget.monthlyLimit, 1) : 0)
                        }
                    }
                }

                SectionHeader(title: "Новая операция", subtitle: nil)
                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        Picker("Тип", selection: $direction) {
                            ForEach(FinanceDirection.allCases, id: \.self) { Text($0.titleRU).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        if !categories.isEmpty {
                            Picker("Категория", selection: Binding(
                                get: { categoryId ?? categories.first?.id },
                                set: { categoryId = $0 }
                            )) {
                                ForEach(filteredCategories, id: \.id) { cat in
                                    Text(cat.name).tag(Optional(cat.id))
                                }
                            }
                        }
                        HStack {
                            Text("Сумма: \(Int(amount))").foregroundStyle(PRIMEColor.textPrimary)
                            Slider(value: $amount, in: 50...200_000, step: 50).tint(PRIMEColor.accentElectric)
                        }
                        TextField("Комментарий", text: $note)
                            .foregroundStyle(PRIMEColor.textPrimary)
                        PRIMEButton(title: "Сохранить") { addTx() }
                    }
                }

                SectionHeader(title: "Накопления", subtitle: nil)
                ForEach(savings, id: \.id) { goal in
                    let forecast = SavingsForecast.estimate(
                        current: goal.currentAmount,
                        target: goal.targetAmount,
                        averageDailyContribution: 1000 / 7.0
                    )
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
                            Text(goal.title).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                            Text(String(format: "%.0f / %.0f", goal.currentAmount, goal.targetAmount))
                                .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                            ProgressBar(progress: goal.progress)
                            if let days = forecast.estimatedDaysToGoal {
                                Text("Оценка: ~\(days) дн. при текущем темпе")
                                    .font(PRIMETypography.caption)
                                    .foregroundStyle(PRIMEColor.accentElectric)
                            }
                            Text(forecast.noteRU)
                                .font(PRIMETypography.caption)
                                .foregroundStyle(PRIMEColor.warning)
                            PRIMEButton(title: "+1000", style: .secondary) {
                                try? container.financeService.contribute(to: goal, amount: 1000)
                                banner = "Взнос добавлен"
                                refresh()
                            }
                        }
                    }
                }
                if let budget = budgets.first {
                    let remaining = (try? container.financeService.budgetRemaining(budget)) ?? 0
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
                            Text("Лимит бюджета: \(budget.label)")
                                .font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                            Text(String(format: "Остаток месяца: %.0f ₽", remaining))
                                .font(PRIMETypography.callout).foregroundStyle(PRIMEColor.textSecondary)
                            PRIMEButton(title: "Добавить лимит 50k", style: .ghost) {
                                _ = try? container.financeService.upsertBudget(label: "Доп. лимит", monthlyLimit: 50_000)
                                banner = "Лимит добавлен"
                            }
                        }
                    }
                }
                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Цель", text: $savingsTitle)
                        HStack {
                            Text("Цель: \(Int(savingsTarget))").foregroundStyle(PRIMEColor.textPrimary)
                            Slider(value: $savingsTarget, in: 1000...1_000_000, step: 1000)
                        }
                        PRIMEButton(title: "Создать цель", style: .secondary) {
                            _ = try? container.financeService.addSavingsGoal(title: savingsTitle, target: savingsTarget)
                            banner = "Цель накопления создана"
                        }
                    }
                }

                SectionHeader(title: "Инвестиции (ручной ввод)", subtitle: nil)
                ForEach(investments, id: \.id) { holding in
                    PRIMECard {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(holding.name) \(holding.ticker)")
                                .font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                            Text(String(format: "Стоимость %.0f · P/L %.0f", holding.marketValue, holding.unrealizedPnL))
                                .font(PRIMETypography.caption)
                                .foregroundStyle(holding.unrealizedPnL >= 0 ? PRIMEColor.success : PRIMEColor.danger)
                        }
                    }
                }
                PRIMECard {
                    VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                        TextField("Название", text: $investName)
                        HStack {
                            Text("Кол-во \(Int(investQty))")
                            Slider(value: $investQty, in: 1...1000, step: 1)
                        }
                        HStack {
                            Text("Покупка \(Int(investBuy))")
                            Slider(value: $investBuy, in: 1...10_000, step: 1)
                        }
                        HStack {
                            Text("Сейчас \(Int(investNow))")
                            Slider(value: $investNow, in: 1...10_000, step: 1)
                        }
                        .foregroundStyle(PRIMEColor.textPrimary)
                        PRIMEButton(title: "Добавить позицию", style: .secondary) {
                            _ = try? container.financeService.addInvestment(
                                name: investName,
                                ticker: "",
                                quantity: investQty,
                                buyPrice: investBuy,
                                currentPrice: investNow
                            )
                            banner = "Позиция сохранена"
                        }
                    }
                }

                SectionHeader(title: "Операции", subtitle: nil)
                if transactions.isEmpty {
                    EmptyState(title: "Транзакций нет", message: "Добавьте первую операцию выше.", systemImage: "banknote")
                } else {
                    ForEach(transactions.prefix(15), id: \.id) { tx in
                        PRIMECard {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(tx.note.isEmpty ? tx.direction.titleRU : tx.note)
                                        .foregroundStyle(PRIMEColor.textPrimary)
                                    Text(tx.occurredAt.formatted(date: .abbreviated, time: .omitted))
                                        .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textTertiary)
                                }
                                Spacer()
                                Text((tx.direction == .income ? "+" : "−") + money(tx.amount))
                                    .font(PRIMETypography.mono)
                                    .foregroundStyle(tx.direction == .income ? PRIMEColor.success : PRIMEColor.warning)
                            }
                        }
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Финансы")
        .navigationBarTitleDisplayMode(.inline)
        .task { refresh() }
        .onAppear { categoryId = filteredCategories.first?.id }
        .onChange(of: direction) { _, _ in categoryId = filteredCategories.first?.id }
    }

    private var filteredCategories: [FinanceCategory] {
        categories.filter { $0.direction == direction }
    }

    private func money(_ value: Double) -> String {
        String(format: "%.0f ₽", value)
    }

    private func refresh() {
        summary = (try? container.financeService.monthSummary()) ?? summary
    }

    private func addTx() {
        do {
            _ = try container.financeService.addTransaction(
                amount: amount,
                direction: direction,
                categoryId: categoryId,
                note: note
            )
            note = ""
            banner = "Операция сохранена"
            refresh()
        } catch {
            banner = error.localizedDescription
        }
    }
}
