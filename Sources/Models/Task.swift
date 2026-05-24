import Foundation

struct Task: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var completed: Bool
    var estimatedPomodoros: Int
    var completedPomodoros: Int
    let createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        completed: Bool = false,
        estimatedPomodoros: Int = 1,
        completedPomodoros: Int = 0,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.completed = completed
        self.estimatedPomodoros = estimatedPomodoros
        self.completedPomodoros = completedPomodoros
        self.createdAt = createdAt
    }
}
