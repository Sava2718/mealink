//
//  Components.swift
//  mealink
//
//  Reusable UI components with updated design system
//

import SwiftUI
import UIKit

// MARK: - Category Chip

struct CategoryChip: View {
    let label: String
    let selected: Bool

    var body: some View {
        Text(label)
            .font(Typography.smallMedium)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(selected ? Color.secondary : Color.card)
            .foregroundStyle(selected ? Color.bg : Color.textLight)
            .clipShape(Capsule())
    }
}

// MARK: - Tag View

struct TagView: View {
    let text: String
    var color: Color? = nil
    var textColor: Color? = nil

    var body: some View {
        Text(text)
            .font(Typography.captionSemibold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(color ?? Color.success.opacity(0.15))
            .foregroundStyle(textColor ?? Color.success)
            .clipShape(Capsule())
    }
}

// MARK: - Action Card

struct ActionCard: View {
    let color: Color
    let icon: String
    let title: String
    let description: String
    let actionLabel: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.15))
                .frame(width: 48, height: 48)
                .overlay(Image(systemName: icon).foregroundStyle(color))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Typography.sectionTitle)
                    .foregroundStyle(Color.textColor)
                Text(description)
                    .font(Typography.bodyMedium)
                    .foregroundStyle(Color.textLight)
            }
            Spacer()
            Button(action: action) {
                Text(actionLabel)
                    .font(Typography.bodySemibold)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(color.opacity(0.12))
                    .foregroundStyle(color)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .cardStyle(cornerRadius: CornerRadius.xxl, padding: Spacing.lg)
    }
}

// MARK: - Inventory Card View

struct InventoryCardView: View {
    let item: InventoryItem

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            // Icon background
            RoundedRectangle(cornerRadius: CornerRadius.lg)
                .fill(Color.bg)
                .frame(width: 50, height: 50)
                .overlay(
                    Text(item.emoji)
                        .font(.system(size: 28))
                )

            // Info section
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(item.name)
                        .font(Typography.bodySemibold)
                        .foregroundStyle(Color.textColor)
                    Spacer()
                    Text(item.quantityLabel)
                        .font(Typography.bodySemibold)
                        .foregroundStyle(Color.textColor)
                }

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.border)
                            .frame(height: 6)

                        RoundedRectangle(cornerRadius: 3)
                            .fill(progressColor(for: item))
                            .frame(width: geo.size.width * CGFloat(item.fill), height: 6)
                    }
                }
                .frame(height: 6)

                // Expiry text
                if let expires = item.expiresAt, !expires.isEmpty {
                    let daysLeft = calculateDaysLeft(expires)
                    if let days = daysLeft {
                        Text("\(days <= 2 ? "⚠️ " : "")あと\(days)日")
                            .font(Typography.tinyRegular)
                            .foregroundStyle(expiryTextColor(daysLeft: days))
                    } else {
                        Text("期限: \(expires)")
                            .font(Typography.tinyRegular)
                            .foregroundStyle(Color.textLight)
                    }
                }
            }
        }
        .padding(14)
        .background(Color.card)
        .cornerRadius(CornerRadius.xl)
        .shadow(
            color: ShadowStyle.standard.color,
            radius: ShadowStyle.standard.radius,
            x: ShadowStyle.standard.x,
            y: ShadowStyle.standard.y
        )
    }

    private func progressColor(for item: InventoryItem) -> Color {
        if let expires = item.expiresAt, !expires.isEmpty {
            let days = calculateDaysLeft(expires)
            if let d = days {
                if d <= 2 { return Color.danger }
                if d <= 5 { return Color.warning }
            }
        }
        return Color.accent
    }

    private func expiryTextColor(daysLeft: Int) -> Color {
        if daysLeft <= 2 { return Color.danger }
        if daysLeft <= 5 { return Color.warning }
        return Color.textLight
    }

    private func calculateDaysLeft(_ dateString: String) -> Int? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let expiryDate = formatter.date(from: dateString) else { return nil }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: expiryDate)
        return components.day
    }
}

// MARK: - Score Ring

struct ScoreRing: View {
    let score: Int

    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(Color.border, lineWidth: 12)
                .frame(width: 140, height: 140)

            // Score circle
            Circle()
                .trim(from: 0, to: CGFloat(score) / 100)
                .stroke(Color.primary, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .frame(width: 140, height: 140)
                .rotationEffect(.degrees(-90))

            // Score text
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text("\(score)")
                    .font(Typography.scoreNumber)
                    .foregroundStyle(Color.textColor)
                Text("点")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.textLight)
            }
        }
    }
}

// MARK: - Radar Chart

struct RadarChart: View {
    let values: [Double]
    let labels: [String]

    var body: some View {
        GeometryReader { geo in
            let radius = min(geo.size.width, geo.size.height) / 2 * 0.9
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let sides = max(values.count, 3)
            let labelPairs = Array(zip(0..<sides, labels))

            ZStack {
                // Grid circles
                ForEach(1..<5) { i in
                    Polygon(sides: sides, scale: Double(i) / 4.0)
                        .stroke(Color.muted.opacity(0.3), lineWidth: 1)
                }

                // Data polygon
                Polygon(sides: sides, scales: values)
                    .fill(Color.sage.opacity(0.25))
                Polygon(sides: sides, scales: values)
                    .stroke(Color.sage, lineWidth: 2)

                // Labels
                ForEach(labelPairs, id: \.0) { pair in
                    let idx = pair.0
                    let text = pair.1
                    let ang = angleFor(index: idx, total: sides)
                    let labelPoint = CGPoint(
                        x: center.x + cos(ang) * radius,
                        y: center.y + sin(ang) * radius
                    )
                    Text(text)
                        .font(Typography.caption)
                        .position(labelPoint)
                }
            }
        }
    }

    private func angleFor(index: Int, total: Int) -> Double {
        (Double(index) / Double(total)) * 2 * Double.pi - Double.pi / 2
    }
}

struct Polygon: Shape {
    let sides: Int
    var scale: Double = 1.0
    var scales: [Double] = []

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2 * 0.8
        var path = Path()
        for i in 0..<sides {
            let valueScale = scales.isEmpty ? scale : scales[i]
            let angle = (Double(i) / Double(sides)) * 2 * Double.pi - Double.pi / 2
            let x = center.x + CGFloat(cos(angle) * r * valueScale)
            let y = center.y + CGFloat(sin(angle) * r * valueScale)
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Guidance Bubble

struct GuidanceBubble: View {
    let text: String

    var body: some View {
        HStack {
            Image(systemName: "lightbulb.circle.fill")
                .foregroundStyle(Color.accent)
            Text(text)
                .font(Typography.bodyMedium)
                .foregroundStyle(Color.accent)
            Spacer()
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, 10)
        .background(Color.surfaceSunken)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.xxxl))
    }
}

// MARK: - Meal Row

struct MealRow: View {
    let meal: MealLog

    var body: some View {
        HStack {
            Image(systemName: meal.icon)
                .font(.system(size: 24))
                .foregroundStyle(Color.textLight)
            VStack(alignment: .leading, spacing: 2) {
                Text(meal.time)
                    .font(Typography.caption)
                    .foregroundStyle(Color.textLight)
                Text(meal.menu)
                    .font(Typography.bodyMedium)
                    .foregroundStyle(Color.textColor)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundStyle(Color.textLight)
        }
        .padding(.vertical, 12)
        .overlay(
            Rectangle()
                .fill(Color.border)
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

// MARK: - Missing Seasoning Note

/// 作れるレシピに添える「○○なし」の一言。足りない調味料が無ければ何も出さない
struct MissingSeasoningNote: View {
    let recipe: DBRecipeSummaryRow

    var body: some View {
        if let note = recipe.missingSeasoningNote {
            Text(note)
                .font(.system(size: 10))
                .foregroundStyle(Color.ochre)
                .lineLimit(1)
        }
    }
}

// MARK: - Recipe Card

struct RecipeCard: View {
    let recipe: DBRecipeSummaryRow
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                // Image section
                ZStack(alignment: .topTrailing) {
                    Group {
                        if let photoUrl = recipe.photo_url, let url = URL(string: photoUrl) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image.resizable().aspectRatio(contentMode: .fill)
                                default:
                                    recipePlaceholder
                                }
                            }
                        } else {
                            recipePlaceholder
                        }
                    }
                    .frame(height: 120)
                    .clipped()

                    // Status badge
                    if recipe.can_cook {
                        Text("○ Ready")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(0.8)
                            .foregroundStyle(Color.sage)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.bg.opacity(0.88))
                            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                            .padding(8)
                    } else {
                        Text("− \(recipe.shortage_items_count) items")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(0.8)
                            .foregroundStyle(Color.ochre)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.bg.opacity(0.88))
                            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
                            .padding(8)
                    }
                }

                // Info section
                VStack(alignment: .leading, spacing: 4) {
                    EyebrowText(text: String.categoryLabel(recipe.category))
                        .padding(.top, 10)

                    Text(recipe.recipe_name)
                        .font(.custom("HiraMinProN-W3", size: 14))
                        .foregroundStyle(Color.ink)
                        .lineSpacing(2)
                        .lineLimit(2)
                        .padding(.top, 2)

                    HStack {
                        Text("\(recipe.cook_time ?? 0) min")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sub)
                        Spacer()
                        Text("\(recipe.servings ?? 0) servings")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sub)
                    }
                    .padding(.top, 6)

                    MissingSeasoningNote(recipe: recipe)
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 12)
            }
            .background(Color.surface)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.v2))
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.v2)
                    .stroke(Color.hairlineStrong, lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }

    private var recipePlaceholder: some View {
        Color.surfaceSunken
            .overlay(
                Image(systemName: "fork.knife")
                    .font(.system(size: 24))
                    .foregroundStyle(Color.muted)
            )
    }
}

// MARK: - Suggestion Card

struct SuggestionCard: View {
    let recipe: DBRecipeSummaryRow
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            RoundedRectangle(cornerRadius: CornerRadius.md)
                .fill(Color.primaryLight)
                .frame(width: 50, height: 50)
                .overlay(
                    Text("🍳")
                        .font(.system(size: 32))
                )

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.recipe_name)
                    .font(Typography.bodySemibold)
                    .foregroundStyle(Color.textColor)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text("\(recipe.cook_time ?? 0)分")
                        .font(Typography.caption)
                        .foregroundStyle(Color.textLight)

                    if recipe.can_cook {
                        Text(recipe.missingSeasoningNote.map { "✓ 作れる（\($0)）" } ?? "✓ 作れる")
                            .lineLimit(1)
                            .font(Typography.caption)
                            .foregroundStyle(Color.success)
                            .fontWeight(.semibold)
                    } else {
                        Text("不足 \(recipe.shortage_items_count)")
                            .font(Typography.caption)
                            .foregroundStyle(Color.warning)
                            .fontWeight(.semibold)
                    }
                }
            }

            Spacer()

            // Add button
            Button(action: onAdd) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.primary)
                    .frame(width: 36, height: 36)
                    .background(Color.primaryLight)
                    .clipShape(Circle())
            }
        }
        .padding(12)
        .background(Color.card)
        .cornerRadius(CornerRadius.lg)
        .shadow(
            color: ShadowStyle.standard.color,
            radius: ShadowStyle.standard.radius,
            x: ShadowStyle.standard.x,
            y: ShadowStyle.standard.y
        )
    }
}

// MARK: - Alert Card

struct AlertCard: View {
    let title: String
    let message: String
    let actionLabel: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text("⚠️")
                .font(.system(size: 24))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typography.smallSemibold)
                    .foregroundStyle(Color.textColor)
                Text(message)
                    .font(Typography.caption)
                    .foregroundStyle(Color.textLight)
            }

            Spacer()

            Button(action: action) {
                Text(actionLabel)
                    .font(Typography.captionSemibold)
                    .foregroundStyle(Color.bg)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.warning)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(14)
        .background(Color.surface)
        .cornerRadius(CornerRadius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.lg)
                .stroke(Color.ochre.opacity(0.45), lineWidth: 1)
        )
    }
}

// MARK: - Freshness Chip

struct FreshnessChipView: View {
    let level: FreshnessLevel

    private var label: String? {
        switch level {
        case .ok:      return "まだ大丈夫"
        case .soon:    return "そろそろ期限"
        case .today:   return "今日使いたい"
        case .check:   return "要確認"
        case .unknown: return nil
        }
    }

    private var chipColor: Color {
        switch level {
        case .ok:      return Color.sub
        case .soon:    return Color.ochre
        case .today:   return Color.primary
        case .check:   return Color.clay
        case .unknown: return .clear
        }
    }

    var body: some View {
        if let label {
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(level == .ok ? Color.sub : Color.bg)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(level == .ok ? Color.clear : chipColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(level == .ok ? Color.sub.opacity(0.4) : Color.clear, lineWidth: 0.5)
                        )
                )
        }
    }
}

// MARK: - Helper

extension Color {
    init(hex: String) {
        var hexFormatted = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if hexFormatted.hasPrefix("#") { hexFormatted.remove(at: hexFormatted.startIndex) }
        var rgbValue: UInt64 = 0
        Scanner(string: hexFormatted).scanHexInt64(&rgbValue)
        let r = Double((rgbValue & 0xFF0000) >> 16) / 255
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255
        let b = Double(rgbValue & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Keyboard Done Button

extension View {
    /// 数字キーボード（decimalPad等、閉じるキーが無いもの）に「完了」ボタンを付ける
    func keyboardDoneButton() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完了") {
                    UIApplication.shared.sendAction(
                        #selector(UIResponder.resignFirstResponder),
                        to: nil, from: nil, for: nil
                    )
                }
            }
        }
    }
}
