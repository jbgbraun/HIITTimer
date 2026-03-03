import SwiftUI

struct CooldownView: View {
    @EnvironmentObject var timerModel: TimerModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Phase label
            Text("COOL DOWN")
                .font(.system(size: 14, weight: .semibold))
                .tracking(6)
                .foregroundColor(Color(hex: "8B5CF6"))

            Spacer()
                .frame(height: 32)

            // Timer with breathing pulse
            ZStack {
                BreathingPulseView()
                    .frame(width: 280, height: 280)

                Circle()
                    .stroke(Color.white.opacity(0.04), lineWidth: 4)
                    .frame(width: 240, height: 240)

                Circle()
                    .trim(from: 0, to: timerModel.progress)
                    .stroke(
                        Color(hex: "8B5CF6").opacity(0.4),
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
            .accessibilityLabel("Cooldown timer, \(timerModel.timeRemainingFormatted) remaining")

            Spacer()
                .frame(height: 12)

            BreathingTextView()
                .accessibilityHidden(true)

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
    CooldownView()
        .environmentObject(TimerModel())
        .preferredColorScheme(.dark)
        .background(Color(hex: "0A0A12"))
}
