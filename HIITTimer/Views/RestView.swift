import SwiftUI

struct RestView: View {
    @EnvironmentObject var timerModel: TimerModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Phase label
            Text("REST")
                .font(.system(size: 14, weight: .semibold))
                .tracking(6)
                .foregroundColor(Color(hex: "8B5CF6"))

            Spacer()
                .frame(height: 32)

            // Timer with breathing pulse
            ZStack {
                // Breathing pulse animation
                BreathingPulseView()
                    .frame(width: 280, height: 280)

                // Progress ring (subtle during rest)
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

                // Timer text
                Text(timerModel.timeRemainingFormatted)
                    .font(.system(size: 88, weight: .ultraLight))
                    .foregroundColor(.white)
                    .monospacedDigit()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Rest timer, \(timerModel.timeRemainingFormatted) remaining")

            Spacer()
                .frame(height: 12)

            // Breathing guide text
            BreathingTextView()
                .accessibilityHidden(true)

            Spacer()
                .frame(height: 20)

            // Round progress dots
            RoundProgressDots(
                totalRounds: timerModel.totalRounds,
                currentRound: timerModel.currentRound,
                accentColor: Color(hex: "8B5CF6")
            )

            Spacer()
                .frame(height: 12)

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

// MARK: - Breathing Pulse View

struct BreathingPulseView: View {
    private let breathCycleDuration: Double = 6.0 // 3s inhale + 3s exhale

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let now = timeline.date.timeIntervalSinceReferenceDate
                let cycleProgress = (now.truncatingRemainder(dividingBy: breathCycleDuration)) / breathCycleDuration

                // 0..0.5 = inhale (expand), 0.5..1.0 = exhale (contract)
                let breathPhase: Double
                if cycleProgress < 0.5 {
                    // Inhale: ease in-out from 0 to 1
                    breathPhase = easeInOut(cycleProgress * 2)
                } else {
                    // Exhale: ease in-out from 1 to 0
                    breathPhase = easeInOut(1.0 - (cycleProgress - 0.5) * 2)
                }

                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let baseRadius: CGFloat = 60
                let expandAmount: CGFloat = 30
                let currentRadius = baseRadius + expandAmount * breathPhase

                // Layer 1: Outer glow
                let outerRadius = currentRadius * 1.8
                let outerGradient = Gradient(colors: [
                    Color(hex: "8B5CF6").opacity(0.08 + 0.06 * breathPhase),
                    Color(hex: "8B5CF6").opacity(0.0)
                ])
                context.fill(
                    Circle().path(in: CGRect(
                        x: center.x - outerRadius,
                        y: center.y - outerRadius,
                        width: outerRadius * 2,
                        height: outerRadius * 2
                    )),
                    with: .radialGradient(
                        outerGradient,
                        center: center,
                        startRadius: 0,
                        endRadius: outerRadius
                    )
                )

                // Layer 2: Mid glow
                let midRadius = currentRadius * 1.3
                let midGradient = Gradient(colors: [
                    Color(hex: "A78BFA").opacity(0.15 + 0.1 * breathPhase),
                    Color(hex: "7C3AED").opacity(0.05),
                    Color(hex: "8B5CF6").opacity(0.0)
                ])
                context.fill(
                    Circle().path(in: CGRect(
                        x: center.x - midRadius,
                        y: center.y - midRadius,
                        width: midRadius * 2,
                        height: midRadius * 2
                    )),
                    with: .radialGradient(
                        midGradient,
                        center: center,
                        startRadius: 0,
                        endRadius: midRadius
                    )
                )

                // Layer 3: Core glow
                let coreGradient = Gradient(colors: [
                    Color(hex: "C4B5FD").opacity(0.2 + 0.15 * breathPhase),
                    Color(hex: "8B5CF6").opacity(0.1 + 0.08 * breathPhase),
                    Color(hex: "8B5CF6").opacity(0.0)
                ])
                context.fill(
                    Circle().path(in: CGRect(
                        x: center.x - currentRadius,
                        y: center.y - currentRadius,
                        width: currentRadius * 2,
                        height: currentRadius * 2
                    )),
                    with: .radialGradient(
                        coreGradient,
                        center: center,
                        startRadius: 0,
                        endRadius: currentRadius
                    )
                )

                // Floating particles
                let particleCount = 6
                for i in 0..<particleCount {
                    let angle = (Double(i) / Double(particleCount)) * .pi * 2 + now * 0.3
                    let orbitRadius = currentRadius * 1.1 + sin(now * 0.5 + Double(i)) * 8
                    let px = center.x + cos(angle) * orbitRadius
                    let py = center.y + sin(angle) * orbitRadius
                    let particleSize: CGFloat = 2 + sin(now + Double(i) * 1.5) * 1
                    let particleOpacity = 0.2 + 0.15 * breathPhase + sin(now * 0.8 + Double(i)) * 0.1

                    context.fill(
                        Circle().path(in: CGRect(
                            x: px - particleSize / 2,
                            y: py - particleSize / 2,
                            width: particleSize,
                            height: particleSize
                        )),
                        with: .color(Color(hex: "C4B5FD").opacity(max(0, particleOpacity)))
                    )
                }
            }
        }
    }

    private func easeInOut(_ t: Double) -> Double {
        return t < 0.5
            ? 2 * t * t
            : 1 - pow(-2 * t + 2, 2) / 2
    }
}

// MARK: - Breathing Text View

struct BreathingTextView: View {
    private let breathCycleDuration: Double = 6.0

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.1)) { timeline in
            let info = breathInfo(for: timeline.date)
            Text(info.text)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Color(hex: "8B5CF6").opacity(0.5 * info.opacity))
        }
    }

    private func breathInfo(for date: Date) -> (text: String, opacity: Double) {
        let now = date.timeIntervalSinceReferenceDate
        let cycleProgress = (now.truncatingRemainder(dividingBy: breathCycleDuration)) / breathCycleDuration
        let isInhale = cycleProgress < 0.5
        let phaseProgress = isInhale ? cycleProgress * 2 : (cycleProgress - 0.5) * 2

        let fadeOpacity: Double
        if phaseProgress < 0.15 {
            fadeOpacity = phaseProgress / 0.15
        } else if phaseProgress > 0.85 {
            fadeOpacity = (1.0 - phaseProgress) / 0.15
        } else {
            fadeOpacity = 1.0
        }

        return (isInhale ? "breathe in" : "breathe out", fadeOpacity)
    }
}

#Preview {
    RestView()
        .environmentObject(TimerModel())
        .preferredColorScheme(.dark)
        .background(Color(hex: "0A0A12"))
}
