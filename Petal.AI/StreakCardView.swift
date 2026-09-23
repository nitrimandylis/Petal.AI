import SwiftUI

struct StreakCardView: View {
    // Updates by itself whenever Streak.markPracticed() writes a new day.
    @AppStorage(Streak.storageKey) private var stored = ""

    var body: some View {
        let practiced = Streak.days(from: stored)

        VStack(alignment: .leading, spacing: 8) {
            Text("Weekly Streak")
                .font(.headline)

            HStack(spacing: 12) {
                ForEach(Streak.currentWeek(), id: \.self) { day in
                    VStack {
                        Circle()
                            .fill(practiced.contains(Streak.dayID(for: day)) ? Theme.accentColor : Theme.fieldBackground)
                            .frame(width: 35, height: 35)
                        Text(day.formatted(.dateTime.weekday(.abbreviated)))
                            .font(.caption)
                    }
                }
            }

            let count = Streak.count(practiced: practiced)
            Text("Your streak is \(count) \(count == 1 ? "day" : "days")")
                .font(.subheadline)
                .padding(.top, 8)
        }
    }
}
