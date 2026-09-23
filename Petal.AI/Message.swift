import Foundation

struct Message: Codable, Identifiable {
    var id = UUID()
    var text: String
    let isUser: Bool
    var timestamp = Date()
}
