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

    /// Fetch calendar data for a date range
    /// - Parameters:
    ///   - startDate: Start date in "YYYY-MM-DD" format
    ///   - endDate: End date in "YYYY-MM-DD" format
    ///   - mealSlot: Meal slot to filter by
    /// - Returns: Array of calendar meal items
    func fetchCalendarMeals(startDate: String, endDate: String, mealSlot: String) async throws -> [CalendarMealItem]

    /// Fetch detailed record for a specific date
    /// - Parameters:
    ///   - date: Date in "YYYY-MM-DD" format
    ///   - mealSlot: Meal slot to fetch
    /// - Returns: Array of meal record details (recipes)
    func fetchMealRecordDetail(date: String, mealSlot: String) async throws -> [MealRecordDetail]
}
