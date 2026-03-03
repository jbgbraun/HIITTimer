import SwiftUI

struct DoneView: View {
    @EnvironmentObject var timerModel: TimerModel

    private var totalTimeFormatted: String {
        let total = Int(timerModel.elapsedWorkoutTime)
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Phase label
            Text("COMPLETE")
                .font(.system(size: 14, weight: .semibold))
                .tracking(6)
                .foregroundColor(.white)

            Spacer()
                .frame(height: 40)

            // Checkmark
            Text("✓")
                .font(.system(size: 88, weight: .ultraLight))
                .foregroundColor(.white)

            Spacer()
                .frame(height: 40)

            // Summary
            Text("\(timerModel.totalRounds) rounds — \(totalTimeFormatted) total")
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.5))
                .accessibilityLabel("Completed \(timerModel.totalRounds) rounds in \(totalTimeFormatted)")

            Spacer()

            // Again button
            Button(action: { timerModel.restart() }) {
                Text("AGAIN")
                    .font(.system(size: 13, weight: .medium))
                    .tracking(3)
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.horizontal, 28)
                    .padding(.vertical, 12)
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.2), lineWidth: 1.5)
                    )
            }
            .accessibilityLabel("Start new workout")

            Spacer()
                .frame(height: 60)
        }
    }
}

#Preview {
    DoneView()
        .environmentObject(TimerModel())
        .preferredColorScheme(.dark)
        .background(Color(hex: "0A0A0F"))
}
