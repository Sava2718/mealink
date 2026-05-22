//
//  MealRecordRepositoryProtocol.swift
//  mealink
//
//  Protocol for meal record operations
//

import Foundation

protocol MealRecordRepositoryProtocol {
    /// Record a meal from today's dinner plan
    /// - Parameters:
    ///   - date: Date in "YYYY-MM-DD" format
    ///   - mealSlot: Meal slot (breakfast, lunch, dinner, snack)
    /// - Returns: UUID of the created meal record
    func recordMeal(date: String, mealSlot: String) async throws -> UUID

    /// Record a single completed recipe for a date and meal slot
    /// - Parameters:
    ///   - date: Date in "YYYY-MM-DD" format
    ///   - mealSlot: Meal slot (breakfast, lunch, dinner, snack)
    ///   - recipeId: Recipe to attach to the meal record
    /// - Returns: UUID of the meal record
    func recordRecipe(date: String, mealSlot: String, recipeId: UUID) async throws -> UUID

    /// Fetch calendar data for a date range
    /// - Parameters:
    ///   - startDate: Start date in "YYYY-MM-DD" format
    ///   - endDate: End date in "YYYY-MM-DD" format
    ///   - mealSlot: Meal slot to filter by. Pass "all" to fetch all slots.
    /// - Returns: Array of calendar meal items
    func fetchCalendarMeals(startDate: String, endDate: String, mealSlot: String) async throws -> [CalendarMealItem]

    /// Fetch detailed record for a specific date
    /// - Parameters:
    ///   - date: Date in "YYYY-MM-DD" format
    ///   - mealSlot: Meal slot to fetch. Pass "all" to fetch all slots.
    /// - Returns: Array of meal record details (recipes)
    func fetchMealRecordDetail(date: String, mealSlot: String) async throws -> [MealRecordDetail]
}
