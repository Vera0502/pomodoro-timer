import SwiftUI

struct CircularProgressView: View {
    let progress: Double       // 0...1
    let isWorkPhase: Bool
    let lineWidth: CGFloat = 6

    private let diameter: CGFloat = 260
    private let tomatoRed = Color(red: 0.98, green: 0.32, blue: 0.32)
    private let mintGreen = Color(red: 0.35, green: 0.85, blue: 0.55)

    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: lineWidth)

            // Progress circle
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    isWorkPhase ? tomatoRed : mintGreen,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: progress)
        }
        .frame(width: diameter, height: diameter)
    }
}
