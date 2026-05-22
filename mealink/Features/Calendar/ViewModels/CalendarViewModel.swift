//
//  CalendarViewModel.swift
//  mealink
//
//  ViewModel for calendar view with meal records
//

import Foundation
import SwiftUI
import Combine

// MARK: - Calendar Day Model

struct CalendarDay: Identifiable {
    let id = UUID()
    let date: Date
    let dateString: String  // "YYYY-MM-DD"
    let dayNumber: Int
    let isCurrentMonth: Bool
    let isToday: Bool
}

extension CalendarDay {
    struct DateItem: Identifiable {
        let id = UUID()
        let dateString: String
    }
}

// MARK: - Calendar ViewModel

@MainActor
final class CalendarViewModel: ObservableObject {
    @Published var currentMonth: Date = Date()
    @Published var calendarDays: [CalendarDay] = []
    @Published var mealItems: [CalendarMealItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedDate: String?
    @Published var selectedDateItem: CalendarDay.DateItem?

    private let repository = MealRecordRepository()
    private let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? .current
        cal.locale = Locale(identifier: "ja_JP")
        return cal
    }()

    var currentMonthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: currentMonth)
    }

    var weekdaySymbols: [String] {
        ["日", "月", "火", "水", "木", "金", "土"]
    }

    func loadCalendar() async {
        isLoading = true
        errorMessage = nil

        do {
            // Generate calendar days for current month
            calendarDays = generateCalendarDays()

            // Fetch meal data for the month
            let (startDate, endDate) = getMonthDateRange()
            guard let repo = repository else {
                throw NSError(domain: "Calendar", code: -1, userInfo: [NSLocalizedDescriptionKey: "Repository not available"])
            }

            mealItems = try await repo.fetchCalendarMeals(
                startDate: startDate,
                endDate: endDate,
                mealSlot: "all"
            )
        } catch {
            errorMessage = "カレンダーの読み込みに失敗しました: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func getMealForDay(_ day: CalendarDay) -> CalendarMealItem? {
        return mealItems.first { $0.recordDate == day.dateString }
    }

    func mealCount(for day: CalendarDay) -> Int {
        mealItems.filter { $0.recordDate == day.dateString }.count
    }

    func previousMonth() {
        guard let newMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) else { return }
        currentMonth = newMonth
        Task { await loadCalendar() }
    }

    func nextMonth() {
        guard let newMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) else { return }
        currentMonth = newMonth
        Task { await loadCalendar() }
    }

    private func generateCalendarDays() -> [CalendarDay] {
        var days: [CalendarDay] = []

        // Get first day of month
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let firstDayOfMonth = calendar.date(from: components) else { return [] }

        // Get weekday of first day (1 = Sunday, 7 = Saturday)
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)

        // Get number of days in month
        guard let daysInMonth = calendar.range(of: .day, in: .month, for: currentMonth)?.count else { return [] }

        // Add previous month's days to fill the first week
        let previousMonthDays = firstWeekday - 1
        if previousMonthDays > 0, let previousMonth = calendar.date(byAdding: .month, value: -1, to: firstDayOfMonth) {
            let prevMonthComponents = calendar.dateComponents([.year, .month], from: previousMonth)
            if let daysInPrevMonth = calendar.range(of: .day, in: .month, for: previousMonth)?.count {
                for day in (daysInPrevMonth - previousMonthDays + 1)...daysInPrevMonth {
                    if let date = calendar.date(from: DateComponents(year: prevMonthComponents.year, month: prevMonthComponents.month, day: day)) {
                        days.append(CalendarDay(
                            date: date,
                            dateString: DateFormatterUtil.toString(date),
                            dayNumber: day,
                            isCurrentMonth: false,
                            isToday: false
                        ))
                    }
                }
            }
        }

        // Add current month's days
        let today = calendar.startOfDay(for: Date())
        for day in 1...daysInMonth {
            if let date = calendar.date(from: DateComponents(year: components.year, month: components.month, day: day)) {
                let isToday = calendar.isDate(date, inSameDayAs: today)
                days.append(CalendarDay(
                    date: date,
                    dateString: DateFormatterUtil.toString(date),
                    dayNumber: day,
                    isCurrentMonth: true,
                    isToday: isToday
                ))
            }
        }

        // Add next month's days to complete the grid (6 weeks = 42 days)
        let remainingDays = 42 - days.count
        if remainingDays > 0, let nextMonth = calendar.date(byAdding: .month, value: 1, to: firstDayOfMonth) {
            let nextMonthComponents = calendar.dateComponents([.year, .month], from: nextMonth)
            for day in 1...remainingDays {
                if let date = calendar.date(from: DateComponents(year: nextMonthComponents.year, month: nextMonthComponents.month, day: day)) {
                    days.append(CalendarDay(
                        date: date,
                        dateString: DateFormatterUtil.toString(date),
                        dayNumber: day,
                        isCurrentMonth: false,
                        isToday: false
                    ))
                }
            }
        }

        return days
    }

    private func getMonthDateRange() -> (String, String) {
        // Get first day of month
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let firstDay = calendar.date(from: components),
              let lastDay = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: firstDay) else {
            return ("", "")
        }

        return (DateFormatterUtil.toString(firstDay), DateFormatterUtil.toString(lastDay))
    }
}
