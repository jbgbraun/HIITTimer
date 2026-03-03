import SwiftUI

struct RoundProgressDots: View {
    let totalRounds: Int
    let currentRound: Int
    let accentColor: Color

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...totalRounds, id: \.self) { round in
                RoundedRectangle(cornerRadius: 4)
                    .fill(dotColor(for: round))
                    .frame(
                        width: dotWidth(for: round),
                        height: 8
                    )
                    .animation(.easeInOut(duration: 0.3), value: currentRound)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Round \(currentRound) of \(totalRounds)")
    }

    private func dotWidth(for round: Int) -> CGFloat {
        round == currentRound ? 24 : 8
    }

    private func dotColor(for round: Int) -> Color {
        if round < currentRound {
            return accentColor
        } else if round == currentRound {
            return accentColor
        } else {
            return Color.white.opacity(0.1)
        }
    }
}

#Preview {
    RoundProgressDots(totalRounds: 8, currentRound: 3, accentColor: Color(hex: "22C55E"))
        .preferredColorScheme(.dark)
        .padding()
        .background(Color(hex: "0A0A0F"))
}
