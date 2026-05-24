import Foundation
import Combine

final class TimerViewModel: ObservableObject {
    @Published var phase: TimerPhase = .work
    @Published var status: TimerStatus = .idle
    @Published var remainingSeconds: Int
    @Published var totalSeconds: Int
    @Published var completedCycles: Int = 0
    @Published var completedToday: Int = 0
    @Published var currentTaskId: UUID? = nil

    private var config: TimerConfig
    private var timer: AnyCancellable?
    private let storage = StorageService.shared
    private let notifications = NotificationService.shared
    private let sound = SoundService.shared

    init() {
        let saved = storage.loadSettings()
        self.config = saved
        self.totalSeconds = saved.workDuration * 60
        self.remainingSeconds = saved.workDuration * 60
        self.completedToday = storage.getStats().today
    }

    // MARK: - Actions

    func start(with configOverride: TimerConfig? = nil) {
        if let cfg = configOverride {
            config = cfg
            storage.saveSettings(cfg)
        }

        // If paused, resume
        if status == .paused {
            status = .running
            startTick()
            return
        }

        // Fresh start
        if status != .running {
            phase = .work
            totalSeconds = config.workDuration * 60
            remainingSeconds = totalSeconds
            completedCycles = 0
        }

        status = .running
        startTick()
    }

    func pause() {
        status = .paused
        timer?.cancel()
        timer = nil
        updateMenuBar()
    }

    func resume() {
        start()
    }

    func reset() {
        timer?.cancel()
        timer = nil
        phase = .work
        status = .idle
        totalSeconds = config.workDuration * 60
        remainingSeconds = totalSeconds
        completedCycles = 0
        currentTaskId = nil
        updateMenuBar()
    }

    func skip() {
        timer?.cancel()
        timer = nil
        transitionToNextPhase()
    }

    func updateConfig(_ newConfig: TimerConfig) {
        config = newConfig
        storage.saveSettings(newConfig)
        if status == .idle {
            totalSeconds = newConfig.workDuration * 60
            remainingSeconds = totalSeconds
            updateMenuBar()
        }
    }

    // MARK: - Private

    private func startTick() {
        timer?.cancel()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
        updateMenuBar()
    }

    private func tick() {
        guard status == .running else { return }
        if remainingSeconds > 0 {
            remainingSeconds -= 1
            updateMenuBar()
        } else {
            timer?.cancel()
            timer = nil
            transitionToNextPhase()
        }
    }

    private func updateMenuBar() {
        DispatchQueue.main.async {
            MenuBarController.shared.updateTitle(
                text: self.formattedTime,
                isWork: self.isWorkPhase,
                status: self.status
            )
        }
    }

    func notifyStateChanged() {
        updateMenuBar()
    }

    private func transitionToNextPhase() {
        switch phase {
        case .work:
            completedCycles += 1
            completedToday += 1
            recordSession()

            if completedCycles % config.longBreakInterval == 0 {
                phase = .longBreak
                totalSeconds = config.longBreakDuration * 60
            } else {
                phase = .shortBreak
                totalSeconds = config.shortBreakDuration * 60
            }
        case .shortBreak, .longBreak:
            phase = .work
            totalSeconds = config.workDuration * 60
        }

        remainingSeconds = totalSeconds
        status = .idle
        notifications.notify(phase: phase)
        sound.playPhaseComplete()
        updateMenuBar()
    }

    private func recordSession() {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        let record = SessionRecord(
            date: f.string(from: Date()),
            duration: config.workDuration
        )
        storage.saveSession(record)
    }

    // MARK: - Helpers

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return Double(remainingSeconds) / Double(totalSeconds)
    }

    var formattedTime: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    var phaseLabel: String {
        switch phase {
        case .work: return "Focus"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        }
    }

    var cycleLabel: String {
        phase == .work ? "\(completedCycles + 1)" : ""
    }

    var isWorkPhase: Bool {
        phase == .work
    }
}
