//
//  mealinkTests.swift
//  mealinkTests
//
//  Created by Tya NaWa on 2025/12/11.
//

import Foundation
import Testing
@testable import mealink

struct mealinkTests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    }

}

/// 調味料の判定方針: 無い調味料のうち、味の決め手だけが「作れない」理由になる
struct SeasoningPolicyTests {

    private func ingredient(category: String, exists: Bool, key: Bool, shortage: Double?) -> RecipeIngredientDetail {
        RecipeIngredientDetail(
            ingredientId: UUID(),
            name: "テスト",
            requiredAmount: 1,
            requiredUnit: "g",
            inStockAmount: exists ? 1 : 0,
            shortageAmount: shortage,
            category: category,
            existsInStock: exists,
            isKeySeasoning: key
        )
    }

    @Test func seasoningStatus() {
        #expect(ingredient(category: "調味料", exists: true, key: false, shortage: 0).status == .seasoning)
        #expect(ingredient(category: "調味料", exists: false, key: false, shortage: 1).status == .missingSeasoning)
        #expect(ingredient(category: "調味料", exists: false, key: true, shortage: 1).status == .missing)
        #expect(ingredient(category: "肉", exists: false, key: false, shortage: 1).status == .missing)
    }

    @Test func missingNoteText() {
        #expect(SeasoningPolicy.missingNote([]) == nil)
        #expect(SeasoningPolicy.missingNote(["ポン酢"]) == "ポン酢なし")
        #expect(SeasoningPolicy.missingNote(["すりごま", "ラー油"]) == "すりごまほか1つなし")
    }

    @Test func summaryDecodesWithAndWithoutMissingSeasonings() throws {
        let id = UUID().uuidString
        let new = #"{"recipe_id":"\#(id)","recipe_name":"a","can_cook":true,"shortage_items_count":0,"missing_seasonings":["ポン酢"]}"#
        let old = #"{"recipe_id":"\#(id)","recipe_name":"a","can_cook":true,"shortage_items_count":0}"#
        let newRow = try JSONDecoder().decode(DBRecipeSummaryRow.self, from: Data(new.utf8))
        let oldRow = try JSONDecoder().decode(DBRecipeSummaryRow.self, from: Data(old.utf8))
        #expect(newRow.missingSeasoningNote == "ポン酢なし")
        #expect(oldRow.missingSeasoningNote == nil)
    }
}

@MainActor
struct OnboardingIngredientTests {

    @Test func cardsAreUniqueAndUseConcreteNames() {
        let viewModel = OnboardingInventoryViewModel(userId: UUID(), profileRepository: nil, inventoryRepository: nil)
        let names = viewModel.ingredients.map(\.name)
        #expect(names.count == 26)
        #expect(Set(names).count == names.count)
        // マスタに無い総称は、どのレシピとも結びつかないので使わない
        for generic in ["豚肉", "鶏肉", "ひき肉", "きのこ", "豆腐"] {
            #expect(!names.contains(generic))
        }
        #expect(viewModel.ingredients.allSatisfy { $0.amountPerTap > 0 })
    }
}

@MainActor
struct UnitOptionsTests {

    /// 選べる単位は、在庫の数量ラベルからも必ず読み取れること（読めないと一覧で単位が消える）
    @Test func everyOptionIsExtractable() {
        #expect(Set(UnitOptions.inventory).count == UnitOptions.inventory.count)
        for unit in UnitOptions.inventory {
            #expect(UnitExtractor.extract(from: "2\(unit)") == unit)
        }
    }
}

@MainActor
struct OnboardingGuideTests {

    @Test func guideIsTrackedPerAccount() {
        let first = UUID()
        let second = UUID()
        #expect(!AppSettings.hasSeenGuide(userId: first))
        AppSettings.markGuideSeen(userId: first)
        #expect(AppSettings.hasSeenGuide(userId: first))
        // 同じ端末でも、別アカウントには出る
        #expect(!AppSettings.hasSeenGuide(userId: second))
        UserDefaults.standard.removeObject(forKey: "onboarding_guide_seen_\(first.uuidString.lowercased())")
    }

    @Test func stepsPointAtExistingTabs() {
        #expect(!OnboardingGuide.steps.isEmpty)
        #expect(OnboardingGuide.steps.allSatisfy { (0..<5).contains($0.tab) })
    }
}

/// 買う時の単位・在庫に入れる量・保存場所（値は食材マスタのもの）
@MainActor
struct IngredientUnitsTests {
    private let egg = IngredientUnits(unit: "個", subUnit: "パック", subUnitAmount: 10)
    private let milk = IngredientUnits(unit: "パック", subUnit: "本", subUnitAmount: 1)
    private let cabbage = IngredientUnits(unit: "玉", subUnit: nil, subUnitAmount: nil)

    @Test func purchaseUnitComesFromMaster() {
        #expect(egg.purchaseUnit == "パック")
        #expect(milk.purchaseUnit == "パック")
        #expect(cabbage.purchaseUnit == "玉")
    }

    @Test func boughtAmountBecomesRecipeUnitInStock() {
        let pack = egg.stockAmount(quantity: 1, unit: "パック")
        #expect(pack.quantity == 10)
        #expect(pack.unit == "個")
        // もともとレシピの単位で書いたものは、そのまま入る
        let pieces = egg.stockAmount(quantity: 3, unit: "個")
        #expect(pieces.quantity == 3)
        #expect(pieces.unit == "個")
        let whole = cabbage.stockAmount(quantity: 2, unit: "玉")
        #expect(whole.quantity == 2)
        #expect(whole.unit == "玉")
    }

    @Test func storageTypeMapsToLocation() {
        #expect(StorageLocation.label(storageType: "pantry") == "常温")
        #expect(StorageLocation.label(storageType: "freezer") == "冷凍")
        #expect(StorageLocation.label(storageType: "fridge") == "冷蔵")
        #expect(StorageLocation.label(storageType: nil) == "冷蔵")
    }
}
