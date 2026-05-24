import Foundation

final class StorageService {
    static let shared = StorageService()

    private let fileManager = FileManager.default
    private let dataDir: URL

    private init() {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        dataDir = appSupport.appendingPathComponent("PomodoroTimer")
        try? fileManager.createDirectory(at: dataDir, withIntermediateDirectories: true)
    }

    // MARK: - Settings

    func loadSettings() -> TimerConfig {
        let url = dataDir.appendingPathComponent("settings.json")
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(TimerConfig.self, from: data)
        else { return .default }
        return decoded
    }

    func saveSettings(_ config: TimerConfig) {
        let url = dataDir.appendingPathComponent("settings.json")
        guard let data = try? JSONEncoder().encode(config) else { return }
        try? data.write(to: url)
    }

    // MARK: - Tasks

    func loadTasks() -> [Task] {
        let url = dataDir.appendingPathComponent("tasks.json")
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Task].self, from: data)
        else { return [] }
        return decoded
    }

    func saveTasks(_ tasks: [Task]) {
        let url = dataDir.appendingPathComponent("tasks.json")
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        try? data.write(to: url)
    }

    // MARK: - Sessions

    func loadSessions() -> [SessionRecord] {
        let url = dataDir.appendingPathComponent("sessions.json")
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([SessionRecord].self, from: data)
        else { return [] }
        return decoded
    }

    func saveSession(_ record: SessionRecord) {
        var sessions = loadSessions()
        sessions.append(record)
        let url = dataDir.appendingPathComponent("sessions.json")
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        try? data.write(to: url)
    }

    // MARK: - Stats

    func getStats() -> StatsResult {
        let sessions = loadSessions()
        let now = Date().timeIntervalSince1970
        let daySec: TimeInterval = 24 * 60 * 60
        let weekStart = now - 7 * daySec
        let monthStart = now - 30 * daySec

        let today = dateString(from: Date())
        let thisWeek = sessions.filter { $0.timestamp >= weekStart }
        let thisMonth = sessions.filter { $0.timestamp >= monthStart }

        var dailyMap: [String: DailySummary] = [:]
        for s in thisMonth {
            var existing = dailyMap[s.date] ?? DailySummary(date: s.date, count: 0, totalMinutes: 0)
            existing.count += 1
            existing.totalMinutes += s.duration
            dailyMap[s.date] = existing
        }

        let daily = dailyMap.values.sorted { $0.date < $1.date }

        return StatsResult(
            today: thisWeek.filter { $0.date == today }.count,
            thisWeek: thisWeek.count,
            thisMonth: thisMonth.count,
            total: sessions.count,
            daily: daily
        )
    }

    private func dateString(from date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}
