import SwiftUI
import SwiftData

struct NutritionCenterView: View {
    @Environment(\.appContainer) private var container
    @Query(sort: \FoodProduct.name) private var products: [FoodProduct]
    @State private var actual = MacroTotals.zero
    @State private var goal = NutritionDayGoal()
    @State private var selectedProductId: UUID?
    @State private var grams: Double = 150
    @State private var mealKind: MealKind = .lunch
    @State private var banner: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PRIMESpacing.lg) {
                SectionHeader(title: "Питание", subtitle: "Макросы дня против целей")
                if let banner { Text(banner).font(PRIMETypography.caption).foregroundStyle(PRIMEColor.success) }

                macroCard(title: "Ккал", actual: actual.kcal, goal: goal.kcal)
                macroCard(title: "Белки, г", actual: actual.protein, goal: goal.protein)
                macroCard(title: "Жиры, г", actual: actual.fat, goal: goal.fat)
                macroCard(title: "Углеводы, г", actual: actual.carbs, goal: goal.carbs)

                MetricChart(
                    title: "Факт дня (ккал / белок / жир / углеводы)",
                    points: [actual.kcal / max(goal.kcal, 1) * 100, actual.protein, actual.fat, actual.carbs]
                )

                SectionHeader(title: "Добавить приём пищи", subtitle: "Из библиотеки продуктов")
                if products.isEmpty {
                    EmptyState(title: "Продуктов нет", message: "Сиды загрузятся при старте.", systemImage: "fork.knife")
                } else {
                    PRIMECard {
                        VStack(alignment: .leading, spacing: PRIMESpacing.sm) {
                            Picker("Приём", selection: $mealKind) {
                                ForEach(MealKind.allCases, id: \.self) { Text($0.titleRU).tag($0) }
                            }
                            Picker("Продукт", selection: Binding(
                                get: { selectedProductId ?? products[0].id },
                                set: { selectedProductId = $0 }
                            )) {
                                ForEach(products, id: \.id) { p in
                                    Text(p.name).tag(Optional(p.id))
                                }
                            }
                            HStack {
                                Text("Граммы: \(Int(grams))").foregroundStyle(PRIMEColor.textPrimary)
                                Slider(value: $grams, in: 10...500, step: 5).tint(PRIMEColor.accentElectric)
                            }
                            PRIMEButton(title: "Записать") { logMeal() }
                        }
                    }
                }

                SectionHeader(title: "Продукты", subtitle: "На 100 г")
                ForEach(products.prefix(12), id: \.id) { product in
                    PRIMECard {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(product.name).font(PRIMETypography.headline).foregroundStyle(PRIMEColor.textPrimary)
                            Text(String(format: "%.0f ккал · Б %.0f · Ж %.0f · У %.0f", product.kcalPer100, product.proteinPer100, product.fatPer100, product.carbsPer100))
                                .font(PRIMETypography.caption).foregroundStyle(PRIMEColor.textSecondary)
                        }
                    }
                }
            }
            .padding(PRIMESpacing.md)
        }
        .background(PRIMEColor.background.ignoresSafeArea())
        .navigationTitle("Питание")
        .navigationBarTitleDisplayMode(.inline)
        .task { refresh() }
        .onAppear { if selectedProductId == nil { selectedProductId = products.first?.id } }
    }

    private func macroCard(title: String, actual: Double, goal: Double) -> some View {
        let progress = goal > 0 ? min(actual / goal, 1.5) : 0
        return PRIMECard {
            VStack(alignment: .leading, spacing: PRIMESpacing.xs) {
                HStack {
                    Text(title).font(PRIMETypography.callout).foregroundStyle(PRIMEColor.textSecondary)
                    Spacer()
                    Text(String(format: "%.0f / %.0f", actual, goal))
                        .font(PRIMETypography.mono).foregroundStyle(PRIMEColor.textPrimary)
                }
                ProgressBar(progress: min(progress, 1))
            }
        }
    }

    private func refresh() {
        do {
            let progress = try container.nutritionService.progress(on: .now)
            actual = progress.actual
            goal = progress.goal
        } catch {
            banner = error.localizedDescription
        }
    }

    private func logMeal() {
        guard let productId = selectedProductId ?? products.first?.id else { return }
        do {
            _ = try container.nutritionService.logMeal(kind: mealKind, productId: productId, grams: grams)
            banner = "Приём пищи сохранён"
            refresh()
        } catch {
            banner = error.localizedDescription
        }
    }
}
