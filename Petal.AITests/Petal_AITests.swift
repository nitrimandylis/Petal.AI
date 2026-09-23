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
        #expect(NIMClient.parseChunk(#"data: {"choices":[{"delta":{"content":"Hi"}}]}"#) == "Hi")
    }

    @Test func ignoresEverythingElse() {
        #expect(NIMClient.parseChunk("") == nil)
        #expect(NIMClient.parseChunk("data: [DONE]") == nil)
        #expect(NIMClient.parseChunk(#"data: {"choices":[{"delta":{"role":"assistant"}}]}"#) == nil)
    }
}
