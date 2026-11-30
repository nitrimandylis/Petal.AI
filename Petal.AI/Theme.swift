import SwiftUI

// Pink is the only accent. Everything else uses system colours, so dark mode comes for free.
enum Theme {
    static let pink = Color(red: 0.80, green: 0.25, blue: 0.47)  // #CC4078, passes 4.5:1 with white text
    static let replyBubble = Color(.secondarySystemBackground)
    static let failedBubble = Color.red.opacity(0.15)
}

// Shrinks a button slightly while pressed, so the tap feels heard.
struct PressScaleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
