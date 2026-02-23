import SwiftUI

extension Color {
    // MARK: - Primary Palette
    static let moimPrimary = Color(red: 1.0, green: 0.42, blue: 0.42)       // #FF6B6B Coral
    static let moimSecondary = Color(red: 0.36, green: 0.42, blue: 0.75)    // #5C6BC0 Indigo
    static let moimAccent = Color(red: 1.0, green: 0.72, blue: 0.30)        // #FFB74D Amber

    // MARK: - Backgrounds
    static let moimDarkBg = Color(red: 0.10, green: 0.10, blue: 0.18)       // #1A1A2E
    static let moimDarkBg2 = Color(red: 0.16, green: 0.14, blue: 0.30)      // #29234D
    static let moimCardBg = Color(red: 0.98, green: 0.98, blue: 0.99)       // #FAFAFE
    static let moimLightBg = Color(red: 0.96, green: 0.96, blue: 0.98)      // #F5F5FA

    // MARK: - Text
    static let moimText = Color(red: 0.13, green: 0.13, blue: 0.17)         // #212128
    static let moimTextSecondary = Color(red: 0.55, green: 0.55, blue: 0.62) // #8C8C9E
    static let moimTextOnDark = Color.white

    // MARK: - Status
    static let moimOpen = Color(red: 0.30, green: 0.85, blue: 0.56)         // #4DD990
    static let moimFull = Color(red: 1.0, green: 0.42, blue: 0.42)          // #FF6B6B
    static let moimClosed = Color(red: 0.60, green: 0.60, blue: 0.65)       // #9999A6

    // MARK: - Kakao
    static let kakaoYellow = Color(red: 0.996, green: 0.898, blue: 0.0)     // #FEE500

    // MARK: - Category Colors
    static func categoryColor(_ category: ActivityCategory) -> Color {
        switch category {
        case .FOOD_CAFE:    return Color(red: 1.0, green: 0.60, blue: 0.40)
        case .WALKING:      return Color(red: 0.40, green: 0.80, blue: 0.67)
        case .EXERCISE:     return Color(red: 0.35, green: 0.55, blue: 0.95)
        case .BOARD_GAMES:  return Color(red: 0.75, green: 0.45, blue: 0.95)
        case .RANDOM_PLAY:  return Color(red: 1.0, green: 0.50, blue: 0.70)
        case .STUDYING:     return Color(red: 0.40, green: 0.73, blue: 0.95)
        case .OTHER:        return Color(red: 0.60, green: 0.60, blue: 0.70)
        }
    }
}

// MARK: - Gradients
extension LinearGradient {
    static let moimLoginBg = LinearGradient(
        colors: [Color.moimDarkBg2, Color.moimDarkBg],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let moimPrimaryGradient = LinearGradient(
        colors: [Color.moimPrimary, Color.moimPrimary.opacity(0.8)],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let moimAccentGradient = LinearGradient(
        colors: [Color.moimAccent, Color(red: 1.0, green: 0.60, blue: 0.20)],
        startPoint: .leading,
        endPoint: .trailing
    )
}
