import SwiftUI

// Base size for the whole idle screen — one source of truth
private let baseSize: CGFloat = 14
private let questionSize: CGFloat = baseSize * 1.15  // ~16pt — tighter to base for uniform feel
private let cardRadius: CGFloat = 18

struct IdleView: View {
    @EnvironmentObject var timerModel: TimerModel
    @StateObject private var vm = ConversationViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Compact header
            Text("HIIT")
                .font(.system(size: baseSize * 1.75, weight: .ultraLight))
                .tracking(12)
                .foregroundColor(.white.opacity(0.3))
                .padding(.top, 16)
                .padding(.bottom, 8)

            // Chat area
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        ForEach(vm.messages) { message in
                            ChatBubbleView(
                                message: message,
                                isActive: vm.activeQuestionId == message.id,
                                vm: vm,
                                timerModel: timerModel
                            )
                            .id(message.id)
                            .transition(.asymmetric(
                                insertion: .move(edge: .bottom).combined(with: .opacity),
                                removal: .opacity
                            ))

                            // Show pill options directly below the active question
                            if vm.activeQuestionId == message.id && vm.showPills && vm.currentStep != .summary {
                                PillOptionsView(vm: vm)
                                    .id("pills")
                                    .transition(.opacity)
                            }
                        }

                        if vm.isTyping {
                            TypingIndicatorView()
                                .id("typing")
                                .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                }
                .onChange(of: vm.messages.count) {
                    if let last = vm.messages.last {
                        withAnimation(.easeOut(duration: 0.3)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: vm.isTyping) {
                    if vm.isTyping {
                        withAnimation(.easeOut(duration: 0.3)) {
                            proxy.scrollTo("typing", anchor: .bottom)
                        }
                    }
                }
                .onChange(of: vm.showPills) {
                    if vm.showPills {
                        withAnimation(.easeOut(duration: 0.3)) {
                            proxy.scrollTo("pills", anchor: .bottom)
                        }
                    }
                }
            }
        }
        .onAppear { vm.begin() }
    }
}

// MARK: - Animated Glow Background

private struct GlowBackground: View {
    @State private var appeared = false

    var body: some View {
        ZStack {
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.3, green: 0.5, blue: 1.0).opacity(0.25),
                            Color(red: 0.2, green: 0.4, blue: 0.9).opacity(0.1),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 10,
                        endRadius: 140
                    )
                )
                .frame(width: 280, height: 120)
                .offset(x: appeared ? 8 : -8, y: appeared ? -4 : 4)
                .blur(radius: 50)

            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.4, green: 0.6, blue: 1.0).opacity(0.18),
                            Color(red: 0.3, green: 0.5, blue: 1.0).opacity(0.06),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 5,
                        endRadius: 100
                    )
                )
                .frame(width: 200, height: 80)
                .offset(x: appeared ? -12 : 12, y: appeared ? 6 : -6)
                .blur(radius: 40)

            Circle()
                .fill(Color(red: 0.3, green: 0.7, blue: 1.0).opacity(0.08))
                .frame(width: 100, height: 100)
                .offset(x: appeared ? 20 : -20, y: appeared ? -8 : 8)
                .blur(radius: 35)
        }
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                appeared = true
            }
        }
    }
}

// MARK: - Chat Bubble

private struct ChatBubbleView: View {
    let message: ChatMessage
    let isActive: Bool
    @ObservedObject var vm: ConversationViewModel
    @ObservedObject var timerModel: TimerModel

    var body: some View {
        switch message.kind {
        case .lastWorkoutCard:
            ZStack(alignment: .leading) {
                if isActive {
                    GlowBackground()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .offset(y: 10)
                }
                LastWorkoutCardView(vm: vm)
            }
        case .summaryCard:
            SummaryCardView(vm: vm, timerModel: timerModel)
        case .text:
            if message.sender == .app {
                ZStack {
                    if isActive {
                        GlowBackground()
                    }

                    Text(message.text)
                        .font(.system(size: questionSize, weight: .light))
                        .foregroundColor(isActive ? .white.opacity(0.95) : .white.opacity(0.4))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .overlay(
                            RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
                                .stroke(Color.white.opacity(isActive ? 0.12 : 0.06), lineWidth: 1)
                        )
                        .animation(.easeOut(duration: 0.5), value: isActive)
                }
                .padding(.vertical, 2)
            } else {
                HStack {
                    Spacer()
                    Text(message.text)
                        .font(.system(size: baseSize * 0.9, weight: .medium))
                        .tracking(0.5)
                        .foregroundColor(.white.opacity(0.35))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Color.white.opacity(0.04))
                        .clipShape(RoundedRectangle(cornerRadius: cardRadius * 0.5, style: .continuous))
                }
                .padding(.vertical, 2)
            }
        }
    }
}

// MARK: - Typing Indicator

private struct TypingIndicatorView: View {
    @State private var dotIndex = 0

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 5, height: 5)
                    .offset(y: dotIndex == i ? -3 : 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
        .onAppear {
            animateDots()
        }
    }

    private func animateDots() {
        Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.25)) {
                dotIndex = (dotIndex + 1) % 3
            }
        }
    }
}

// MARK: - Last Workout Card

private struct LastWorkoutCardView: View {
    @ObservedObject var vm: ConversationViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Same as last time?")
                .font(.system(size: questionSize, weight: .light))
                .foregroundColor(.white.opacity(0.85))

            Text(vm.lastWorkoutSummary)
                .font(.system(size: baseSize * 0.9, weight: .regular))
                .foregroundColor(.white.opacity(0.4))

            HStack(spacing: 8) {
                Button(action: { vm.selectLastWorkout() }) {
                    Text("Yes, let's go")
                        .font(.system(size: baseSize * 0.9, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Capsule())
                }
                .accessibilityLabel("Repeat last workout")

                Button(action: { vm.selectNewWorkout() }) {
                    Text("New workout")
                        .font(.system(size: baseSize * 0.9, weight: .medium))
                        .foregroundColor(.white.opacity(0.45))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1.5))
                }
                .accessibilityLabel("Configure new workout")
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: cardRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }
}

// MARK: - Summary Card

private struct SummaryCardView: View {
    @ObservedObject var vm: ConversationViewModel
    @ObservedObject var timerModel: TimerModel
    @State private var appeared = false

    var body: some View {
        ZStack {
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.3, green: 0.5, blue: 1.0).opacity(0.12),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 180
                    )
                )
                .frame(width: 300, height: 150)
                .blur(radius: 60)
                .opacity(appeared ? 1 : 0)

            VStack(spacing: 14) {
                HStack(spacing: 24) {
                    SummaryStat(label: "ROUNDS", value: "\(vm.rounds)")
                    SummaryStat(label: "WORK", value: "\(vm.workSeconds)s")
                    SummaryStat(label: "REST", value: "\(vm.restSeconds)s")
                }

                Rectangle()
                    .fill(Color.white.opacity(0.06))
                    .frame(height: 1)

                Text("Total: \(vm.totalFormatted)")
                    .font(.system(size: baseSize, weight: .regular))
                    .foregroundColor(.white.opacity(0.3))

                Button(action: { vm.applyAndStart(timerModel) }) {
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.25), lineWidth: 2)
                            .frame(width: 56, height: 56)

                        Image(systemName: "play.fill")
                            .font(.system(size: baseSize * 1.4))
                            .foregroundColor(.white)
                            .offset(x: 2)
                    }
                }
                .accessibilityLabel("Start workout")

                Button(action: { vm.startOver() }) {
                    Text("start over")
                        .font(.system(size: baseSize * 0.75, weight: .regular))
                        .foregroundColor(.white.opacity(0.2))
                }
                .accessibilityLabel("Start over configuration")
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(Color.white.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
        }
        .onAppear {
            withAnimation(.easeIn(duration: 1.0)) {
                appeared = true
            }
        }
    }
}

private struct SummaryStat: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: baseSize * 1.4, weight: .ultraLight))
                .foregroundColor(.white)
                .monospacedDigit()

            Text(label)
                .font(.system(size: baseSize * 0.6, weight: .medium))
                .tracking(2)
                .foregroundColor(.white.opacity(0.3))
        }
    }
}

// MARK: - Pill Options

private struct PillOptionsView: View {
    @ObservedObject var vm: ConversationViewModel

    var body: some View {
        VStack(spacing: 8) {
            FlowLayout(spacing: 6) {
                ForEach(pillOptions, id: \.value) { option in
                    PillButton(label: option.label) {
                        vm.selectValue(for: vm.currentStep, value: option.value, label: option.label)
                    }
                }
                PillButton(label: "Custom", isOutline: true) {
                    vm.showCustom()
                }
            }

            if vm.showCustomStepper {
                CustomStepperView(vm: vm)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(.top, 6)
        .padding(.bottom, 4)
    }

    private var pillOptions: [(label: String, value: Int)] {
        switch vm.currentStep {
        case .rounds: return [("4", 4), ("6", 6), ("8", 8), ("10", 10), ("12", 12)]
        case .work:   return [("20s", 20), ("30s", 30), ("40s", 40), ("45s", 45), ("60s", 60)]
        case .rest:   return [("10s", 10), ("15s", 15), ("20s", 20), ("30s", 30)]
        default:      return []
        }
    }
}

private struct PillButton: View {
    let label: String
    var isOutline: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: baseSize * 0.9, weight: .medium))
                .foregroundColor(.white.opacity(isOutline ? 0.35 : 0.75))
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(isOutline ? Color.clear : Color.white.opacity(0.07))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1.5))
        }
    }
}

private struct CustomStepperView: View {
    @ObservedObject var vm: ConversationViewModel

    var body: some View {
        HStack(spacing: 20) {
            Button(action: { decrement() }) {
                Image(systemName: "minus")
                    .font(.system(size: baseSize * 0.875, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
                    .frame(width: 36, height: 36)
                    .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 1.5))
            }
            .accessibilityLabel("Decrease")

            Text("\(vm.customValue)\(vm.customStepperUnit)")
                .font(.system(size: questionSize, weight: .ultraLight))
                .foregroundColor(.white)
                .monospacedDigit()
                .frame(minWidth: 60)
                .accessibilityLabel("Current value: \(vm.customValue)\(vm.customStepperUnit)")

            Button(action: { increment() }) {
                Image(systemName: "plus")
                    .font(.system(size: baseSize * 0.875, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
                    .frame(width: 36, height: 36)
                    .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 1.5))
            }
            .accessibilityLabel("Increase")

            Button(action: { vm.confirmCustom() }) {
                Text("OK")
                    .font(.system(size: baseSize * 0.8, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.12))
                    .clipShape(Capsule())
            }
            .accessibilityLabel("Confirm custom value")
        }
        .padding(.vertical, 8)
    }

    private func decrement() {
        let newValue = vm.customValue - vm.customStepperStep
        if newValue >= vm.customStepperRange.lowerBound {
            vm.customValue = newValue
        }
    }

    private func increment() {
        let newValue = vm.customValue + vm.customStepperStep
        if newValue <= vm.customStepperRange.upperBound {
            vm.customValue = newValue
        }
    }
}

// MARK: - Flow Layout

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            totalHeight = y + rowHeight
        }

        return (CGSize(width: maxWidth, height: totalHeight), positions)
    }
}

// MARK: - Preview

#Preview {
    IdleView()
        .environmentObject(TimerModel())
        .preferredColorScheme(.dark)
        .background(Color(hex: "0A0A0F"))
}
