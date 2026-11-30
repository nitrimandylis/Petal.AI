import Foundation

struct Message: Codable, Identifiable {
    var id = UUID()
    var text: String
    let isUser: Bool
    var timestamp = Date()

    // True when the reply could not be fetched. Failed replies are never saved,
    // so `failed` is left out of the JSON (this also keeps old chat.json files loading).
    var failed = false

    enum CodingKeys: String, CodingKey {
        case id, text, isUser, timestamp
    }
}
