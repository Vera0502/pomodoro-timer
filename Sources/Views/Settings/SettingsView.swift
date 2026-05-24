import SwiftUI

struct SettingsView: View {
    @ObservedObject var timer: TimerViewModel

    @State private var workDuration: Double
    @State private var shortBreakDuration: Double
    @State private var longBreakDuration: Double
    @State private var longBreakInterval: Double

    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    init(timer: TimerViewModel) {
        self.timer = timer
        let cfg = StorageService.shared.loadSettings()
        _workDuration = State(initialValue: Double(cfg.workDuration))
        _shortBreakDuration = State(initialValue: Double(cfg.shortBreakDuration))
        _longBreakDuration = State(initialValue: Double(cfg.longBreakDuration))
        _longBreakInterval = State(initialValue: Double(cfg.longBreakInterval))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Timer Settings")
                    .font(.headline)

                SliderSetting(
                    label: "Work Duration",
                    value: $workDuration,
                    range: 1...60,
                    step: 1,
                    unit: "min",
                    onChange: { save() }
                )

                SliderSetting(
                    label: "Short Break",
                    value: $shortBreakDuration,
                    range: 1...30,
                    step: 1,
                    unit: "min",
                    onChange: { save() }
                )

                SliderSetting(
                    label: "Long Break",
                    value: $longBreakDuration,
                    range: 5...60,
                    step: 1,
                    unit: "min",
                    onChange: { save() }
                )

                SliderSetting(
                    label: "Long Break Interval",
                    value: $longBreakInterval,
                    range: 2...6,
                    step: 1,
                    unit: "sessions",
                    onChange: { save() }
                )
            }
            .padding(16)
        }
    }

    private func save() {
        let config = TimerConfig(
            workDuration: Int(workDuration),
            shortBreakDuration: Int(shortBreakDuration),
            longBreakDuration: Int(longBreakDuration),
            longBreakInterval: Int(longBreakInterval)
        )
        timer.updateConfig(config)
    }
}

struct SliderSetting: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let unit: String
    var onChange: () -> Void

    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(Int(value)) \(unit)")
                    .font(.subheadline.monospacedDigit().bold())
                    .foregroundColor(tomatoRed)
            }

            Slider(value: $value, in: range, step: step) {
                Text(label)
            } onEditingChanged: { editing in
                if !editing { onChange() }
            }
            .tint(tomatoRed)
        }
    }
}
