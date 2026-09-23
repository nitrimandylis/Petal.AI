import Foundation

// Talks to NVIDIA NIM, which uses the same request format as OpenAI's chat API.
enum NIMClient {
    static let url = URL(string: "https://integrate.api.nvidia.com/v1/chat/completions")!
    static let model = "nvidia/nemotron-3-super-120b-a12b"

    // Comes from Secrets.xcconfig through Info.plist.
    static var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "NVIDIAAPIKey") as? String ?? ""
    }

    static let systemPrompt: String = {
        guard let path = Bundle.main.path(forResource: "system_prompt", ofType: "txt"),
              let text = try? String(contentsOfFile: path, encoding: .utf8)
        else { return "You are Petal, a friendly soft-skills coach." }
        return text
    }()

    // Sends the conversation and calls onChunk with each piece of the reply as it arrives.
    static func streamReply(history: [Message], onChunk: (String) -> Void) async throws {
        if apiKey.isEmpty {
            throw NIMError.missingKey
        }

        var messages = [ChatMessage(role: "system", content: systemPrompt)]
        for message in history {
            messages.append(ChatMessage(role: message.isUser ? "user" : "assistant", content: message.text))
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(ChatRequest(model: model, messages: messages, stream: true))

        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status != 200 {
            throw NIMError.badStatus(status)
        }

        for try await line in bytes.lines {
            if let chunk = parseChunk(line) {
                onChunk(chunk)
            }
        }
    }

    // Streamed replies arrive as lines like: data: {"choices":[{"delta":{"content":"Hi"}}]}
    // Returns the text in the line, or nil for anything else (blank lines, "data: [DONE]").
    static func parseChunk(_ line: String) -> String? {
        guard line.hasPrefix("data: ") else { return nil }
        let json = line.dropFirst("data: ".count)
        guard let data = json.data(using: .utf8),
              let chunk = try? JSONDecoder().decode(StreamChunk.self, from: data)
        else { return nil }
        return chunk.choices.first?.delta.content
    }
}

enum NIMError: LocalizedError {
    case missingKey
    case badStatus(Int)

    var errorDescription: String? {
        switch self {
        case .missingKey:
            return "No NVIDIA API key. Copy Secrets.example.xcconfig to Secrets.xcconfig and add your key."
        case .badStatus(401):
            return "NVIDIA rejected the API key. Check Secrets.xcconfig."
        case .badStatus(429):
            return "Too many requests. Wait a minute and try again."
        case .badStatus(let code):
            return "NVIDIA returned an error (\(code)). Please try again."
        }
    }
}

// The shapes of the JSON going to and coming back from the API.
struct ChatMessage: Codable {
    let role: String
    let content: String
}

struct ChatRequest: Codable {
    let model: String
    let messages: [ChatMessage]
    let stream: Bool
}

struct StreamChunk: Codable {
    struct Choice: Codable {
        let delta: Delta
    }
    struct Delta: Codable {
        let content: String?
    }
    let choices: [Choice]
}
