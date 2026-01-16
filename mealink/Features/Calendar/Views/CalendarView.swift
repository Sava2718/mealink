//
//  CalendarView.swift
//  mealink
//
//  Main calendar view showing meal records in monthly grid
//

import SwiftUI

struct CalendarView: View {
    @StateObject private var viewModel = CalendarViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    // Month selector
                    HStack {
                        Button {
                            viewModel.previousMonth()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(Color.textColor)
                        }

                        Spacer()

                        Text(viewModel.currentMonthTitle)
                            .font(Typography.pageTitle)
                            .foregroundStyle(Color.textColor)

                        Spacer()

                        Button {
                            viewModel.nextMonth()
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(Color.textColor)
                        }
                    }
                    .padding(.horizontal, Spacing.lg)

                    // Weekday headers
                    HStack(spacing: 0) {
                        ForEach(viewModel.weekdaySymbols, id: \.self) { symbol in
                            Text(symbol)
                                .font(Typography.caption)
                                .foregroundStyle(Color.textLight)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, Spacing.lg)

                    // Calendar grid
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.xxxl)
                    } else if let error = viewModel.errorMessage {
                        VStack(spacing: Spacing.md) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 48))
                                .foregroundStyle(Color.danger)
                            Text(error)
                                .font(Typography.body)
                                .foregroundStyle(Color.danger)
                                .multilineTextAlignment(.center)
                        }
                        .padding()
                    } else {
                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7),
                            spacing: 8
                        ) {
                            ForEach(viewModel.calendarDays) { day in
                                CalendarDayCell(
                                    day: day,
                                    mealItem: viewModel.getMealForDay(day)
                                )
                                .onTapGesture {
                                    if let meal = viewModel.getMealForDay(day) {
                                        viewModel.selectedDateItem = CalendarDay.DateItem(dateString: day.dateString)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                }
                .padding(.top, Spacing.xl)
                .padding(.bottom, 100)
            }
            .background(Color.bg)
            .navigationTitle("食事記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadCalendar()
            }
            .sheet(item: $viewModel.selectedDateItem) { dateItem in
                MealRecordDetailView(date: dateItem.dateString)
            }
        }
    }
}
