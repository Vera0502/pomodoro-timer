import Foundation

struct SessionRecord: Identifiable, Codable {
    let id: UUID
    let date: String       // "YYYY-MM-DD"
    let duration: Int      // minutes
    let timestamp: TimeInterval

    init(id: UUID = UUID(), date: String, duration: Int, timestamp: TimeInterval = Date().timeIntervalSince1970) {
        self.id = id
        self.date = date
        self.duration = duration
        self.timestamp = timestamp
    }
}

struct DailySummary: Codable {
    let date: String
    var count: Int
    var totalMinutes: Int
}

struct StatsResult {
    let today: Int
    let thisWeek: Int
    let thisMonth: Int
    let total: Int
    let daily: [DailySummary]
}
