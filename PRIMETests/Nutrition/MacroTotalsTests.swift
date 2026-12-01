import XCTest
@testable import PRIME

final class MacroTotalsTests: XCTestCase {
    func testFromProductScalesByGrams() {
        let product = FoodProduct(
            name: "Test",
            kcalPer100: 200,
            proteinPer100: 20,
            fatPer100: 10,
            carbsPer100: 5
        )
        let totals = MacroTotals.from(product: product, grams: 50)
        XCTAssertEqual(totals.kcal, 100, accuracy: 0.01)
        XCTAssertEqual(totals.protein, 10, accuracy: 0.01)
        XCTAssertEqual(totals.fat, 5, accuracy: 0.01)
        XCTAssertEqual(totals.carbs, 2.5, accuracy: 0.01)
    }

    func testAddAccumulates() {
        var totals = MacroTotals.zero
        totals.add(MacroTotals(kcal: 10, protein: 1, fat: 2, carbs: 3))
        totals.add(MacroTotals(kcal: 5, protein: 1, fat: 1, carbs: 1))
        XCTAssertEqual(totals.kcal, 15, accuracy: 0.01)
        XCTAssertEqual(totals.protein, 2, accuracy: 0.01)
    }
}
