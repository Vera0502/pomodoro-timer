import Foundation

final class StatsViewModel: ObservableObject {
    @Published var stats: StatsResult

    private let storage = StorageService.shared

    init() {
        stats = storage.getStats()
    }

    func refresh() {
        stats = storage.getStats()
    }
}
