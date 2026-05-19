import SwiftUI

// MARK: - App-wide Theme

struct AppTheme {
    static let background    = Color(hex: "#1A0A2E")
    static let backgroundAlt = Color(hex: "#2D1B4E")
    static let accent        = Color(hex: "#7B2D8B")
    static let accentBright  = Color(hex: "#9B3DAB")
    static let gold          = Color(hex: "#FFD700")
    static let goldSoft      = Color(hex: "#F0C040")
    static let cardBG        = Color(hex: "#2A1040")
    static let cardStroke    = Color(hex: "#4A2060")
    static let textPrimary   = Color.white
    static let textSecondary = Color(hex: "#B8A0D0")
    static let textMuted     = Color(hex: "#7060A0")

    static let elementColors: [String: Color] = [
        "火": Color(hex: "#FF6B4A"),
        "土": Color(hex: "#C8A96A"),
        "风": Color(hex: "#7EC8E3"),
        "水": Color(hex: "#5B8DD9")
    ]

    static func elementColor(_ element: String) -> Color {
        elementColors[element] ?? accent
    }
}

// MARK: - Color Hex Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255,
                            (int >> 8) * 17,
                            (int >> 4 & 0xF) * 17,
                            (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255,
                            int >> 16,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24,
                            int >> 16 & 0xFF,
                            int >> 8  & 0xFF,
                            int       & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red:   Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Gradient Helpers

extension LinearGradient {
    static let purpleNight = LinearGradient(
        colors: [AppTheme.background, AppTheme.backgroundAlt],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let goldAccent = LinearGradient(
        colors: [AppTheme.gold, AppTheme.goldSoft],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentPurple = LinearGradient(
        colors: [AppTheme.accent, AppTheme.accentBright],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - View Modifiers

struct CardModifier: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(AppTheme.cardBG)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppTheme.cardStroke, lineWidth: 1)
            )
    }
}

extension View {
    func cardStyle(padding: CGFloat = 16) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

// MARK: - ContentView (Entry for Previews)

struct ContentView: View {
    var body: some View {
        HomeView()
            .environmentObject(APIService())
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
