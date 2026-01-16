//
//  CalendarDayCell.swift
//  mealink
//
//  Individual day cell for calendar grid
//

import SwiftUI

struct CalendarDayCell: View {
    let day: CalendarDay
    let mealItem: CalendarMealItem?

    var body: some View {
        VStack(spacing: 4) {
            // Day number
            Text("\(day.dayNumber)")
                .font(Typography.caption)
                .foregroundStyle(textColor)
                .fontWeight(day.isToday ? .bold : .regular)

            // Meal indicator
            if let meal = mealItem, let photoUrl = meal.firstRecipePhotoUrl, let url = URL(string: photoUrl) {
                // Show thumbnail
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .empty, .failure:
                        placeholderIcon
                    @unknown default:
                        placeholderIcon
                    }
                }
                .frame(width: 32, height: 32)
                .clipShape(Circle())
            } else if mealItem != nil {
                // Show icon if no photo
                placeholderIcon
            } else {
                // Empty day
                Color.clear
                    .frame(width: 32, height: 32)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(backgroundColor)
        .cornerRadius(CornerRadius.sm)
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.sm)
                .stroke(day.isToday ? Color.primary : Color.clear, lineWidth: 2)
        )
    }

    private var placeholderIcon: some View {
        Circle()
            .fill(Color.accent.opacity(0.2))
            .frame(width: 32, height: 32)
            .overlay(
                Image(systemName: "fork.knife")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.accent)
            )
    }

    private var textColor: Color {
        if !day.isCurrentMonth {
            return Color.textLight.opacity(0.4)
        }
        return day.isToday ? Color.primary : Color.textColor
    }

    private var backgroundColor: Color {
        if mealItem != nil {
            return Color.primaryLight.opacity(0.3)
        }
        return day.isToday ? Color.primaryLight.opacity(0.5) : Color.card
    }
}
