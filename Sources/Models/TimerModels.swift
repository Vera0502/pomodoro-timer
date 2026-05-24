import Foundation

enum TimerPhase: String, Codable, Equatable {
    case work
    case shortBreak
    case longBreak
}

enum TimerStatus: String, Codable, Equatable {
    case idle
    case running
    case paused
}

struct TimerConfig: Codable {
    var workDuration: Int       // minutes
    var shortBreakDuration: Int // minutes
    var longBreakDuration: Int  // minutes
    var longBreakInterval: Int  // sessions before long break

    static let `default` = TimerConfig(
        workDuration: 25,
        shortBreakDuration: 5,
        longBreakDuration: 15,
        longBreakInterval: 4
    )
}
