//
//  HealthLogView.swift
//  mealink
//
//  Health score and meal log screen
//

import SwiftUI

struct HealthLogView: View {
    let healthScore: Int = 78
    let nutritionData: [(String, Double)] = [
        ("タンパク質", 0.75),
        ("脂質", 0.60),
        ("炭水化物", 0.85),
        ("食物繊維", 0.45),
        ("ビタミン", 0.70),
    ]
    let meals: [MealLog] = [
        .init(time: "朝", menu: "トースト・目玉焼き", icon: "sun.max.fill"),
        .init(time: "昼", menu: "コンビニ弁当", icon: "cup.and.saucer.fill"),
        .init(time: "夜", menu: "未入力", icon: "moon.stars.fill"),
    ]

    @State private var showCalendar = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // Score card
                VStack(spacing: Spacing.lg) {
                    ScoreRing(score: healthScore)

                    Text("今日の健康スコア")
                        .font(Typography.body)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.textLight)

                    GuidanceBubble(text: "💡 あと野菜を一品食べましょう！")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.xxxl)
                .padding(.horizontal, Spacing.xl)
                .background(Color.card)
                .cornerRadius(CornerRadius.card)
                .shadow(
                    color: ShadowStyle.elevated.color,
                    radius: ShadowStyle.elevated.radius,
                    x: ShadowStyle.elevated.x,
                    y: ShadowStyle.elevated.y
                )

                // Nutrition card
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("栄養バランス")
                        .font(Typography.sectionTitle)
                        .foregroundStyle(Color.textColor)

                    VStack(spacing: Spacing.md) {
                        ForEach(Array(nutritionData.enumerated()), id: \.offset) { index, item in
                            NutritionBar(label: item.0, value: item.1)
                        }
                    }
                }
                .padding(Spacing.xl)
                .background(Color.card)
                .cornerRadius(CornerRadius.xxxl)
                .shadow(
                    color: ShadowStyle.elevated.color,
                    radius: ShadowStyle.elevated.radius,
                    x: ShadowStyle.elevated.x,
                    y: ShadowStyle.elevated.y
                )

                // Meals card
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("今日の食事")
                        .font(Typography.sectionTitle)
                        .foregroundStyle(Color.textColor)

                    VStack(spacing: 0) {
                        ForEach(meals) { meal in
                            MealRow(meal: meal)
                        }
                    }
                }
                .padding(Spacing.xl)
                .background(Color.card)
                .cornerRadius(CornerRadius.xxxl)
                .shadow(
                    color: ShadowStyle.elevated.color,
                    radius: ShadowStyle.elevated.radius,
                    x: ShadowStyle.elevated.x,
                    y: ShadowStyle.elevated.y
                )

                // Calendar card
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    HStack {
                        Text("食事カレンダー")
                            .font(Typography.sectionTitle)
                            .foregroundStyle(Color.textColor)

                        Spacer()

                        Button {
                            showCalendar = true
                        } label: {
                            HStack(spacing: 2) {
                                Text("開く")
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12))
                            }
                            .font(Typography.small)
                            .foregroundStyle(Color.primary)
                        }
                    }

                    HStack(spacing: Spacing.md) {
                        Image(systemName: "calendar")
                            .font(.system(size: 32))
                            .foregroundStyle(Color.accent)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("記録した食事を確認")
                                .font(Typography.bodyMedium)
                                .foregroundStyle(Color.textColor)
                            Text("月別のカレンダーで表示")
                                .font(Typography.small)
                                .foregroundStyle(Color.textLight)
                        }

                        Spacer()
                    }
                }
                .padding(Spacing.xl)
                .background(Color.card)
                .cornerRadius(CornerRadius.xxxl)
                .shadow(
                    color: ShadowStyle.elevated.color,
                    radius: ShadowStyle.elevated.radius,
                    x: ShadowStyle.elevated.x,
                    y: ShadowStyle.elevated.y
                )
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.top, Spacing.xl)
            .padding(.bottom, 100) // Space for tab bar
        }
        .background(Color(hex: "#F0F7F7"))
        .navigationDestination(isPresented: $showCalendar) {
            CalendarView()
        }
    }
}

// MARK: - Nutrition Bar

struct NutritionBar: View {
    let label: String
    let value: Double

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(label)
                    .font(Typography.small)
                    .foregroundStyle(Color.textColor)
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(Typography.small)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.textColor)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.border)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(barColor(for: value))
                        .frame(width: geo.size.width * CGFloat(value), height: 8)
                }
            }
            .frame(height: 8)
        }
    }

    private func barColor(for value: Double) -> Color {
        if value >= 0.7 { return Color.success }
        if value >= 0.5 { return Color.warning }
        return Color.danger
    }
}
