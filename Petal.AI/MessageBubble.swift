import SwiftUI

struct MessageBubble: View {
    let message: Message

    var body: some View {
        HStack {
            if message.isUser {
                Spacer(minLength: 48)
            }

            if message.text.isEmpty {
                // The reply has not started streaming yet.
                Image(systemName: "ellipsis")
                    .font(.title2)
                    .symbolEffect(.variableColor.iterative)
                    .foregroundStyle(.secondary)
                    .frame(height: 22)
                    .padding(12)
                    .background(Theme.replyBubble, in: .rect(cornerRadius: 20))
            } else if message.failed {
                Label(message.text, systemImage: "exclamationmark.arrow.circlepath")
                    .font(.subheadline)
                    .foregroundStyle(.red)
                    .padding(12)
                    .background(Theme.failedBubble, in: .rect(cornerRadius: 20))
            } else {
                Text(formatted)
                    .padding(12)
                    .foregroundStyle(message.isUser ? Color.white : Color.primary)
                    .background(message.isUser ? Theme.pink : Theme.replyBubble, in: .rect(cornerRadius: 20))
                    .contextMenu {
                        Button("Copy", systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = message.text
                        }
                    }
            }

            if !message.isUser {
                Spacer(minLength: 48)
            }
        }
    }

    // Renders **bold** and *italic* from the model; falls back to plain text.
    // Text can't draw markdown lists, so "- item" lines become "• item" first.
    private var formatted: AttributedString {
        var lines: [String] = []
        for line in message.text.components(separatedBy: "\n") {
            if line.hasPrefix("- ") || line.hasPrefix("* ") {
                lines.append("• " + line.dropFirst(2))
            } else {
                lines.append(line)
            }
        }
        let text = lines.joined(separator: "\n")

        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
    }
}

#Preview {
    VStack {
        MessageBubble(message: Message(text: "How do I stop rambling in meetings?", isUser: true))
        MessageBubble(message: Message(text: "Try the **one-breath rule**:\n- say your point in one breath\n- then stop.", isUser: false))
        MessageBubble(message: Message(text: "", isUser: false))
        MessageBubble(message: Message(text: "Couldn't reach Petal. Tap to retry.", isUser: false, failed: true))
    }
    .padding()
}
