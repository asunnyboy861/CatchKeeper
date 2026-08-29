import SwiftUI

enum Theme {
    static let background = Color(red: 0.04, green: 0.09, blue: 0.16)
    static let surface = Color(red: 0.08, green: 0.14, blue: 0.22)
    static let card = Color(red: 0.12, green: 0.20, blue: 0.35)
    static let gold = Color(red: 1.0, green: 0.84, blue: 0.0)
    static let ocean = Color(red: 0.29, green: 0.56, blue: 0.89)
    static let success = Color(red: 0.20, green: 0.78, blue: 0.35)
    static let textSecondary = Color(red: 0.69, green: 0.75, blue: 0.77)
    static let textTertiary = Color(red: 0.47, green: 0.56, blue: 0.61)

    static let cardShape = RoundedRectangle(cornerRadius: 16, style: .continuous)
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Theme.card, in: Theme.cardShape)
    }
}

extension View {
    func catchCard() -> some View {
        modifier(CardBackground())
    }
}
