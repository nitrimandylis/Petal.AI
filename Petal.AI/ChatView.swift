import SwiftUI

struct ChatView: View {
    @Environment(ChatStore.self) private var chat
    @State private var draft = ""

    var body: some View {
        ZStack {
            Theme.primaryPink.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(chat.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding()
                    }
                    // Keep the newest text in view while a reply streams in.
                    .onChange(of: chat.messages.last?.text) {
                        if let last = chat.messages.last {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }

                HStack(spacing: 12) {
                    TextField("Type a message...", text: $draft, axis: .vertical)
                        .lineLimit(1...5)
                        .padding(12)
                        .background(Theme.fieldBackground)
                        .cornerRadius(20)
                        .foregroundStyle(.white)

                    Button {
                        let text = draft
                        draft = ""
                        Task {
                            await chat.send(text)
                        }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(.white)
                    }
                    .disabled(chat.isSending || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .sensoryFeedback(.impact, trigger: chat.messages.count)
                }
                .padding()
                .background(Theme.cardBackground)
            }
        }
    }
}
