import Foundation

final class TaskViewModel: ObservableObject {
    @Published var tasks: [Task] = []
    @Published var activeTaskId: UUID? = nil

    private let storage = StorageService.shared

    init() {
        tasks = storage.loadTasks()
    }

    func addTask(title: String) {
        let task = Task(title: title)
        tasks.append(task)
        persist()
    }

    func toggleTask(_ task: Task) {
        guard let idx = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[idx].completed.toggle()
        if tasks[idx].completed, activeTaskId == task.id {
            activeTaskId = nil
        }
        persist()
    }

    func deleteTask(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        if activeTaskId == task.id {
            activeTaskId = nil
        }
        persist()
    }

    func focusOnTask(_ task: Task) {
        activeTaskId = task.id
    }

    func incrementPomodoro(for taskId: UUID?) {
        guard let id = taskId,
              let idx = tasks.firstIndex(where: { $0.id == id }),
              !tasks[idx].completed
        else { return }
        tasks[idx].completedPomodoros += 1
        persist()
    }

    // MARK: - Computed

    var incompleteTasks: [Task] {
        tasks.filter { !$0.completed }
    }

    var completedTasks: [Task] {
        tasks.filter { $0.completed }
    }

    // MARK: - Private

    private func persist() {
        storage.saveTasks(tasks)
    }
}
