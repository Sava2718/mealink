//
//  CalendarView.swift
//  mealink
//
//  Main calendar view showing meal records in monthly grid
//

import SwiftUI

struct CalendarView: View {
    var onBack: (() -> Void)?
    var embedsInNavigationStack = false

    @StateObject private var viewModel = CalendarViewModel()
    @Environment(\.dismiss) private var dismiss

    @ViewBuilder
    var body: some View {
        if embedsInNavigationStack {
            NavigationStack {
                content
            }
            .interactiveSwipeBack(isEnabled: viewModel.selectedDateItem == nil, onDismiss: close)
        } else {
            content
                .interactiveSwipeBack(isEnabled: viewModel.selectedDateItem == nil, onDismiss: close)
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                HStack {
                    Button(action: close) {
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(Color.hairlineStrong, lineWidth: 0.5)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .light))
                                    .foregroundStyle(Color.ink)
                            )
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    EyebrowText(text: "Meal calendar")

                    Spacer()

                    Color.clear.frame(width: 32, height: 32)
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)
                .padding(.bottom, 4)

                HairlineView()

                VStack(alignment: .leading, spacing: 6) {
                    Text("食べた記録カレンダー")
                        .font(.custom("HiraMinProN-W6", size: 24))
                        .foregroundStyle(Color.ink)
                    Text("ここは食べた日の記録です。作った日はマイレシピ・調理履歴で確認できます。")
                        .font(Typography.small)
                        .foregroundStyle(Color.sub)
                        .lineSpacing(3)
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)

                // Month selector
                HStack {
                    Button {
                        viewModel.previousMonth()
                    } label: {
                        monthButtonIcon("chevron.left")
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(viewModel.currentMonthTitle)
                        .font(.custom("HiraMinProN-W6", size: 24))
                        .foregroundStyle(Color.ink)

                    Spacer()

                    Button {
                        viewModel.nextMonth()
                    } label: {
                        monthButtonIcon("chevron.right")
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)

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
                                mealItem: viewModel.getMealForDay(day),
                                mealCount: viewModel.mealCount(for: day)
                            )
                            .onTapGesture {
                                if viewModel.getMealForDay(day) != nil {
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
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadCalendar()
        }
        .navigationDestination(
            isPresented: Binding(
                get: { viewModel.selectedDateItem != nil },
                set: { isPresented in
                    if !isPresented {
                        viewModel.selectedDateItem = nil
                    }
                }
            )
        ) {
            if let dateItem = viewModel.selectedDateItem {
                MealRecordDetailView(date: dateItem.dateString)
            }
        }
    }

    private func close() {
        if let onBack {
            onBack()
        } else {
            dismiss()
        }
    }

    private func monthButtonIcon(_ systemName: String) -> some View {
        RoundedRectangle(cornerRadius: CornerRadius.v2)
            .stroke(Color.hairlineStrong, lineWidth: 0.5)
            .frame(width: 32, height: 32)
            .overlay(
                Image(systemName: systemName)
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(Color.ink)
            )
    }
}
