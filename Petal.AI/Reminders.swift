import UserNotifications

enum Reminders {
    static let id = "dailyReminder"

    // Returns false if the user said no to notifications.
    static func enable() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let allowed = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        if !allowed {
            return false
        }

        let content = UNMutableNotificationContent()
        content.title = "Time to practise"
        content.body = "A few minutes with Petal keeps your streak going."
        content.sound = .default

        var time = DateComponents()
        time.hour = 9
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)

        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        return true
    }

    static func disable() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
}
