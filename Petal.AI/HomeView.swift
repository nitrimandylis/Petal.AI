import SwiftUI

struct HomeView: View {
    @Environment(ChatStore.self) private var chat
    @Binding var selectedTab: String

    var body: some View {
        ZStack {
            Theme.primaryPink.ignoresSafeArea()

            VStack(spacing: Theme.cardSpacing) {
                StreakCardView()
                    .card()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Recent Chat")
                        .font(.headline)

                    if chat.messages.isEmpty {
                        Text("Start a conversation in the Chat tab!")
                            .font(.subheadline)
                    } else {
                        ScrollView {
                            VStack(spacing: 8) {
                                ForEach(chat.messages.suffix(3)) { message in
                                    MessageBubble(message: message)
                                }
                            }
                        }
                        .frame(height: 120)
                    }

                    Button("Continue Chat") {
                        selectedTab = "Chat"
                    }
                    .buttonStyle(PillButtonStyle())

                    Button("New Chat") {
                        chat.clear()
                        selectedTab = "Chat"
                    }
                    .buttonStyle(PillButtonStyle(color: Theme.fieldBackground))
                    .disabled(chat.isSending)
                }
                .card()

                Spacer()
            }
            .padding(.top)
            .foregroundStyle(.white)
        }
    }
}
