import SwiftUI

struct WorkView: View {
    @EnvironmentObject var timerModel: TimerModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Phase label
            Text("WORK")
                .font(.system(size: 14, weight: .semibold))
                .tracking(6)
                .foregroundColor(Color(hex: "22C55E"))

            Spacer()
                .frame(height: 32)

            // Timer with progress ring
            ZStack {
                // Progress ring background
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 4)
                    .frame(width: 240, height: 240)

                // Progress ring
                Circle()
                    .trim(from: 0, to: timerModel.progress)
                    .stroke(
                        Color(hex: "22C55E"),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 240, height: 240)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1.0 / 60.0), value: timerModel.progress)

                // Timer text
                Text(timerModel.timeRemainingFormatted)
                    .font(.system(size: 88, weight: .ultraLight))
                    .foregroundColor(.white)
                    .monospacedDigit()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Work timer, \(timerModel.timeRemainingFormatted) remaining")

            Spacer()
                .frame(height: 40)

            // Round progress dots
            RoundProgressDots(
                totalRounds: timerModel.totalRounds,
                currentRound: timerModel.currentRound,
                accentColor: Color(hex: "22C55E")
            )

            Spacer()
                .frame(height: 12)

            // Round text
            Text("Round \(timerModel.currentRound) of \(timerModel.totalRounds)")
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(.white.opacity(0.35))
                .accessibilityLabel("Round \(timerModel.currentRound) of \(timerModel.totalRounds)")

            Spacer()

            // Reset button
            Button(action: { timerModel.reset() }) {
                Text("RESET")
                    .font(.system(size: 13, weight: .medium))
                    .tracking(3)
                    .foregroundColor(.white.opacity(0.4))
                    .padding(.horizontal, 28)
                    .padding(.vertical, 12)
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.15), lineWidth: 1.5)
                    )
            }
            .accessibilityLabel("Reset workout")

            Spacer()
                .frame(height: 50)
        }
    }
}

#Preview {
    WorkView()
        .environmentObject(TimerModel())
        .preferredColorScheme(.dark)
        .background(Color(hex: "0C1A0C"))
}
