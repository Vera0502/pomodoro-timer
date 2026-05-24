import UserNotifications

final class NotificationService {
    static let shared = NotificationService()

    private var authorized = false

    private init() {}

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            self.authorized = granted
        }
    }

    func notify(phase: TimerPhase) {
        guard authorized else { return }

        let content = UNMutableNotificationContent()
        switch phase {
        case .work:
            content.title = "Time to Focus"
            content.body = "Break is over. Start your next work session."
        case .shortBreak:
            content.title = "Break Time"
            content.body = "Work session complete. Take a short break."
        case .longBreak:
            content.title = "Long Break"
            content.body = "Great work. Enjoy a longer break."
        }
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
