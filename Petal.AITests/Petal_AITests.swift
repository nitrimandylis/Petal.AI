import Foundation
import Testing
@testable import Petal_AI

struct StreakTests {
    let today = Date()
    func daysAgo(_ n: Int) -> String {
        Streak.dayID(for: Calendar.current.date(byAdding: .day, value: -n, to: today)!)
    }

    @Test func countsConsecutiveDaysEndingToday() {
        #expect(Streak.count(practiced: [daysAgo(0), daysAgo(1), daysAgo(2)], today: today) == 3)
    }

    @Test func yesterdayStillCountsBeforePractisingToday() {
        #expect(Streak.count(practiced: [daysAgo(1), daysAgo(2)], today: today) == 2)
    }

    @Test func gapBreaksTheStreak() {
        #expect(Streak.count(practiced: [daysAgo(0), daysAgo(2), daysAgo(3)], today: today) == 1)
        #expect(Streak.count(practiced: [daysAgo(2)], today: today) == 0)
    }
}

struct StreamParsingTests {
    @Test func readsTextFromADataLine() {
        let line = #"data: {"type":"content_block_delta","index":0,"delta":{"type":"text_delta","text":"Hi"}}"#
        #expect(ClaudeClient.parseEvent(line) == .text("Hi"))
    }

    @Test func spotsARefusal() {
        let line = #"data: {"type":"message_delta","delta":{"stop_reason":"refusal"},"usage":{"output_tokens":3}}"#
        #expect(ClaudeClient.parseEvent(line) == .refusal)
    }

    @Test func ignoresEverythingElse() {
        #expect(ClaudeClient.parseEvent("") == nil)
        #expect(ClaudeClient.parseEvent("event: content_block_delta") == nil)
        #expect(ClaudeClient.parseEvent(#"data: {"type":"content_block_delta","delta":{"type":"thinking_delta","thinking":"hmm"}}"#) == nil)
        #expect(ClaudeClient.parseEvent(#"data: {"type":"message_delta","delta":{"stop_reason":"end_turn"}}"#) == nil)
    }
}

struct HistoryTests {
    @Test func dropsLeadingRepliesSoTheUserGoesFirst() {
        let history = [Message(text: "old reply", isUser: false), Message(text: "hi", isUser: true), Message(text: "hello", isUser: false)]
        let roles = ClaudeClient.chatMessages(from: history).map(\.role)
        #expect(roles == ["user", "assistant"])
    }
}

struct MessageSavingTests {
    // chat.json files saved before `failed` existed must still load.
    @Test func oldSavedMessagesStillLoad() throws {
        let old = #"[{"id":"9A1B2C3D-0000-0000-0000-000000000000","text":"hi","isUser":true,"timestamp":0}]"#
        let messages = try JSONDecoder().decode([Message].self, from: Data(old.utf8))
        #expect(messages.count == 1)
        #expect(messages[0].failed == false)
    }
}
