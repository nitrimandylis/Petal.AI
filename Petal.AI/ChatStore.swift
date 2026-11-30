import Foundation
import Observation

// Holds the one running conversation and saves it to a JSON file.
@Observable
final class ChatStore {
    var messages: [Message] = []
    var isSending = false

    private let maxSavedMessages = 50
    private let maxContextMessages = 20
    // Pause between words while a reply appears. Haiku sends text in bursts,
    // so without this whole sentences land at once. 30 ms is about 30 words a second.
    private let wordDelay = Duration.milliseconds(30)
    private let fileURL = URL.documentsDirectory.appending(path: "chat.json")

    init() {
        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONDecoder().decode([Message].self, from: data) {
            // An empty reply means the app closed mid-answer; drop it.
            messages = saved.filter { !$0.text.isEmpty }
        }
    }

    func send(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || isSending {
            return
        }

        // Sending something new replaces a failed reply that was never retried.
        removeFailedReply()
        messages.append(Message(text: trimmed, isUser: true))
        Streak.markPracticed()
        await fetchReply()
    }

    // Asks again for the reply that failed.
    func retry() async {
        if isSending {
            return
        }
        removeFailedReply()
        await fetchReply()
    }

    func clear() {
        // Clearing mid-reply would pull the reply bubble out from under the stream.
        if isSending {
            return
        }
        messages.removeAll()
        save()
    }

    private func fetchReply() async {
        isSending = true

        // Only the last few messages go to the model, to keep requests small.
        let history = Array(messages.suffix(maxContextMessages))

        // Empty reply bubble that fills in as the answer streams.
        messages.append(Message(text: "", isUser: false))
        let replyIndex = messages.count - 1

        do {
            try await ClaudeClient.streamReply(history: history) { chunk in
                await reveal(chunk, at: replyIndex)
            }
            if messages[replyIndex].text.isEmpty {
                messages[replyIndex].failed = true
            }
        } catch {
            messages[replyIndex].failed = true
        }

        if messages[replyIndex].failed {
            messages[replyIndex].text = "Couldn't reach Petal. Tap to retry."
        }

        isSending = false
        save()
    }

    // Adds a chunk to the reply one word at a time.
    // The network keeps buffering while this waits, so no text is lost.
    private func reveal(_ chunk: String, at index: Int) async {
        var word = ""
        for character in chunk {
            word.append(character)
            if character == " " || character == "\n" {
                messages[index].text += word
                word = ""
                try? await Task.sleep(for: wordDelay)
            }
        }
        messages[index].text += word
    }

    private func removeFailedReply() {
        if let last = messages.last, last.failed {
            messages.removeLast()
        }
    }

    private func save() {
        if messages.count > maxSavedMessages {
            messages.removeFirst(messages.count - maxSavedMessages)
        }
        // Failed replies stay on screen but never reach the file (or the model).
        let toSave = messages.filter { !$0.failed }
        if let data = try? JSONEncoder().encode(toSave) {
            try? data.write(to: fileURL)
        }
    }
}
