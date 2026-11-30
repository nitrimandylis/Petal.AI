import SwiftUI

// The whole app: one chat, with the streak and settings opening as sheets.
struct ChatView: View {
    @Environment(ChatStore.self) private var chat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(Streak.storageKey) private var practicedDays = ""

    @State private var draft = ""
    @FocusState private var typing: Bool
    @State private var showStreak = false
    @State private var showSettings = false
    @State private var confirmNewChat = false
    @State private var sendCount = 0  // bounces the send arrow once per tap

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(chat.messages) { message in
                            bubble(for: message)
                                .id(message.id)
                                .transition(.asymmetric(
                                    insertion: reduceMotion ? .opacity : .offset(y: 16).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }
                    }
                    .padding()
                    .animation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.4, bounce: 0.25), value: chat.messages.count)
                }
                .defaultScrollAnchor(.bottom)
                .scrollDismissesKeyboard(.interactively)
                // Short chats can't scroll, so a tap on the messages also closes the keyboard.
                .onTapGesture {
                    typing = false
                }
                .overlay {
                    if chat.messages.isEmpty {
                        EmptyChatView()
                    }
                }
                // Keep the newest text in view while a reply streams in.
                .onChange(of: chat.messages.last?.text) {
                    if let last = chat.messages.last {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    composer
                }
            }
            .navigationTitle("Petal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    streakButton
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Settings", systemImage: "gearshape") {
                        showSettings = true
                    }
                    Button("New chat", systemImage: "square.and.pencil") {
                        confirmNewChat = true
                    }
                    .disabled(chat.messages.isEmpty || chat.isSending)
                }
            }
            .confirmationDialog("Start a new chat? This one will be deleted.", isPresented: $confirmNewChat, titleVisibility: .visible) {
                Button("New chat", role: .destructive) {
                    chat.clear()
                }
            }
            .sheet(isPresented: $showStreak) {
                StreakSheet()
                    .presentationDetents([.medium])
                    .presentationBackground(Color(.systemBackground))
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
        // One tap of feedback when Petal finishes replying, a different one if it failed.
        .sensoryFeedback(trigger: chat.isSending) { wasSending, isSending in
            if !wasSending || isSending {
                return nil
            }
            if chat.messages.last?.failed == true {
                return .error
            }
            return .impact(weight: .light)
        }
    }

    // A failed reply becomes a button that asks again.
    @ViewBuilder
    private func bubble(for message: Message) -> some View {
        if message.failed {
            Button {
                Task {
                    await chat.retry()
                }
            } label: {
                MessageBubble(message: message)
            }
            .buttonStyle(PressScaleStyle())
        } else {
            MessageBubble(message: message)
        }
    }

    private var streakButton: some View {
        let count = Streak.count(practiced: Streak.days(from: practicedDays))

        return Button {
            showStreak = true
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .symbolEffect(.bounce, value: count)
                    .symbolEffectsRemoved(reduceMotion)
                Text("\(count)")
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(.snappy, value: count)
            }
            .fontWeight(.semibold)
            .foregroundStyle(count > 0 ? Theme.pink : Color.secondary)
        }
        .accessibilityLabel("Streak: \(count) \(count == 1 ? "day" : "days")")
    }

    private var canSend: Bool {
        !chat.isSending && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField("Message Petal", text: $draft, axis: .vertical)
                .focused($typing)
                .lineLimit(1...5)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.regularMaterial, in: .rect(cornerRadius: 22))

            Button {
                let text = draft
                draft = ""
                sendCount += 1
                Task {
                    await chat.send(text)
                }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(canSend ? Theme.pink : Color.secondary.opacity(0.4))
                    .symbolEffect(.bounce, value: sendCount)
                    .symbolEffectsRemoved(reduceMotion)
            }
            .disabled(!canSend)
            .accessibilityLabel("Send")
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}

// Shown when there are no messages: the flower and one question.
struct EmptyChatView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.macro")
                .font(.system(size: 64))
                .foregroundStyle(Theme.pink)
                .symbolEffect(.pulse.byLayer)
                .symbolEffectsRemoved(reduceMotion)
                .scaleEffect(appeared || reduceMotion ? 1 : 0.6)

            Text("What do you want to get better at?")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .opacity(appeared ? 1 : 0)
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.6, bounce: 0.4)) {
                appeared = true
            }
        }
    }
}

#Preview {
    ChatView()
        .environment(ChatStore())
}
