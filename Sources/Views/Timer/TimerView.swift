import SwiftUI

struct TimerView: View {
    @ObservedObject var timer: TimerViewModel

    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)

    var body: some View {
        VStack(spacing: 24) {
            PhaseIndicator(phase: timer.phase, completedCycles: timer.completedCycles)

            ZStack {
                CircularProgressView(
                    progress: timer.progress,
                    isWorkPhase: timer.isWorkPhase
                )

                VStack(spacing: 4) {
                    Text(timer.formattedTime)
                        .font(.system(size: 56, weight: .bold, design: .monospaced))
                        .foregroundColor(.primary)

                    Text(timer.status == .paused ? "Paused" : "")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(height: 16)
                }
            }

            HStack(spacing: 20) {
                // Reset button
                Button(action: timer.reset) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.secondary)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.gray.opacity(0.15)))
                }
                .buttonStyle(.plain)
                .disabled(timer.status == .idle)

                // Main action button
                Button(action: handleMainAction) {
                    Image(systemName: mainButtonIcon)
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 64, height: 64)
                        .background(
                            Circle()
                                .fill(mainButtonColor)
                                .shadow(color: mainButtonColor.opacity(0.4), radius: 8, y: 4)
                        )
                }
                .buttonStyle(.plain)

                // Skip button
                Button(action: timer.skip) {
                    Image(systemName: "forward.end.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.secondary)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.gray.opacity(0.15)))
                }
                .buttonStyle(.plain)
                .disabled(timer.status == .idle)
            }
            .padding(.top, 8)
        }
        .padding(.vertical, 24)
    }

    private func handleMainAction() {
        switch timer.status {
        case .idle:
            timer.start()
        case .running:
            timer.pause()
        case .paused:
            timer.resume()
        }
    }

    private var mainButtonIcon: String {
        switch timer.status {
        case .running: return "pause.fill"
        default: return "play.fill"
        }
    }

    private var mainButtonColor: Color {
        switch timer.status {
        case .running: return .orange
        default: return tomatoRed
        }
    }
}
