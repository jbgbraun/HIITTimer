import SwiftUI

struct WarmupView: View {
    @EnvironmentObject var timerModel: TimerModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Phase label
            Text("WARM UP")
                .font(.system(size: 14, weight: .semibold))
                .tracking(6)
                .foregroundColor(Color(hex: "F5A623"))

            Spacer()
                .frame(height: 32)

            // Timer with progress ring
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 4)
                    .frame(width: 240, height: 240)

                Circle()
                    .trim(from: 0, to: timerModel.progress)
                    .stroke(
                        Color(hex: "F5A623"),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 240, height: 240)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1.0 / 60.0), value: timerModel.progress)

                Text(timerModel.timeRemainingFormatted)
                    .font(.system(size: 88, weight: .ultraLight))
                    .foregroundColor(.white)
                    .monospacedDigit()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Warmup timer, \(timerModel.timeRemainingFormatted) remaining")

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
    WarmupView()
        .environmentObject(TimerModel())
        .preferredColorScheme(.dark)
        .background(Color(hex: "0F0E0A"))
}
