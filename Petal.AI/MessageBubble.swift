import SwiftUI

struct MessageBubble: View {
    let message: Message

    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
            }

            if message.text.isEmpty {
                // The reply has not started streaming yet.
                ProgressView()
                    .tint(.white)
                    .padding(12)
                    .background(Theme.bubbleBackground)
                    .cornerRadius(20)
            } else {
                Text(formatted)
                    .padding(12)
                    .background(message.isUser ? Theme.accentColor : Theme.bubbleBackground)
                    .foregroundStyle(.white)
                    .cornerRadius(20)
                    .textSelection(.enabled)
            }

            if !message.isUser {
                Spacer()
            }
        }
    }

    // Renders **bold** and *italic* from the model; falls back to plain text.
    private var formatted: AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: message.text, options: options)) ?? AttributedString(message.text)
    }
}

#Preview {
    VStack {
        MessageBubble(message: Message(text: "How do I stop rambling in meetings?", isUser: true))
        MessageBubble(message: Message(text: "Try the **one-breath rule**: say your point in one breath, then stop.", isUser: false))
        MessageBubble(message: Message(text: "", isUser: false))
    }
    .padding()
    .background(Theme.primaryPink)
}
