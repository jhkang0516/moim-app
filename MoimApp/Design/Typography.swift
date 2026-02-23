import SwiftUI

extension Font {
    static let moimLargeTitle = Font.system(size: 32, weight: .bold, design: .rounded)
    static let moimTitle = Font.system(size: 24, weight: .bold, design: .rounded)
    static let moimTitle2 = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let moimHeadline = Font.system(size: 17, weight: .semibold)
    static let moimBody = Font.system(size: 15, weight: .regular)
    static let moimCallout = Font.system(size: 14, weight: .medium)
    static let moimCaption = Font.system(size: 12, weight: .regular)
    static let moimCaption2 = Font.system(size: 11, weight: .medium)
}

// MARK: - View Modifiers
struct MoimTitleStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.moimTitle)
            .foregroundColor(.moimText)
    }
}

struct MoimBodyStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.moimBody)
            .foregroundColor(.moimTextSecondary)
    }
}

extension View {
    func moimTitleStyle() -> some View { modifier(MoimTitleStyle()) }
    func moimBodyStyle() -> some View { modifier(MoimBodyStyle()) }
}
