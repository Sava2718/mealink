import SwiftUI
import Combine

struct MyRecipesView: View {
    var onBack: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = MyRecipesViewModel()
    @State private var selectedMode: Mode = .recipes
    @State private var selectedRecipe: SavedMyRecipeItem?
    @State private var selectedHistoryRecipeId: UUID?
    @State private var recipeToDelete: SavedMyRecipeItem?

    enum Mode: String, CaseIterable, Identifiable {
        case recipes = "マイレシピ"
        case history = "調理履歴"

        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            content
        }
        .interactiveSwipeBack(isEnabled: selectedRecipe == nil, onDismiss: close)
        .alert("マイレシピを削除", isPresented: Binding(
            get: { recipeToDelete != nil },
            set: { if !$0 { recipeToDelete = nil } }
        )) {
            Button("削除", role: .destructive) {
                if let recipe = recipeToDelete {
                    Task { await viewModel.deleteRecipe(id: recipe.id) }
                    recipeToDelete = nil
                }
            }
            Button("キャンセル", role: .cancel) { recipeToDelete = nil }
        } message: {
            Text("「\(recipeToDelete?.title ?? "")」を削除しますか？この操作は取り消せません。")
        }
        .sheet(item: $viewModel.selectedDateItem) { dateItem in
            CookingHistoryDateSheet(
                dateString: dateItem.dateString,
                events: viewModel.events(for: dateItem.dateString),
                onCookAgain: { event in
                    guard let sourceRecipeId = event.sourceRecipeId else { return }
                    viewModel.selectedDateItem = nil
                    // シートを閉じてから詳細へ遷移する（保存済み編集は詳細側で自動復元される）
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        selectedHistoryRecipeId = sourceRecipeId
                    }
                }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                HairlineView()
                titleSection
                modePicker

                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 48)
                } else if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(Typography.caption)
                        .foregroundStyle(Color.clay)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 24)
                } else {
                    switch selectedMode {
                    case .recipes:
                        recipeList
                    case .history:
                        historyCalendar
                    }
                }
            }
            .padding(.top, Spacing.xl)
            .padding(.bottom, 100)
        }
        .background(Color.bg)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task { await viewModel.loadInitial() }
        .navigationDestination(item: $selectedRecipe) { recipe in
            if let sourceRecipeId = recipe.sourceRecipeId {
                RecipeDetailView(recipeId: sourceRecipeId, savedRecipe: recipe)
            } else {
                MyRecipeSourceMissingView()
            }
        }
        .navigationDestination(item: $selectedHistoryRecipeId) { recipeId in
            RecipeDetailView(recipeId: recipeId)
        }
    }

    private var header: some View {
        HStack {
            Button(action: close) {
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    .frame(width: 34, height: 34)
                    .overlay(
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .light))
                            .foregroundStyle(Color.ink)
                    )
            }
            .buttonStyle(.plain)
            Spacer()
            EyebrowText(text: "Cooking records")
            Spacer()
            Color.clear.frame(width: 34, height: 34)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 14)
    }

    private func close() {
        if let onBack {
            onBack()
        } else {
            dismiss()
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("マイレシピ・調理履歴")
                .font(.custom("HiraMinProN-W6", size: 26))
                .foregroundStyle(Color.ink)
            Text("調理履歴は作った日、食事カレンダーは食べた日。ここでは作った料理を一覧で見返します。")
                .font(Typography.small)
                .foregroundStyle(Color.sub)
                .lineSpacing(3)
        }
        .padding(.horizontal, 22)
        .padding(.top, 28)
        .padding(.bottom, 18)
    }

    private var modePicker: some View {
        Picker("表示", selection: $selectedMode) {
            ForEach(Mode.allCases) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }

    private var recipeList: some View {
        Group {
            if viewModel.savedRecipes.isEmpty {
                emptyState(title: "まだマイレシピがありません", icon: "book.closed")
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(viewModel.savedRecipes.enumerated()), id: \.element.id) { index, recipe in
                        if index > 0 { HairlineView() }
                        Button {
                            selectedRecipe = recipe
                        } label: {
                            SavedMyRecipeRow(recipe: recipe)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) {
                                recipeToDelete = recipe
                            } label: {
                                Label("削除", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding(.horizontal, 22)
            }
        }
    }

    private var historyCalendar: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button {
                    viewModel.previousMonth()
                } label: {
                    monthButtonIcon("chevron.left")
                }
                .buttonStyle(.plain)

                Spacer()

                Text(viewModel.currentMonthTitle)
                    .font(.custom("HiraMinProN-W6", size: 22))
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

            HStack(spacing: 0) {
                ForEach(viewModel.weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(Typography.caption)
                        .foregroundStyle(Color.muted)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 22)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                ForEach(viewModel.calendarDays) { day in
                    let events = viewModel.events(for: day.dateString)
                    CookingHistoryDayCell(day: day, eventCount: events.count)
                        .onTapGesture {
                            if !events.isEmpty {
                                viewModel.selectedDateItem = CalendarDay.DateItem(dateString: day.dateString)
                            }
                        }
                }
            }
            .padding(.horizontal, 22)
        }
        .padding(.top, 4)
    }

    private func emptyState(title: String, icon: String) -> some View {
        VStack(spacing: 14) {
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 21, weight: .light))
                        .foregroundStyle(Color.ink)
                )
            Text(title)
                .font(Typography.bodySerif)
                .foregroundStyle(Color.sub)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 22)
        .padding(.vertical, 44)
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

private struct MyRecipeSourceMissingView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 21, weight: .light))
                        .foregroundStyle(Color.ink)
                )
            Text("元のレシピが見つかりません")
                .font(Typography.bodySerif)
                .foregroundStyle(Color.sub)
            Button("戻る") { dismiss() }
                .buttonStyle(GhostButtonStyle())
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.bg)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}

@MainActor
final class MyRecipesViewModel: ObservableObject {
    @Published var savedRecipes: [SavedMyRecipeItem] = []
    @Published var events: [CookingEventItem] = []
    @Published var calendarDays: [CalendarDay] = []
    @Published var currentMonth = Date()
    @Published var selectedDateItem: CalendarDay.DateItem?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let repository = SupabaseCookingEventRepository()
    private let myRecipeRepository = MyRecipeRepository()
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? .current
        calendar.locale = Locale(identifier: "ja_JP")
        return calendar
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

    func loadInitial() async {
        isLoading = true
        errorMessage = nil
        do {
            calendarDays = generateCalendarDays()
            guard let repository else {
                throw NSError(domain: "CookingEvent", code: -1, userInfo: [NSLocalizedDescriptionKey: "調理履歴機能が利用できません"])
            }
            events = try await repository.fetchRecentEvents(limit: 80)
            savedRecipes = try await myRecipeRepository?.fetchSavedRecipes(limit: 80) ?? []
        } catch {
            errorMessage = "調理履歴の読み込みに失敗しました: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func deleteRecipe(id: UUID) async {
        guard let repo = myRecipeRepository else { return }
        do {
            try await repo.deleteRecipe(id: id)
            savedRecipes.removeAll { $0.id == id }
        } catch {
            errorMessage = "削除に失敗しました: \(error.localizedDescription)"
        }
    }

    func events(for dateString: String) -> [CookingEventItem] {
        events.filter { $0.cookedDateString == dateString }
    }

    func previousMonth() {
        guard let newMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) else { return }
        currentMonth = newMonth
        Task { await reloadMonthKeepingList() }
    }

    func nextMonth() {
        guard let newMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) else { return }
        currentMonth = newMonth
        Task { await reloadMonthKeepingList() }
    }

    private func reloadMonthKeepingList() async {
        isLoading = true
        errorMessage = nil
        do {
            calendarDays = generateCalendarDays()
            let range = monthDateRange()
            guard let repository else {
                throw NSError(domain: "CookingEvent", code: -1, userInfo: [NSLocalizedDescriptionKey: "調理履歴機能が利用できません"])
            }
            let monthEvents = try await repository.fetchEvents(startDate: range.start, endDate: range.end)
            let existingOtherMonthEvents = events.filter { event in
                !calendarDays.contains(where: { $0.dateString == event.cookedDateString })
            }
            events = (monthEvents + existingOtherMonthEvents).uniquedById()
        } catch {
            errorMessage = "調理履歴の読み込みに失敗しました: \(error.localizedDescription)"
        }
        isLoading = false
    }

    private func generateCalendarDays() -> [CalendarDay] {
        var days: [CalendarDay] = []
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let firstDayOfMonth = calendar.date(from: components) else { return [] }
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)
        guard let daysInMonth = calendar.range(of: .day, in: .month, for: currentMonth)?.count else { return [] }

        let previousMonthDays = firstWeekday - 1
        if previousMonthDays > 0, let previousMonth = calendar.date(byAdding: .month, value: -1, to: firstDayOfMonth) {
            let previousComponents = calendar.dateComponents([.year, .month], from: previousMonth)
            if let daysInPreviousMonth = calendar.range(of: .day, in: .month, for: previousMonth)?.count {
                for day in (daysInPreviousMonth - previousMonthDays + 1)...daysInPreviousMonth {
                    if let date = calendar.date(from: DateComponents(year: previousComponents.year, month: previousComponents.month, day: day)) {
                        days.append(makeDay(date: date, day: day, isCurrentMonth: false))
                    }
                }
            }
        }

        for day in 1...daysInMonth {
            if let date = calendar.date(from: DateComponents(year: components.year, month: components.month, day: day)) {
                days.append(makeDay(date: date, day: day, isCurrentMonth: true))
            }
        }

        let remainingDays = 42 - days.count
        if remainingDays > 0, let nextMonth = calendar.date(byAdding: .month, value: 1, to: firstDayOfMonth) {
            let nextComponents = calendar.dateComponents([.year, .month], from: nextMonth)
            for day in 1...remainingDays {
                if let date = calendar.date(from: DateComponents(year: nextComponents.year, month: nextComponents.month, day: day)) {
                    days.append(makeDay(date: date, day: day, isCurrentMonth: false))
                }
            }
        }

        return days
    }

    private func makeDay(date: Date, day: Int, isCurrentMonth: Bool) -> CalendarDay {
        CalendarDay(
            date: date,
            dateString: DateFormatterUtil.toString(date),
            dayNumber: day,
            isCurrentMonth: isCurrentMonth,
            isToday: calendar.isDate(date, inSameDayAs: Date())
        )
    }

    private func monthDateRange() -> (start: String, end: String) {
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let firstDay = calendar.date(from: components),
              let lastDay = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: firstDay) else {
            return ("", "")
        }
        return (DateFormatterUtil.toString(firstDay), DateFormatterUtil.toString(lastDay))
    }
}

private struct SavedMyRecipeRow: View {
    let recipe: SavedMyRecipeItem

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: "book.closed")
                        .font(.system(size: 19, weight: .light))
                        .foregroundStyle(Color.ink)
                )

            VStack(alignment: .leading, spacing: 5) {
                Text(recipe.title)
                    .font(Typography.bodySerif)
                    .foregroundStyle(Color.ink)
                    .lineLimit(2)
                Text("\(QuantityFormatter.format(recipe.servings))人前")
                    .font(Typography.caption)
                    .foregroundStyle(Color.sub)
                Text(recipe.ingredientSummary)
                    .font(Typography.caption)
                    .foregroundStyle(Color.muted)
                    .lineLimit(1)
            }

            Spacer()

            if recipe.sourceRecipeId != nil {
                Text("また作る")
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.bg)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.ink)
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
            }
        }
        .padding(.vertical, 14)
    }
}

private struct CookingEventRow: View {
    let event: CookingEventItem

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(Color.hairlineStrong, lineWidth: 0.5)
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: "frying.pan")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(Color.ink)
                )

            VStack(alignment: .leading, spacing: 5) {
                Text(event.title)
                    .font(Typography.bodySerif)
                    .foregroundStyle(Color.ink)
                    .lineLimit(2)
                Text(event.cookedDateLabel)
                    .font(Typography.caption)
                    .foregroundStyle(Color.sub)
                Text("\(QuantityFormatter.format(event.servingsMade))人前")
                    .font(Typography.caption)
                    .foregroundStyle(Color.sub)
                Text(event.ingredientSummary)
                    .font(Typography.caption)
                    .foregroundStyle(Color.muted)
                    .lineLimit(1)
            }

            Spacer()

            if event.sourceRecipeId != nil {
                Text("また作る")
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.bg)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.ink)
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
            }

            if event.wasEdited {
                Text("アレンジ")
                    .font(Typography.caption)
                    .foregroundStyle(Color.ink)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .overlay(
                        RoundedRectangle(cornerRadius: CornerRadius.v2)
                            .stroke(Color.hairlineStrong, lineWidth: 0.5)
                    )
            }
        }
        .padding(.vertical, 14)
    }
}

private struct CookingHistoryDayCell: View {
    let day: CalendarDay
    let eventCount: Int

    var body: some View {
        VStack(spacing: 4) {
            Text("\(day.dayNumber)")
                .font(Typography.caption)
                .fontWeight(day.isToday ? .bold : .regular)
                .foregroundStyle(textColor)

            if eventCount > 0 {
                Circle()
                    .fill(Color.ink)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Text("\(eventCount)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.bg)
                    )
            } else {
                Color.clear.frame(width: 30, height: 30)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(backgroundColor)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.v2)
                .stroke(day.isToday ? Color.ink : Color.clear, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
    }

    private var textColor: Color {
        if !day.isCurrentMonth {
            return Color.muted.opacity(0.45)
        }
        return Color.ink
    }

    private var backgroundColor: Color {
        if eventCount > 0 {
            return Color.surface
        }
        return day.isToday ? Color.surfaceSunken : Color.bg
    }
}

private struct CookingHistoryDateSheet: View {
    let dateString: String
    let events: [CookingEventItem]
    var onCookAgain: ((CookingEventItem) -> Void)?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    EyebrowText(text: "Cooking history")
                    if let date = DateFormatterUtil.toDate(dateString) {
                        Text(DateFormatterUtil.jpMonthDayWeekday.string(from: date))
                            .font(.custom("HiraMinProN-W6", size: 22))
                            .foregroundStyle(Color.ink)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 24)
                .padding(.bottom, 16)

                HairlineView()

                VStack(spacing: 0) {
                    ForEach(Array(events.enumerated()), id: \.element.id) { index, event in
                        if index > 0 { HairlineView() }
                        Button {
                            onCookAgain?(event)
                        } label: {
                            CookingEventRow(event: event)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(event.sourceRecipeId == nil)
                        .padding(.horizontal, 22)
                    }
                }
            }
            .padding(.bottom, 40)
        }
        .background(Color.bg)
    }
}

private extension Array where Element == CookingEventItem {
    func uniquedById() -> [CookingEventItem] {
        var seen = Set<UUID>()
        return filter { seen.insert($0.id).inserted }
            .sorted { $0.cookedAt > $1.cookedAt }
    }
}
