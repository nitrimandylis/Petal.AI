import Foundation

// A streak is the run of days in a row with at least one message sent.
// Practiced days are saved in UserDefaults as one string: "2026-09-21,2026-09-22,2026-09-23".
enum Streak {
    static let storageKey = "practicedDays"

    static func dayID(for date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }

    static func days(from stored: String) -> Set<String> {
        Set(stored.split(separator: ",").map(String.init))
    }

    static func markPracticed(on date: Date = .now) {
        let stored = UserDefaults.standard.string(forKey: storageKey) ?? ""
        var practiced = days(from: stored)
        practiced.insert(dayID(for: date))
        UserDefaults.standard.set(practiced.sorted().joined(separator: ","), forKey: storageKey)
    }

    // Counts back from today. If today has no practice yet, yesterday's streak still counts.
    static func count(practiced: Set<String>, today: Date = .now) -> Int {
        let calendar = Calendar.current
        var day = today
        if !practiced.contains(dayID(for: day)) {
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }

        var count = 0
        while practiced.contains(dayID(for: day)) {
            count += 1
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        return count
    }

    // The seven dates of the current week, in the user's locale order.
    static func currentWeek(containing date: Date = .now) -> [Date] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: date)!.start
        return (0..<7).map { calendar.date(byAdding: .day, value: $0, to: start)! }
    }
}
