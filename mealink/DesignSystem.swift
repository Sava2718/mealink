import SwiftUI

// MARK: - Color Palette (v2 Editorial Calm)
extension Color {

    // v2 tokens
    static let ink           = Color(hex: "#1F1A15")
    static let inkSoft       = Color(hex: "#3D352C")
    static let sub           = Color(hex: "#7A6E60")
    static let muted         = Color(hex: "#A39685")
    static let surface       = Color(hex: "#FBF8F2")
    static let surfaceSunken = Color(hex: "#EFEAE0")
    static let hairline      = Color(red: 31/255, green: 26/255, blue: 21/255, opacity: 0.10)
    static let hairlineStrong = Color(red: 31/255, green: 26/255, blue: 21/255, opacity: 0.18)
    static let accentSoft    = Color(hex: "#E8D3C5")
    static let sage          = Color(hex: "#6F8159")
    static let ochre         = Color(hex: "#B8861F")
    static let clay          = Color(hex: "#A0413A")

    // Backward-compatible tokens (mapped to v2 values)
    static let bg            = Color(hex: "#F5F1EA")
    static let primary       = Color(hex: "#B85433")
    static let primaryLight  = Color(hex: "#E8D3C5")
    static let primaryDark   = Color(hex: "#8F3D22")
    static let secondary     = Color(hex: "#1F1A15")
    static let accent        = Color(hex: "#B85433")
    static let success       = Color(hex: "#6F8159")
    static let warning       = Color(hex: "#B8861F")
    static let danger        = Color(hex: "#A0413A")
    static let card          = Color(hex: "#FBF8F2")
    static let textColor     = Color(hex: "#1F1A15")
    static let textLight     = Color(hex: "#7A6E60")
    static let border        = Color(red: 31/255, green: 26/255, blue: 21/255, opacity: 0.10)
}

// MARK: - Typography (v2)
struct Typography {
    // Serif — Japanese display / headings
    static let displayLarge  = Font.custom("HiraMinProN-W6", size: 34)
    static let displayMedium = Font.custom("HiraMinProN-W6", size: 28)
    static let displaySmall  = Font.custom("HiraMinProN-W6", size: 22)
    static let heading       = Font.custom("HiraMinProN-W6", size: 18)
    static let bodySerif     = Font.custom("HiraMinProN-W3", size: 15)
    static let bodySerifSm   = Font.custom("HiraMinProN-W3", size: 14)
    static let dateHuge      = Font.custom("HiraMinProN-W6", size: 32)
    static let numberLarge   = Font.custom("HiraMinProN-W6", size: 32)
    static let numberHuge    = Font.custom("HiraMinProN-W6", size: 96)

    // Sans — UI labels, body, captions
    static let eyebrow       = Font.system(size: 10, weight: .semibold)
    static let body          = Font.system(size: 14, weight: .regular)
    static let bodyMedium    = Font.system(size: 14, weight: .medium)
    static let bodySemibold  = Font.system(size: 14, weight: .semibold)
    static let small         = Font.system(size: 12, weight: .regular)
    static let smallMedium   = Font.system(size: 12, weight: .medium)
    static let smallSemibold = Font.system(size: 12, weight: .semibold)
    static let caption       = Font.system(size: 11, weight: .regular)
    static let captionMedium = Font.system(size: 11, weight: .medium)
    static let captionSemibold = Font.system(size: 11, weight: .semibold)
    static let tiny          = Font.system(size: 10, weight: .medium)
    static let tinyRegular   = Font.system(size: 10, weight: .regular)

    // Deprecated aliases (kept for backward compat)
    static let pageTitle     = Font.custom("HiraMinProN-W6", size: 24)
    static let sectionTitle  = Font.system(size: 16, weight: .bold)
    static let subheading    = Font.custom("HiraMinProN-W6", size: 18)
    static let scoreNumber   = Font.custom("HiraMinProN-W6", size: 42)
    static let summaryNumber = Font.custom("HiraMinProN-W6", size: 28)
    static let greeting      = Font.system(size: 14, weight: .regular)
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
    static let sect: CGFloat = 36
}

// MARK: - Corner Radius
struct CornerRadius {
    static let v2: CGFloat  = 4    // v2 base radius
    static let sheet: CGFloat = 8  // sheet top corners only
    // Backward-compatible (kept so existing views compile)
    static let xs: CGFloat  = 4
    static let sm: CGFloat  = 6
    static let md: CGFloat  = 8
    static let lg: CGFloat  = 10
    static let xl: CGFloat  = 12
    static let xxl: CGFloat = 14
    static let xxxl: CGFloat = 16
    static let card: CGFloat = 4
}

// MARK: - Shadow (v2 = none; kept as stubs)
struct ShadowStyle {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat

    static let standard = ShadowStyle(color: .clear, radius: 0, x: 0, y: 0)
    static let elevated = ShadowStyle(color: .clear, radius: 0, x: 0, y: 0)
    static let fab      = ShadowStyle(color: .clear, radius: 0, x: 0, y: 0)
}

// MARK: - Hairline View
struct HairlineView: View {
    var strong: Bool = false
    var body: some View {
        Rectangle()
            .fill(strong ? Color.hairlineStrong : Color.hairline)
            .frame(height: 0.5)
    }
}

// MARK: - Eyebrow Text
struct EyebrowText: View {
    let text: String
    var color: Color = .sub

    var body: some View {
        Text(text.uppercased())
            .font(Typography.eyebrow)
            .tracking(1.6)
            .foregroundStyle(color)
    }
}

// MARK: - V2 Primary Button Style
struct PrimaryButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = CornerRadius.v2

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .tracking(0.8)
            .textCase(.uppercase)
            .foregroundColor(Color.bg)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.ink)
            .cornerRadius(cornerRadius)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Ghost Button Style
struct GhostButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = CornerRadius.v2

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .tracking(0.8)
            .textCase(.uppercase)
            .foregroundColor(Color.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.ink, lineWidth: 0.5)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Secondary / Danger (backward compat stubs)
struct SecondaryButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = CornerRadius.v2
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .tracking(0.8)
            .foregroundColor(Color.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.ink, lineWidth: 0.5)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct DangerButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = CornerRadius.v2
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .tracking(0.8)
            .foregroundColor(Color.clay)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.clay, lineWidth: 0.5)
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct LinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typography.smallSemibold)
            .foregroundColor(Color.sub)
            .opacity(configuration.isPressed ? 0.6 : 1.0)
    }
}

// MARK: - Card Style (v2: no shadow, hairline border)
struct CardStyle: ViewModifier {
    var cornerRadius: CGFloat = CornerRadius.v2
    var padding: CGFloat = Spacing.lg
    var shadow: ShadowStyle = .elevated

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.surface)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.hairline, lineWidth: 0.5)
            )
    }
}

// MARK: - Extensions
extension View {
    func cardStyle(
        cornerRadius: CGFloat = CornerRadius.v2,
        padding: CGFloat = Spacing.lg,
        shadow: ShadowStyle = .elevated
    ) -> some View {
        modifier(CardStyle(cornerRadius: cornerRadius, padding: padding, shadow: shadow))
    }

    func primaryButtonStyle(cornerRadius: CGFloat = CornerRadius.v2) -> some View {
        buttonStyle(PrimaryButtonStyle(cornerRadius: cornerRadius))
    }

    func ghostButtonStyle(cornerRadius: CGFloat = CornerRadius.v2) -> some View {
        buttonStyle(GhostButtonStyle(cornerRadius: cornerRadius))
    }

    func secondaryButtonStyle(cornerRadius: CGFloat = CornerRadius.v2) -> some View {
        buttonStyle(SecondaryButtonStyle(cornerRadius: cornerRadius))
    }

    func dangerButtonStyle(cornerRadius: CGFloat = CornerRadius.v2) -> some View {
        buttonStyle(DangerButtonStyle(cornerRadius: cornerRadius))
    }

    func linkButtonStyle() -> some View {
        buttonStyle(LinkButtonStyle())
    }
}
