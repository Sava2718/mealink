# Implementation Plan: Recipe Detail Screen

## Overview

Implement a polished recipe detail screen based on the provided HTML design mockup, displaying complete recipe information including hero image, metadata, ingredients with stock status, cooking steps, and CTAs.

**Current State**: Basic `RecipeDetailView` exists showing only ingredient requirements in a simple list.

**Goal**: Transform it into a production-ready, visually appealing detail screen matching the HTML design.

---

## Requirements Analysis (from HTML Design)

### UI Components (Top to Bottom):

1. **Hero Section**
   - Large emoji/photo (currently emoji, future: photo_url)
   - Back button (← top-left)
   - Status badge (top-right): "✓ 今すぐ作れる" (green) OR "⚠️ 不足 N品" (orange)

2. **Recipe Header Card**
   - Recipe name (large, bold)
   - Favorite button (♡ top-right)
   - Meta tags row:
     - ⏱️ Cook time (15分)
     - 👥 Servings (2人前)
     - 🔥 Calories (580kcal) - **NOT IN DB**
     - 🍚 Cuisine tag (和食・丼)
   - CTA buttons:
     - Primary: "🍳 今日作る" (adds to today's dinner)
     - Secondary: "📅 献立に追加" (navigates to plan selection)

3. **Ingredients Section**
   - Section title: "🥗 材料" + subtitle "2人分"
   - Ingredient rows:
     - Icon (emoji from category mapping)
     - Name
     - Amount + unit (right-aligned)
     - Status indicator:
       - ✓ (green) = in stock
       - ✗ (red) = missing (row highlighted in red background)
       - 調 (gray) = seasoning/condiment
   - Missing ingredients alert (if any):
     - Yellow card with "🛒 買い物リストへ" button
     - Lists missing items

4. **Cooking Steps Section** - **NOT IN DB**
   - Section title: "👨‍🍳 作り方"
   - Numbered steps with orange circles
   - Step text
   - Tips card at bottom: "💡 おいしく作るポイント"

---

## Data Mapping: HTML Design → Database

### ✅ Available in DB (from recipes table + RPC):

| UI Element | DB Source | Notes |
|------------|-----------|-------|
| Recipe name | `recipes.name` | ✅ |
| Cook time | `recipes.cook_time` | ✅ (minutes) |
| Servings | `recipes.servings` | ✅ |
| Cuisine | `recipes.cuisine` | ✅ |
| Photo | `recipes.photo_url` | ✅ (currently unused, can use emoji fallback) |
| Ingredients list | `recipes_ingredients` via `rpc_recipe_requirements` | ✅ |
| Stock status | `rpc_recipe_requirements.in_stock_amount` | ✅ |
| Shortage amount | `rpc_recipe_requirements.shortage_amount` | ✅ |
| Can cook flag | calculated from `shortage_items_count` | ✅ |

### ❌ Missing from DB:

| UI Element | Status | Solution |
|------------|--------|----------|
| Calories (🔥 580kcal) | ❌ Not in DB | **Skip for now** (remove from UI or use placeholder) |
| Cooking steps | ❌ Not in DB | **Skip for now** (hide section or use placeholder) |
| Tips/notes | ❌ Not in DB | **Skip for now** |
| Favorite status | ❌ No favorites table | **Skip for now** (implement later) |

---

## Implementation Strategy

### Phase 1: Data Layer (RPC + Models)

**Option A: Use Existing RPCs** (Recommended)
- Use `rpc_recipe_summary` for basic info (name, cuisine, cook_time, servings, photo_url, can_cook)
- Use `rpc_recipe_requirements` for ingredients with stock status
- **No new RPC needed!**

**Option B: Create New Unified RPC** (Optional, for performance)
- Create `rpc_recipe_detail(p_recipe_id UUID)` that returns:
  - All fields from `rpc_recipe_summary`
  - All fields from `rpc_recipe_requirements` as nested array
- **Benefit**: Single RPC call instead of 2
- **Drawback**: More complex, not needed for MVP

**Decision**: **Use Option A** (existing RPCs) for simplicity.

### Phase 2: Swift Models

Create new model for recipe detail screen:

```swift
struct RecipeDetail {
    let id: UUID
    let name: String
    let cuisine: String?
    let cookTime: Int? // minutes
    let servings: Int?
    let photoUrl: String?
    let canCook: Bool
    let shortageCount: Int

    let ingredients: [RecipeIngredientDetail]
}

struct RecipeIngredientDetail {
    let name: String
    let requiredAmount: Double?
    let requiredUnit: String
    let inStockAmount: Double?
    let shortageAmount: Double?

    var status: IngredientStatus {
        if let shortage = shortageAmount, shortage > 0 {
            return .missing
        } else if inStockAmount != nil && inStockAmount! >= (requiredAmount ?? 0) {
            return .inStock
        } else {
            return .seasoning // or unknown
        }
    }

    // Emoji mapping based on ingredient name
    var emoji: String {
        // Map common ingredients to emojis
        // e.g., "卵" → "🥚", "玉ねぎ" → "🧅"
    }
}

enum IngredientStatus {
    case inStock   // ✓ green
    case missing   // ✗ red
    case seasoning // 調 gray
}
```

### Phase 3: ViewModel

Update existing `RecipeDetailViewModel`:

```swift
@MainActor
final class RecipeDetailViewModel: ObservableObject {
    @Published var recipe: RecipeDetail?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let dataProvider: DataProvider
    private let dailyPlanRepo: DailyPlanRepositoryProtocol?

    func loadRecipeDetail(recipeId: UUID) async {
        isLoading = true
        errorMessage = nil

        do {
            // Fetch summary
            let summaries = try await dataProvider.fetchRecipeSummary()
            guard let summary = summaries.first(where: { $0.recipe_id == recipeId }) else {
                errorMessage = "レシピが見つかりません"
                return
            }

            // Fetch ingredients
            let requirements = try await dataProvider.fetchRecipeRequirements(recipeId: recipeId)

            // Combine into RecipeDetail
            recipe = RecipeDetail(
                id: summary.recipe_id,
                name: summary.recipe_name,
                cuisine: summary.cuisine,
                cookTime: summary.cook_time,
                servings: summary.servings,
                photoUrl: summary.photo_url,
                canCook: summary.can_cook,
                shortageCount: summary.shortage_items_count,
                ingredients: requirements.map { req in
                    RecipeIngredientDetail(
                        name: req.ingredientName,
                        requiredAmount: req.requiredAmount.map(Double.init),
                        requiredUnit: req.requiredUnit,
                        inStockAmount: req.inStockAmount,
                        shortageAmount: req.shortageAmount
                    )
                }
            )
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func addToTodayDinner() async {
        guard let recipe = recipe, let repo = dailyPlanRepo else { return }

        do {
            try await repo.addRecipeToDinnerPlan(recipeId: recipe.id)
            // Show success message or navigate back
        } catch {
            errorMessage = "献立への追加に失敗しました"
        }
    }
}
```

### Phase 4: SwiftUI View

Completely rewrite `RecipeDetailView.swift` to match HTML design:

**File Structure:**
```
RecipeDetailView.swift (main view)
├── HeroSection (background + emoji + back button + badge)
├── RecipeHeaderCard (name + favorite + meta tags + CTAs)
├── IngredientsSection (title + list + missing alert)
│   ├── IngredientRow (icon + name + amount + status)
│   └── MissingAlert (yellow card)
└── (CookingStepsSection - placeholder/hidden for now)
```

**Key UI Components:**

1. **HeroSection**
   - `ZStack` with gradient background
   - Large emoji (or AsyncImage if photo_url available)
   - Back button overlay (top-left)
   - Status badge overlay (top-right)

2. **RecipeHeaderCard**
   - White card with rounded top corners
   - Negative margin to overlap hero
   - HStack for title + favorite button
   - LazyVGrid for meta tags (2 columns)
   - HStack for CTA buttons

3. **IngredientsSection**
   - ForEach over `recipe.ingredients`
   - Custom IngredientRow view
   - Conditional MissingAlert if `shortageCount > 0`

4. **Color Scheme** (from HTML):
   ```swift
   extension Color {
       static let recipeHeroGreen = Color(hex: "#E8F5E9")
       static let recipeHeroOrange = Color(hex: "#FFE0B2")
       static let recipeSuccess = Color(hex: "#7CB342")
       static let recipeWarning = Color(hex: "#FFB300")
       static let recipeDanger = Color(hex: "#EF5350")
   }
   ```

### Phase 5: Navigation Integration

Update `TodayMenuView.swift` to navigate to new `RecipeDetailView`:

```swift
NavigationLink(destination: RecipeDetailView(recipeId: recipe.recipe_id)) {
    RecipeCard(recipe: recipe)
}
```

---

## Critical Files to Modify

1. **Models.swift** - Add `RecipeDetail` and `RecipeIngredientDetail` structs
2. **RecipeDetailView.swift** - Complete rewrite with new UI
3. **RecipeDetailViewModel.swift** - Update to use new models
4. **TodayMenuView.swift** - Update navigation to pass recipeId
5. **Components.swift** (optional) - Extract reusable components (IngredientRow, MissingAlert)

---

## Data Flow

```
User taps recipe card in TodayMenuView
    ↓
NavigationLink → RecipeDetailView(recipeId: UUID)
    ↓
RecipeDetailViewModel.loadRecipeDetail(recipeId)
    ↓
PARALLEL API CALLS:
  ├── dataProvider.fetchRecipeSummary() → rpc_recipe_summary
  └── dataProvider.fetchRecipeRequirements(recipeId) → rpc_recipe_requirements
    ↓
Combine results → RecipeDetail model
    ↓
@Published recipe triggers UI update
    ↓
View renders:
  - Hero with emoji + badge
  - Header with name + meta tags + CTAs
  - Ingredients list with stock status
```

---

## Ingredient Emoji Mapping

Create utility function to map ingredient names to emojis:

```swift
extension String {
    var ingredientEmoji: String {
        let lowercased = self.lowercased()

        // Meat & Protein
        if lowercased.contains("鶏") || lowercased.contains("チキン") { return "🍗" }
        if lowercased.contains("豚") || lowercased.contains("ポーク") { return "🥩" }
        if lowercased.contains("牛") || lowercased.contains("ビーフ") { return "🥩" }
        if lowercased.contains("卵") { return "🥚" }

        // Vegetables
        if lowercased.contains("玉ねぎ") || lowercased.contains("たまねぎ") { return "🧅" }
        if lowercased.contains("にんじん") || lowercased.contains("人参") { return "🥕" }
        if lowercased.contains("キャベツ") { return "🥬" }
        if lowercased.contains("ピーマン") { return "🫑" }
        if lowercased.contains("トマト") { return "🍅" }

        // Grains & Carbs
        if lowercased.contains("ご飯") || lowercased.contains("米") { return "🍚" }
        if lowercased.contains("パン") { return "🍞" }
        if lowercased.contains("麺") { return "🍜" }

        // Seasonings
        if lowercased.contains("醤油") || lowercased.contains("しょうゆ") { return "🧂" }
        if lowercased.contains("塩") { return "🧂" }
        if lowercased.contains("砂糖") { return "🧂" }
        if lowercased.contains("みりん") { return "🧂" }

        // Default
        return "🥫"
    }
}
```

---

## Missing Features (Future Scope)

These features require DB schema changes and are **out of scope for initial implementation**:

1. **Cooking Steps**
   - Need: `steps` column (TEXT[] or JSONB) in `recipes` table
   - Format: Array of `{ step_number, description, image_url? }`

2. **Calories/Nutrition**
   - Need: `nutrition_info` column (JSONB) in `recipes` table
   - Format: `{ calories, protein, carbs, fat, ... }`

3. **Favorites**
   - Need: `user_favorites` table linking users to recipes
   - Schema: `(user_id, recipe_id, created_at)`

4. **Recipe Tips**
   - Need: `tips` column (TEXT) in `recipes` table
   - Or: Separate `recipe_tips` table for multiple tips

5. **Equipment/Tools**
   - Need: `equipment` column (TEXT[]) in `recipes` table

---

## Implementation Steps (Ordered)

### Step 1: Create Models & Extensions

**File**: `mealink/Models.swift`

Add these new models and enums:

```swift
// Recipe detail for UI display
struct RecipeDetail {
    let id: UUID
    let name: String
    let cuisine: String?
    let cookTime: Int? // minutes
    let servings: Int?
    let photoUrl: String?
    let canCook: Bool
    let shortageCount: Int
    let ingredients: [RecipeIngredientDetail]
}

// Ingredient detail with stock status
struct RecipeIngredientDetail {
    let name: String
    let requiredAmount: Double?
    let requiredUnit: String
    let inStockAmount: Double?
    let shortageAmount: Double?

    var status: IngredientStatus {
        // Seasonings (no stock tracking)
        if requiredUnit == "適量" || name.contains("醤油") || name.contains("塩") ||
           name.contains("こしょう") || name.contains("砂糖") || name.contains("みりん") {
            return .seasoning
        }

        // Missing
        if let shortage = shortageAmount, shortage > 0 {
            return .missing
        }

        // In stock
        if let inStock = inStockAmount, let required = requiredAmount, inStock >= required {
            return .inStock
        }

        return .unknown
    }
}

enum IngredientStatus {
    case inStock   // ✓ green
    case missing   // ✗ red
    case seasoning // 調 gray
    case unknown   // default
}
```

**File**: `mealink/Shared/Extensions/StringExtensions.swift` (new file)

Create ingredient emoji mapping:

```swift
extension String {
    var ingredientEmoji: String {
        let lowercased = self.lowercased()

        // Meat & Protein
        if lowercased.contains("鶏") || lowercased.contains("チキン") { return "🍗" }
        if lowercased.contains("豚") || lowercased.contains("ポーク") { return "🥩" }
        if lowercased.contains("牛") || lowercased.contains("ビーフ") { return "🥩" }
        if lowercased.contains("卵") { return "🥚" }
        if lowercased.contains("魚") { return "🐟" }

        // Vegetables
        if lowercased.contains("玉ねぎ") || lowercased.contains("たまねぎ") { return "🧅" }
        if lowercased.contains("にんじん") || lowercased.contains("人参") { return "🥕" }
        if lowercased.contains("キャベツ") { return "🥬" }
        if lowercased.contains("ピーマン") { return "🫑" }
        if lowercased.contains("トマト") { return "🍅" }
        if lowercased.contains("じゃがいも") || lowercased.contains("ジャガイモ") { return "🥔" }
        if lowercased.contains("ねぎ") { return "🌱" }

        // Grains & Carbs
        if lowercased.contains("ご飯") || lowercased.contains("米") { return "🍚" }
        if lowercased.contains("パン") { return "🍞" }
        if lowercased.contains("麺") { return "🍜" }

        // Dairy
        if lowercased.contains("牛乳") || lowercased.contains("ミルク") { return "🥛" }
        if lowercased.contains("チーズ") { return "🧀" }

        // Seasonings (catch-all for 適量)
        if lowercased.contains("醤油") || lowercased.contains("塩") ||
           lowercased.contains("砂糖") || lowercased.contains("みりん") ||
           lowercased.contains("こしょう") { return "🧂" }

        // Default
        return "🥫"
    }
}
```

### Step 2: Update ViewModel

**File**: `mealink/Features/Recipes/ViewModels/RecipeDetailViewModel.swift`

Replace existing implementation:

```swift
import Foundation

@MainActor
final class RecipeDetailViewModel: ObservableObject {
    @Published var recipe: RecipeDetail?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showSuccessToast = false
    @Published var showFeatureComingSoon = false

    private let dataProvider: DataProvider
    private let dailyPlanRepo: DailyPlanRepositoryProtocol?

    init(dataProvider: DataProvider, dailyPlanRepo: DailyPlanRepositoryProtocol? = nil) {
        self.dataProvider = dataProvider
        self.dailyPlanRepo = dailyPlanRepo
    }

    func loadRecipeDetail(recipeId: UUID) async {
        isLoading = true
        errorMessage = nil

        do {
            // Fetch summary
            let summaries = try await dataProvider.fetchRecipeSummary()
            guard let summary = summaries.first(where: { $0.recipe_id == recipeId }) else {
                errorMessage = "レシピが見つかりません"
                isLoading = false
                return
            }

            // Fetch ingredients with stock status
            let requirements = try await dataProvider.fetchRecipeRequirements(recipeId: recipeId)

            // Combine into RecipeDetail
            recipe = RecipeDetail(
                id: summary.recipe_id,
                name: summary.recipe_name,
                cuisine: summary.cuisine,
                cookTime: summary.cook_time,
                servings: summary.servings,
                photoUrl: summary.photo_url,
                canCook: summary.can_cook,
                shortageCount: summary.shortage_items_count,
                ingredients: requirements.map { req in
                    RecipeIngredientDetail(
                        name: req.ingredientName,
                        requiredAmount: req.requiredAmount.map(Double.init),
                        requiredUnit: req.requiredUnit,
                        inStockAmount: req.inStockAmount,
                        shortageAmount: req.shortageAmount
                    )
                }
            )
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func addToTodayDinner() async {
        guard let recipe = recipe, let repo = dailyPlanRepo else { return }

        do {
            try await repo.addRecipeToDinnerPlan(recipeId: recipe.id)
            showSuccessToast = true
        } catch {
            errorMessage = "献立への追加に失敗しました"
        }
    }

    func showComingSoonAlert() {
        showFeatureComingSoon = true
    }
}
```

### Step 3: Rewrite RecipeDetailView

**File**: `mealink/RecipeDetailView.swift`

Complete rewrite matching HTML design:

```swift
import SwiftUI

struct RecipeDetailView: View {
    let recipeId: UUID

    @StateObject private var viewModel: RecipeDetailViewModel
    @Environment(\.dismiss) private var dismiss

    init(recipeId: UUID) {
        self.recipeId = recipeId

        #if canImport(Supabase)
        let dataProvider = SupabaseDataProvider()
        let planRepo = DailyPlanRepository()
        #else
        let dataProvider = MockDataProvider()
        let planRepo = MockDailyPlanRepository()
        #endif

        _viewModel = StateObject(wrappedValue: RecipeDetailViewModel(
            dataProvider: dataProvider,
            dailyPlanRepo: planRepo
        ))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if let recipe = viewModel.recipe {
                    // Hero Section
                    HeroSection(
                        recipe: recipe,
                        onBack: { dismiss() }
                    )

                    // Recipe Header Card
                    RecipeHeaderCard(
                        recipe: recipe,
                        onAddToToday: { Task { await viewModel.addToTodayDinner() } },
                        onAddToPlan: { viewModel.showComingSoonAlert() },
                        onFavorite: { viewModel.showComingSoonAlert() }
                    )

                    // Ingredients Section
                    IngredientsSection(recipe: recipe, onShoppingList: { viewModel.showComingSoonAlert() })

                    // Cooking Steps Section (placeholder)
                    CookingStepsPlaceholder()
                } else if viewModel.isLoading {
                    LoadingView()
                } else if viewModel.errorMessage != nil {
                    ErrorView(message: viewModel.errorMessage ?? "")
                }
            }
        }
        .background(Color.bg)
        .navigationBarHidden(true)
        .task {
            await viewModel.loadRecipeDetail(recipeId: recipeId)
        }
        .overlay(alignment: .top) {
            if viewModel.showSuccessToast {
                SuccessToast(message: "今日の献立に追加しました")
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                viewModel.showSuccessToast = false
                            }
                        }
                    }
            }
        }
        .alert("機能は準備中です", isPresented: $viewModel.showFeatureComingSoon) {
            Button("OK") {}
        }
    }
}

// MARK: - Subviews

struct HeroSection: View {
    let recipe: RecipeDetail
    let onBack: () -> Void

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: recipe.canCook ?
                    [Color(hex: "#E8F5E9"), Color(hex: "#F1F8E9")] :
                    [Color(hex: "#FFE0B2"), Color(hex: "#FFF3E0")],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 300)

            // Emoji/Photo
            Text(recipe.photoUrl?.isEmpty ?? true ? "🍲" : "📷")
                .font(.system(size: 120))

            // Back button
            VStack {
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Color.text)
                            .frame(width: 44, height: 44)
                            .background(.white.opacity(0.9))
                            .clipShape(Circle())
                            .shadow(radius: 4)
                    }
                    .padding(.leading, 16)
                    .padding(.top, 60)

                    Spacer()

                    // Status badge
                    HStack(spacing: 6) {
                        Text(recipe.canCook ? "✓" : "⚠️")
                        Text(recipe.canCook ? "今すぐ作れる" : "不足 \(recipe.shortageCount)品")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        LinearGradient(
                            colors: recipe.canCook ?
                                [Color(hex: "#7CB342"), Color(hex: "#8BC34A")] :
                                [Color(hex: "#FF9800"), Color(hex: "#FFB300")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(20)
                    .shadow(radius: 4)
                    .padding(.trailing, 16)
                    .padding(.top, 60)
                }
                Spacer()
            }
            .frame(height: 300)
        }
    }
}

struct RecipeHeaderCard: View {
    let recipe: RecipeDetail
    let onAddToToday: () -> Void
    let onAddToPlan: () -> Void
    let onFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title + Favorite
            HStack(alignment: .top) {
                Text(recipe.name)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color.text)

                Spacer()

                Button(action: onFavorite) {
                    Text("♡")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.textLight)
                        .frame(width: 44, height: 44)
                        .background(Color.white)
                        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.border, lineWidth: 1.5))
                        .clipShape(Circle())
                }
                .disabled(true)
                .opacity(0.5)
            }

            // Meta tags
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                MetaTag(icon: "⏱️", label: "\(recipe.cookTime ?? 0)分")
                MetaTag(icon: "👥", label: "\(recipe.servings ?? 0)人前")
                MetaTag(icon: "🔥", label: "カロリー情報なし")
                if let cuisine = recipe.cuisine {
                    MetaTag(icon: "🍚", label: cuisine, highlighted: true)
                }
            }

            // CTA buttons
            HStack(spacing: 10) {
                Button(action: onAddToToday) {
                    HStack {
                        Text("🍳")
                        Text("今日作る")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [Color.primary, Color.primaryDark],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: Color.primary.opacity(0.35), radius: 8, y: 4)
                }

                Button(action: onAddToPlan) {
                    HStack {
                        Text("📅")
                        Text("献立に追加")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(Color.text)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.border, lineWidth: 1.5))
                    .cornerRadius(16)
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(28, corners: [.topLeft, .topRight])
        .offset(y: -28)
    }
}

struct IngredientsSection: View {
    let recipe: RecipeDetail
    let onShoppingList: () -> Void

    var missingIngredients: [RecipeIngredientDetail] {
        recipe.ingredients.filter { $0.status == .missing }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section header
            HStack {
                HStack(spacing: 8) {
                    Text("🥗")
                        .font(.system(size: 20))
                    Text("材料")
                        .font(.system(size: 18, weight: .bold))
                }

                Spacer()

                Text("\(recipe.servings ?? 2)人分")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.textLight)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.bg)
                    .cornerRadius(8)
            }

            // Ingredients list
            VStack(spacing: 2) {
                ForEach(recipe.ingredients.indices, id: \.self) { index in
                    IngredientRow(ingredient: recipe.ingredients[index])
                }
            }
            .background(Color.bg)
            .cornerRadius(16)

            // Missing alert
            if !missingIngredients.isEmpty {
                MissingIngredientsAlert(
                    missingIngredients: missingIngredients,
                    onShoppingList: onShoppingList
                )
            }
        }
        .padding(20)
        .background(Color.white)
        .padding(.top, 8)
    }
}

struct IngredientRow: View {
    let ingredient: RecipeIngredientDetail

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Text(ingredient.name.ingredientEmoji)
                .font(.system(size: 18))
                .frame(width: 36, height: 36)
                .background(ingredient.status == .missing ? Color(hex: "#FFEBEE") : Color.bg)
                .cornerRadius(10)

            // Name
            Text(ingredient.name)
                .font(.system(size: 15, weight: ingredient.status == .missing ? .semibold : .medium))
                .foregroundStyle(ingredient.status == .missing ? Color(hex: "#EF5350") : Color.text)

            Spacer()

            // Amount
            if let amount = ingredient.requiredAmount {
                Text("\(Int(amount)) \(ingredient.requiredUnit)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.text)
            } else {
                Text(ingredient.requiredUnit)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.text)
            }

            // Status
            StatusBadge(status: ingredient.status)
        }
        .padding(14)
        .background(ingredient.status == .missing ? Color(hex: "#FFF8F8") : Color.white)
    }
}

struct StatusBadge: View {
    let status: IngredientStatus

    var body: some View {
        Group {
            switch status {
            case .inStock:
                Text("✓")
                    .foregroundStyle(Color(hex: "#7CB342"))
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "#E8F5E9"))
            case .missing:
                Text("✗")
                    .foregroundStyle(Color(hex: "#EF5350"))
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "#FFEBEE"))
            case .seasoning:
                Text("調")
                    .font(.system(size: 10))
                    .foregroundStyle(Color.textLight)
                    .frame(width: 28, height: 28)
                    .background(Color.bg)
            case .unknown:
                Text("?")
                    .foregroundStyle(Color.textLight)
                    .frame(width: 28, height: 28)
                    .background(Color.bg)
            }
        }
        .font(.system(size: 14))
        .cornerRadius(14)
    }
}

struct MissingIngredientsAlert: View {
    let missingIngredients: [RecipeIngredientDetail]
    let onShoppingList: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Text("🛒")
                .font(.system(size: 20))
                .frame(width: 40, height: 40)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: Color(hex: "#FFB300").opacity(0.2), radius: 4)

            // Content
            VStack(alignment: .leading, spacing: 2) {
                Text("不足している材料があります")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.text)

                Text(missingIngredients.map { $0.name }.joined(separator: "、"))
                    .font(.system(size: 12))
                    .foregroundStyle(Color.textLight)
                    .lineLimit(1)
            }

            Spacer()

            // Button
            Button(action: onShoppingList) {
                Text("買い物リストへ")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#FFB300"), Color(hex: "#FFA000")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(10)
                    .shadow(color: Color(hex: "#FFB300").opacity(0.3), radius: 4)
            }
        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [Color(hex: "#FFF8E1"), Color(hex: "#FFFDE7")],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: "#FFE082"), lineWidth: 1.5))
        .cornerRadius(14)
    }
}

struct CookingStepsPlaceholder: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Text("👨‍🍳")
                    .font(.system(size: 20))
                Text("作り方")
                    .font(.system(size: 18, weight: .bold))
            }

            VStack(spacing: 12) {
                HStack {
                    Text("📝")
                        .font(.system(size: 40))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("作り方は準備中です")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.text)

                        Text("近日公開予定")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.textLight)
                    }

                    Spacer()
                }
                .padding(20)
                .background(Color.bg)
                .cornerRadius(16)
            }
        }
        .padding(20)
        .background(Color.white)
        .padding(.top, 8)
    }
}

struct MetaTag: View {
    let icon: String
    let label: String
    var highlighted: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            Text(icon)
                .font(.system(size: 14))
            Text(label)
                .font(.system(size: 13, weight: .semibold))
        }
        .foregroundStyle(highlighted ? Color.primaryDark : Color.text)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(highlighted ? Color.primaryLight : Color.bg)
        .cornerRadius(10)
    }
}

// Helper extensions
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted))
        var hexNumber: UInt64 = 0
        scanner.scanHexInt64(&hexNumber)

        let r = Double((hexNumber & 0xff0000) >> 16) / 255
        let g = Double((hexNumber & 0x00ff00) >> 8) / 255
        let b = Double(hexNumber & 0x0000ff) / 255

        self.init(red: r, green: g, blue: b)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct SuccessToast: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(Color.primary)
            .cornerRadius(16)
            .shadow(radius: 8)
            .padding(.top, 50)
    }
}

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("読み込み中...")
                .font(.system(size: 14))
                .foregroundStyle(Color.textLight)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct ErrorView: View {
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Text("❌")
                .font(.system(size: 48))
            Text(message)
                .font(.system(size: 14))
                .foregroundStyle(Color.textLight)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
```

### Step 4: Update Navigation

**File**: `mealink/TodayMenuView.swift`

Update recipe card navigation (find existing NavigationLink and replace):

```swift
NavigationLink(destination: RecipeDetailView(recipeId: recipe.recipe_id)) {
    RecipeCard(recipe: recipe)
}
.buttonStyle(.plain)
```

Also update `HomeView` in `ContentView.swift` if recipe cards navigate to detail:

```swift
NavigationLink(destination: RecipeDetailView(recipeId: recipe.recipe_id)) {
    MainMenuCard(recipe: recipe)
}
.buttonStyle(.plain)
```

### Step 5: Test & Polish

1. Build and run app
2. Navigate to recipe detail from TodayMenuView
3. Verify all sections render correctly
4. Test "今日作る" button adds to dinner plan
5. Test "準備中" alerts show for unimplemented features
6. Test with recipes that can/cannot be made
7. Verify missing ingredients are highlighted correctly

---

## Success Criteria

- ✅ Recipe detail screen matches HTML design (excluding missing DB features)
- ✅ Displays recipe name, cuisine, cook time, servings correctly
- ✅ Shows all ingredients with correct amounts and units
- ✅ Highlights missing ingredients in red
- ✅ Shows green "✓ 今すぐ作れる" badge when can_cook = true
- ✅ Shows orange "⚠️ 不足 N品" badge when can_cook = false
- ✅ "今日作る" button adds recipe to today's dinner plan
- ✅ Back button navigates back to previous screen
- ✅ Loading and error states handled gracefully
- ✅ Works with both emoji and photo_url (when available)

---

## Verification

1. **Test with recipe that can be made**:
   - Badge should be green "✓ 今すぐ作れる"
   - All ingredients should have ✓ status
   - No missing alert should show

2. **Test with recipe missing ingredients**:
   - Badge should be orange "⚠️ 不足 N品"
   - Missing ingredients should be highlighted red with ✗
   - Missing alert should list ingredients with "買い物リストへ" button

3. **Test "今日作る" button**:
   - Should call `addToTodayDinner()`
   - Recipe should appear in home screen after success

4. **Test navigation**:
   - Tap recipe card → detail screen opens
   - Tap back button → returns to previous screen

---

## User Decisions (Confirmed)

1. **Cooking steps**: ✅ Show placeholder message "作り方は準備中です"
2. **Calories**: ✅ Show tag with "カロリー情報なし" text
3. **Favorite button**: ✅ Show button but disabled (no action)
4. **"献立に追加" button**: ✅ Show alert "機能は準備中です" when tapped
5. **Missing ingredients alert**: Will implement "買い物リストへ" button but show "準備中" message for now
6. **Ingredient icons**: ✅ Use emoji mapping based on ingredient name (as described in plan)

---

## Estimated Complexity

- **Low**: Models, ViewModel updates, ingredient emoji mapping
- **Medium**: UI implementation (hero, cards, ingredient rows)
- **High**: None (all data available, no complex logic)

**Total Estimate**: 2-3 hours of focused implementation
