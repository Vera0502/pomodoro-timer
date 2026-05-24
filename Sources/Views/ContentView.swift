import SwiftUI

struct ContentView: View {
    @ObservedObject var timerVM: TimerViewModel
    @StateObject private var taskVM = TaskViewModel()
    @StateObject private var statsVM = StatsViewModel()

    @State private var selectedTab = 0

    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    var body: some View {
        VStack(spacing: 0) {
            // Tab bar
            HStack(spacing: 0) {
                TabButton(
                    icon: "timer",
                    label: "Timer",
                    isSelected: selectedTab == 0,
                    action: { selectedTab = 0 }
                )
                TabButton(
                    icon: "checklist",
                    label: "Tasks",
                    isSelected: selectedTab == 1,
                    action: { selectedTab = 1 }
                )
                TabButton(
                    icon: "chart.bar.fill",
                    label: "Stats",
                    isSelected: selectedTab == 2,
                    action: { selectedTab = 2 }
                )
                TabButton(
                    icon: "gearshape.fill",
                    label: "Settings",
                    isSelected: selectedTab == 3,
                    action: { selectedTab = 3 }
                )
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)

            Divider()
                .padding(.top, 12)

            // Content
            TabContentView(
                tab: selectedTab,
                timer: timerVM,
                task: taskVM,
                stats: statsVM,
                onStartFocus: { task in
                    taskVM.focusOnTask(task)
                    timerVM.currentTaskId = task.id
                    timerVM.start()
                    selectedTab = 0
                }
            )
        }
    }
}

struct TabButton: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void

    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                Text(label)
                    .font(.caption2)
            }
            .foregroundColor(isSelected ? tomatoRed : .secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? tomatoRed.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}

struct TabContentView: View {
    let tab: Int
    let timer: TimerViewModel
    let task: TaskViewModel
    let stats: StatsViewModel
    let onStartFocus: (Task) -> Void

    var body: some View {
        Group {
            switch tab {
            case 0:
                TimerView(timer: timer)
            case 1:
                TaskListView(viewModel: task, onStartFocus: onStartFocus)
            case 2:
                StatsView(viewModel: stats)
            case 3:
                SettingsView(timer: timer)
            default:
                TimerView(timer: timer)
            }
        }
        .frame(maxHeight: .infinity)
    }
}
