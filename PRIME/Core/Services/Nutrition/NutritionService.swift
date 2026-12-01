import Foundation
import SwiftData

@MainActor
final class NutritionService {
    private let context: ModelContext
    private let calendar: Calendar

    init(context: ModelContext, calendar: Calendar = .current) {
        self.context = context
        self.calendar = calendar
    }

    func products() throws -> [FoodProduct] {
        try context.fetch(FetchDescriptor<FoodProduct>(sortBy: [SortDescriptor(\.name)]))
    }

    func goal() throws -> NutritionDayGoal {
        if let existing = try context.fetch(FetchDescriptor<NutritionDayGoal>()).first {
            return existing
        }
        let goal = NutritionDayGoal()
        context.insert(goal)
        try context.save()
        return goal
    }

    func updateGoal(kcal: Double, protein: Double, fat: Double, carbs: Double) throws {
        let g = try goal()
        g.kcal = kcal
        g.protein = protein
        g.fat = fat
        g.carbs = carbs
        g.updatedAt = .now
        try context.save()
    }

    func meals(on day: Date) throws -> [MealEntry] {
        let start = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return [] }
        let predicate = #Predicate<MealEntry> { meal in
            meal.dayStart >= start && meal.dayStart < end
        }
        return try context.fetch(
            FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.createdAt)])
        )
    }

    func items(mealId: UUID) throws -> [MealItem] {
        let id = mealId
        let predicate = #Predicate<MealItem> { $0.mealId == id }
        return try context.fetch(FetchDescriptor(predicate: predicate))
    }

    func addProduct(
        name: String,
        kcal: Double,
        protein: Double,
        fat: Double,
        carbs: Double
    ) throws -> FoodProduct {
        let product = FoodProduct(
            name: name,
            kcalPer100: kcal,
            proteinPer100: protein,
            fatPer100: fat,
            carbsPer100: carbs
        )
        context.insert(product)
        try context.save()
        return product
    }

    func logMeal(kind: MealKind, productId: UUID, grams: Double, on day: Date = .now) throws -> MealEntry {
        let dayStart = calendar.startOfDay(for: day)
        let meal = MealEntry(dayStart: dayStart, kind: kind)
        context.insert(meal)
        context.insert(MealItem(mealId: meal.id, productId: productId, grams: grams))
        try context.save()
        return meal
    }

    func totals(on day: Date) throws -> MacroTotals {
        let meals = try meals(on: day)
        let productMap = Dictionary(uniqueKeysWithValues: try products().map { ($0.id, $0) })
        var totals = MacroTotals.zero
        for meal in meals {
            for item in try items(mealId: meal.id) {
                guard let product = productMap[item.productId] else { continue }
                totals.add(.from(product: product, grams: item.grams))
            }
        }
        return totals
    }

    func progress(on day: Date) throws -> (actual: MacroTotals, goal: NutritionDayGoal) {
        (try totals(on: day), try goal())
    }

    func seedProductsIfNeeded() throws {
        let existing = try products()
        guard !existing.contains(where: \.isSystemTemplate) else { return }

        let seed: [(String, Double, Double, Double, Double)] = [
            ("Куриная грудка", 110, 23, 1.2, 0),
            ("Рис варёный", 130, 2.7, 0.3, 28),
            ("Овсянка", 370, 13, 7, 60),
            ("Яйцо куриное", 155, 13, 11, 1.1),
            ("Творог 5%", 121, 17, 5, 3),
            ("Банан", 96, 1.5, 0.5, 21),
            ("Греческий йогурт", 97, 9, 5, 3.9),
            ("Лосось", 208, 20, 13, 0),
            ("Говядина постная", 187, 26, 9, 0),
            ("Индейка", 135, 29, 2, 0),
            ("Гречка варёная", 110, 4.2, 1.1, 21),
            ("Картофель варёный", 82, 2, 0.1, 17),
            ("Авокадо", 160, 2, 15, 9),
            ("Миндаль", 579, 21, 50, 22),
            ("Яблоко", 52, 0.3, 0.2, 14),
            ("Хлеб цельнозерновой", 247, 13, 4.2, 41),
            ("Масло оливковое", 884, 0, 100, 0),
            ("Протеин сывороточный", 400, 80, 5, 7),
            ("Тунец консервированный", 116, 26, 1, 0),
            ("Шпинат", 23, 2.9, 0.4, 3.6)
        ]
        for row in seed {
            context.insert(
                FoodProduct(
                    name: row.0,
                    kcalPer100: row.1,
                    proteinPer100: row.2,
                    fatPer100: row.3,
                    carbsPer100: row.4,
                    isSystemTemplate: true
                )
            )
        }
        _ = try goal()
        try context.save()
    }
}
