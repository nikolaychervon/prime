import Foundation
import SwiftData

@Model
final class FoodProduct {
    @Attribute(.unique) var id: UUID
    var name: String
    var brand: String
    /// Per 100g
    var kcalPer100: Double
    var proteinPer100: Double
    var fatPer100: Double
    var carbsPer100: Double
    var isSystemTemplate: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        brand: String = "",
        kcalPer100: Double,
        proteinPer100: Double,
        fatPer100: Double,
        carbsPer100: Double,
        isSystemTemplate: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.brand = brand
        self.kcalPer100 = kcalPer100
        self.proteinPer100 = proteinPer100
        self.fatPer100 = fatPer100
        self.carbsPer100 = carbsPer100
        self.isSystemTemplate = isSystemTemplate
        self.createdAt = createdAt
    }
}

enum MealKind: String, Codable, CaseIterable, Sendable {
    case breakfast, lunch, dinner, snack

    var titleRU: String {
        switch self {
        case .breakfast: return "Завтрак"
        case .lunch: return "Обед"
        case .dinner: return "Ужин"
        case .snack: return "Перекус"
        }
    }
}

@Model
final class MealEntry {
    @Attribute(.unique) var id: UUID
    var dayStart: Date
    var kindRaw: String
    var notes: String
    var createdAt: Date

    var kind: MealKind {
        get { MealKind(rawValue: kindRaw) ?? .snack }
        set { kindRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        dayStart: Date,
        kind: MealKind,
        notes: String = "",
        createdAt: Date = .now
    ) {
        self.id = id
        self.dayStart = dayStart
        self.kindRaw = kind.rawValue
        self.notes = notes
        self.createdAt = createdAt
    }
}

@Model
final class MealItem {
    @Attribute(.unique) var id: UUID
    var mealId: UUID
    var productId: UUID
    var grams: Double

    init(id: UUID = UUID(), mealId: UUID, productId: UUID, grams: Double) {
        self.id = id
        self.mealId = mealId
        self.productId = productId
        self.grams = grams
    }
}

@Model
final class NutritionDayGoal {
    @Attribute(.unique) var id: UUID
    var kcal: Double
    var protein: Double
    var fat: Double
    var carbs: Double
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        kcal: Double = 2200,
        protein: Double = 150,
        fat: Double = 70,
        carbs: Double = 220,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.kcal = kcal
        self.protein = protein
        self.fat = fat
        self.carbs = carbs
        self.updatedAt = updatedAt
    }
}

struct MacroTotals: Equatable, Sendable {
    var kcal: Double
    var protein: Double
    var fat: Double
    var carbs: Double

    static let zero = MacroTotals(kcal: 0, protein: 0, fat: 0, carbs: 0)

    static func from(product: FoodProduct, grams: Double) -> MacroTotals {
        let factor = grams / 100.0
        return MacroTotals(
            kcal: product.kcalPer100 * factor,
            protein: product.proteinPer100 * factor,
            fat: product.fatPer100 * factor,
            carbs: product.carbsPer100 * factor
        )
    }

    mutating func add(_ other: MacroTotals) {
        kcal += other.kcal
        protein += other.protein
        fat += other.fat
        carbs += other.carbs
    }
}
