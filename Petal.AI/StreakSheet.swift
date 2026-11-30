import SwiftUI

// Opened from the flame in the nav bar: the streak count and this week's days.
struct StreakSheet: View {
    // Updates by itself whenever Streak.markPracticed() writes a new day.
    @AppStorage(Streak.storageKey) private var stored = ""

    var body: some View {
        let practiced = Streak.days(from: stored)
        let count = Streak.count(practiced: practiced)
        let today = Streak.dayID(for: .now)

        VStack(spacing: 24) {
            VStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(count > 0 ? Theme.pink : Color.secondary)
                Text("\(count) \(count == 1 ? "day" : "days")")
                    .font(.largeTitle.bold())
                Text(count > 0 ? "Keep it going: send one message a day." : "Send a message today to start a streak.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 10) {
                ForEach(Streak.currentWeek(), id: \.self) { day in
                    let id = Streak.dayID(for: day)
                    VStack(spacing: 6) {
                        Circle()
                            .fill(practiced.contains(id) ? Theme.pink : Color(.tertiarySystemFill))
                            .overlay {
                                if id == today {
                                    Circle().strokeBorder(Theme.pink, lineWidth: 2)
                                }
                            }
                            .frame(width: 36, height: 36)
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    StreakSheet()
}
