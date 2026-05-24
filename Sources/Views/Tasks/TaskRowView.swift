import SwiftUI

struct TaskRowView: View {
    let task: Task
    let isActive: Bool
    let onToggle: () -> Void
    let onDelete: () -> Void
    let onFocus: () -> Void

    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    var body: some View {
        HStack(spacing: 10) {
            // Checkbox
            Button(action: onToggle) {
                Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18))
                    .foregroundColor(task.completed ? .green : .secondary.opacity(0.6))
            }
            .buttonStyle(.plain)

            // Title + pomodoro count
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .foregroundColor(task.completed ? .secondary : .primary)
                    .strikethrough(task.completed)
                    .lineLimit(1)

                Text("\(task.completedPomodoros)/\(task.estimatedPomodoros) pomodoros")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Focus button
            if !task.completed {
                Button(action: onFocus) {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(isActive ? tomatoRed : .secondary.opacity(0.5))
                }
                .buttonStyle(.plain)
            }

            // Delete button
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary.opacity(0.4))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isActive ? tomatoRed.opacity(0.08) : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isActive ? tomatoRed.opacity(0.2) : Color.clear, lineWidth: 1)
                )
        )
    }
}
