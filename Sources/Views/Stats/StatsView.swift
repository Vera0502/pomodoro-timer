import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: StatsViewModel

    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Stat cards
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    StatCard(label: "Today", value: viewModel.stats.today, color: tomatoRed)
                    StatCard(label: "This Week", value: viewModel.stats.thisWeek, color: .orange)
                    StatCard(label: "This Month", value: viewModel.stats.thisMonth, color: .blue)
                    StatCard(label: "Total", value: viewModel.stats.total, color: .green)
                }

                // Bar chart
                if !viewModel.stats.daily.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Last 30 Days")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.secondary)

                        BarChartView(data: viewModel.stats.daily)
                            .frame(height: 140)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.primary.opacity(0.05))
                    )
                }
            }
            .padding(16)
        }
        .onAppear { viewModel.refresh() }
    }
}

struct StatCard: View {
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(.title2, design: .monospaced).bold())
                .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.primary.opacity(0.05))
        )
    }
}

struct BarChartView: View {
    let data: [DailySummary]
    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    var body: some View {
        let maxCount = data.map(\.count).max() ?? 1

        GeometryReader { geo in
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(data, id: \.date) { day in
                    let barHeight = maxCount > 0
                        ? (CGFloat(day.count) / CGFloat(maxCount)) * geo.size.height
                        : 0

                    RoundedRectangle(cornerRadius: 2)
                        .fill(tomatoRed.opacity(0.7))
                        .frame(height: max(barHeight, 2))
                }
            }
        }
    }
}
