import SwiftUI

struct PhaseIndicator: View {
    let phase: TimerPhase
    let completedCycles: Int

    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)
    private let mintGreen = Color(red: 0.35, green: 0.85, blue: 0.55)

    var body: some View {
        Text(label)
            .font(.subheadline.weight(.medium))
            .foregroundColor(phase == .work ? tomatoRed : mintGreen)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill((phase == .work ? tomatoRed : mintGreen).opacity(0.15))
            )
    }

    private var label: String {
        switch phase {
        case .work:
            return "Focus · \(completedCycles + 1)"
        case .shortBreak:
            return "Short Break"
        case .longBreak:
            return "Long Break"
        }
    }
}
