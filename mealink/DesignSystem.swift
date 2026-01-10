//
//  DesignSystem.swift
//  mealink
//
//  Design system with centralized colors, typography, spacing, and styles
//

import SwiftUI

// MARK: - Color Palette
extension Color {
    // Primary Colors
    static let primary = Color(hex: "#FF6B35")
    static let primaryLight = Color(hex: "#FFE8DE")
    static let primaryDark = Color(hex: "#E55A2B")

    // Secondary Colors
    static let secondary = Color(hex: "#2D3A3A")

    // Accent Colors
    static let accent = Color(hex: "#4ECDC4")

    // Status Colors
    static let success = Color(hex: "#7CB342")
    static let warning = Color(hex: "#FFB300")
    static let danger = Color(hex: "#EF5350")

    // Neutral Colors
    static let bg = Color(hex: "#FAFAF8")
    static let card = Color(hex: "#FFFFFF")
    static let textColor = Color(hex: "#2D3A3A")
    static let textLight = Color(hex: "#6B7280")
    static let border = Color(hex: "#E8E8E8")
}

// MARK: - Typography
struct Typography {
    // Page Titles
    static let pageTitle = Font.system(size: 24, weight: .bold)

    // Section Titles
    static let sectionTitle = Font.system(size: 16, weight: .bold)

    // Headings
    static let heading = Font.system(size: 20, weight: .bold)
    static let subheading = Font.system(size: 18, weight: .bold)

    // Body Text
    static let body = Font.system(size: 15, weight: .regular)
    static let bodyMedium = Font.system(size: 14, weight: .medium)
    static let bodySemibold = Font.system(size: 14, weight: .semibold)

    // Small Text
    static let small = Font.system(size: 13, weight: .regular)
    static let smallMedium = Font.system(size: 13, weight: .medium)
    static let smallSemibold = Font.system(size: 13, weight: .semibold)

    // Captions
    static let caption = Font.system(size: 12, weight: .regular)
    static let captionMedium = Font.system(size: 12, weight: .medium)
    static let captionSemibold = Font.system(size: 12, weight: .semibold)

    // Tiny
    static let tiny = Font.system(size: 11, weight: .medium)
    static let tinyRegular = Font.system(size: 11, weight: .regular)

    // Large Numbers
    static let scoreNumber = Font.system(size: 42, weight: .bold)
    static let summaryNumber = Font.system(size: 28, weight: .bold)

    // Greeting
    static let greeting = Font.system(size: 14, weight: .regular)
}

// MARK: - Spacing
struct Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 28
}

// MARK: - Border Radius
struct CornerRadius {
    static let xs: CGFloat = 8
    static let sm: CGFloat = 10
    static let md: CGFloat = 12
    static let lg: CGFloat = 14
    static let xl: CGFloat = 16
    static let xxl: CGFloat = 18
    static let xxxl: CGFloat = 20
    static let card: CGFloat = 24
}

// MARK: - Shadow Styles
struct ShadowStyle {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat

    static let standard = ShadowStyle(
        color: .black.opacity(0.06),
        radius: 4,
        x: 0,
        y: 2
    )

    static let elevated = ShadowStyle(
        color: .black.opacity(0.06),
        radius: 8,
        x: 0,
        y: 4
    )

    static let fab = ShadowStyle(
        color: Color.primary.opacity(0.4),
        radius: 12,
        x: 0,
        y: 4
    )
}

// MARK: - View Modifiers

// Card Style
struct CardStyle: ViewModifier {
    var cornerRadius: CGFloat = CornerRadius.xl
    var padding: CGFloat = Spacing.lg
    var shadow: ShadowStyle = .elevated

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.card)
            .cornerRadius(cornerRadius)
            .shadow(
                color: shadow.color,
                radius: shadow.radius,
                x: shadow.x,
                y: shadow.y
            )
    }
}

extension View {
    func cardStyle(
        cornerRadius: CGFloat = CornerRadius.xl,
        padding: CGFloat = Spacing.lg,
        shadow: ShadowStyle = .elevated
    ) -> some View {
        modifier(CardStyle(cornerRadius: cornerRadius, padding: padding, shadow: shadow))
    }
}

// Primary Button Style
struct PrimaryButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = CornerRadius.lg

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typography.bodySemibold)
            .foregroundColor(.white)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(Color.primary)
            .cornerRadius(cornerRadius)
            .shadow(
                color: Color.primary.opacity(0.3),
                radius: 8,
                x: 0,
                y: 4
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// Secondary Button Style
struct SecondaryButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = CornerRadius.md

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typography.bodySemibold)
            .foregroundColor(.textColor)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.border, lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// Danger Button Style
struct DangerButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = CornerRadius.md

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typography.bodySemibold)
            .foregroundColor(.danger)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.danger, lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// Link Button Style
struct LinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typography.smallSemibold)
            .foregroundColor(.primary)
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Button Style Extensions
extension View {
    func primaryButtonStyle(cornerRadius: CGFloat = CornerRadius.lg) -> some View {
        buttonStyle(PrimaryButtonStyle(cornerRadius: cornerRadius))
    }

    func secondaryButtonStyle(cornerRadius: CGFloat = CornerRadius.md) -> some View {
        buttonStyle(SecondaryButtonStyle(cornerRadius: cornerRadius))
    }

    func dangerButtonStyle(cornerRadius: CGFloat = CornerRadius.md) -> some View {
        buttonStyle(DangerButtonStyle(cornerRadius: cornerRadius))
    }

    func linkButtonStyle() -> some View {
        buttonStyle(LinkButtonStyle())
    }
}
