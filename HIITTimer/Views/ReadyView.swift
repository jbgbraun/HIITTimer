import SwiftUI

struct ReadyView: View {
    @EnvironmentObject var timerModel: TimerModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Phase label
            Text("GET READY")
                .font(.system(size: 14, weight: .semibold))
                .tracking(6)
                .foregroundColor(Color(hex: "F5A623"))

            Spacer()
                .frame(height: 40)

            // Large countdown
            Text("\(Int(ceil(timerModel.timeRemaining)))")
                .font(.system(size: 120, weight: .ultraLight))
                .foregroundColor(.white)
                .monospacedDigit()
                .contentTransition(.numericText())
                .accessibilityLabel("Starting in \(Int(ceil(timerModel.timeRemaining)))")

            Spacer()
        }
    }
}

#Preview {
    ReadyView()
        .environmentObject(TimerModel())
        .preferredColorScheme(.dark)
        .background(Color(hex: "0A0A0F"))
}
