import SwiftUI

// Solid colours so white text stays readable (both pass 4.5:1 contrast with white).
enum Theme {
    static let primaryPink = Color(red: 0.80, green: 0.25, blue: 0.47)  // #CC4078
    static let accentColor = Color(red: 0.00, green: 0.45, blue: 0.55)  // #00738C
    static let cardBackground = Color.black.opacity(0.12)
    static let bubbleBackground = Color.black.opacity(0.15)
    static let fieldBackground = Color.white.opacity(0.2)

    static let cornerRadius: CGFloat = 25
    static let cardSpacing: CGFloat = 12
}

// The rounded card look used on Home and Settings.
struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.cardBackground)
            .cornerRadius(Theme.cornerRadius)
            .padding(.horizontal)
    }
}

// The filled button look used for the main actions.
struct PillButtonStyle: ButtonStyle {
    var color = Theme.accentColor

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(color)
            .cornerRadius(Theme.cornerRadius)
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension View {
    func card() -> some View {
        modifier(CardStyle())
    }
}
