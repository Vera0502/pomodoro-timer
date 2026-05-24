import SwiftUI

struct TaskListView: View {
    @ObservedObject var viewModel: TaskViewModel
    var onStartFocus: (Task) -> Void

    @State private var newTaskTitle = ""

    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    var body: some View {
        VStack(spacing: 0) {
            // Input field
            HStack(spacing: 8) {
                TextField("What are you working on?", text: $newTaskTitle)
                    .textFieldStyle(.plain)
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.primary.opacity(0.06))
                    )
                    .onSubmit { addTask() }

                Button(action: addTask) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(newTaskTitle.isEmpty ? tomatoRed.opacity(0.4) : tomatoRed)
                        )
                }
                .buttonStyle(.plain)
                .disabled(newTaskTitle.isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            // Task list
            if viewModel.tasks.isEmpty {
                Spacer()
                Text("No tasks yet. Add one to get started.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 6) {
                        Section {
                            ForEach(viewModel.incompleteTasks) { task in
                                TaskRowView(
                                    task: task,
                                    isActive: viewModel.activeTaskId == task.id,
                                    onToggle: { viewModel.toggleTask(task) },
                                    onDelete: { viewModel.deleteTask(task) },
                                    onFocus: { onStartFocus(task) }
                                )
                            }
                        }

                        if !viewModel.completedTasks.isEmpty {
                            Section {
                                Text("Completed (\(viewModel.completedTasks.count))")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.top, 16)
                                    .padding(.horizontal, 12)

                                ForEach(viewModel.completedTasks) { task in
                                    TaskRowView(
                                        task: task,
                                        isActive: false,
                                        onToggle: { viewModel.toggleTask(task) },
                                        onDelete: { viewModel.deleteTask(task) },
                                        onFocus: {}
                                    )
                                    .opacity(0.5)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }

    private func addTask() {
        let trimmed = newTaskTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        viewModel.addTask(title: trimmed)
        newTaskTitle = ""
    }
}
