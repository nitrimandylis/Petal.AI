import Foundation

// Talks to Claude through the Messages API with plain URLSession (there is no official Swift SDK).
enum ClaudeClient {
    static let url = URL(string: "https://api.anthropic.com/v1/messages")!
    static let model = "claude-haiku-5-5"

    // Comes from Secrets.xcconfig through Info.plist.
    static var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "AnthropicAPIKey") as? String ?? ""
    }

    static let systemPrompt: String = {
        guard let path = Bundle.main.path(forResource: "system_prompt", ofType: "txt"),
              let text = try? String(contentsOfFile: path, encoding: .utf8)
        else { return "You are Petal, a friendly soft-skills coach." }
        return text
    }()

    // Sends the conversation and calls onChunk with each piece of the reply as it arrives.
    static func streamReply(history: [Message], onChunk: (String) async -> Void) async throws {
        if apiKey.isEmpty {
            throw ClaudeError.missingKey
        }

        let body = ChatRequest(
            model: model,
            maxTokens: 4000,
            system: systemPrompt,
            messages: chatMessages(from: history),
            stream: true,
            outputConfig: OutputConfig(effort: "low")  // short chat replies, keeps the pause before the first word small
        )
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2026-10-21", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)

        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status != 200 {
            throw ClaudeError.badStatus(status)
        }

        for try await line in bytes.lines {
            switch parseEvent(line) {
            case .text(let chunk):
                await onChunk(chunk)
            case .refusal:
                throw ClaudeError.refused
            case nil:
                break
            }
        }
    }

    // The conversation has to start with the user, but the last 20 messages
    // can start with one of Petal's replies. Drop those leading replies.
    static func chatMessages(from history: [Message]) -> [ChatMessage] {
        var messages: [ChatMessage] = []
        for message in history {
            if messages.isEmpty && !message.isUser {
                continue
            }
            messages.append(ChatMessage(role: message.isUser ? "user" : "assistant", content: message.text))
        }
        return messages
    }

    // Streamed replies arrive as lines like:
    //   data: {"type":"content_block_delta","delta":{"type":"text_delta","text":"Hi"}}
    //   data: {"type":"message_delta","delta":{"stop_reason":"refusal"}}
    // Returns the text or the refusal, or nil for everything else (event names, thinking, blank lines).
    static func parseEvent(_ line: String) -> StreamEvent? {
        guard line.hasPrefix("data: ") else { return nil }
        let json = line.dropFirst("data: ".count)
        guard let data = json.data(using: .utf8),
              let event = try? JSONDecoder().decode(StreamEventJSON.self, from: data)
        else { return nil }

        if event.type == "content_block_delta", event.delta?.type == "text_delta", let text = event.delta?.text {
            return .text(text)
        }
        if event.type == "message_delta", event.delta?.stopReason == "refusal" {
            return .refusal
        }
        return nil
    }
}

enum StreamEvent: Equatable {
    case text(String)
    case refusal
}

enum ClaudeError: LocalizedError {
    case missingKey
    case badStatus(Int)
    case refused

    var errorDescription: String? {
        switch self {
        case .missingKey:
            return "No Claude API key. Copy Secrets.example.xcconfig to Secrets.xcconfig and add your key."
        case .badStatus(401):
            return "Claude rejected the API key. Check Secrets.xcconfig."
        case .badStatus(429):
            return "Too many requests. Wait a minute and try again."
        case .badStatus(529):
            return "Claude is busy right now. Try again in a moment."
        case .badStatus(let code):
            return "Claude returned an error (\(code)). Please try again."
        case .refused:
            return "I can't help with that one. Let's try a different question."
        }
    }
}

// The shapes of the JSON going to and coming back from the API.
struct ChatMessage: Codable {
    let role: String
    let content: String
}

struct OutputConfig: Codable {
    let effort: String
}

struct ChatRequest: Codable {
    let model: String
    let maxTokens: Int
    let system: String
    let messages: [ChatMessage]
    let stream: Bool
    let outputConfig: OutputConfig
}

struct StreamEventJSON: Codable {
    struct Delta: Codable {
        let type: String?
        let text: String?
        let stopReason: String?

        enum CodingKeys: String, CodingKey {
            case type, text
            case stopReason = "stop_reason"
        }
    }
    let type: String
    let delta: Delta?
}
