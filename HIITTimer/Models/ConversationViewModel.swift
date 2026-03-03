import SwiftUI

// MARK: - Data Models

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let sender: Sender
    let kind: MessageKind

    enum Sender: Equatable { case app, user }
    enum MessageKind: Equatable {
        case text
        case lastWorkoutCard
        case summaryCard
    }
}

enum ConversationStep: Int, CaseIterable {
    case greeting
    case rounds
    case work
    case rest
    case summary
}

// MARK: - View Model

@MainActor
class ConversationViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var currentStep: ConversationStep = .greeting
    @Published var isTyping: Bool = false
    @Published var showPills: Bool = false
    @Published var activeQuestionId: UUID? = nil

    // Draft settings
    @Published var rounds: Int = 8
    @Published var workSeconds: Int = 30
    @Published var restSeconds: Int = 15

    // Custom stepper state
    @Published var showCustomStepper: Bool = false
    @Published var customValue: Int = 30

    // Last workout persistence
    @AppStorage("lastRounds") private var lastRounds: Int = 0
    @AppStorage("lastWork") private var lastWork: Int = 0
    @AppStorage("lastRest") private var lastRest: Int = 0

    var hasLastWorkout: Bool {
        lastRounds > 0 && lastWork > 0
    }

    var lastWorkoutSummary: String {
        "\(lastRounds) rounds \u{00B7} \(lastWork)s work \u{00B7} \(lastRest)s rest"
    }

    var totalSeconds: Int {
        (workSeconds + restSeconds) * rounds - restSeconds
    }

    var totalFormatted: String {
        let m = totalSeconds / 60
        let s = totalSeconds % 60
        return String(format: "%d:%02d", m, s)
    }

    // MARK: - Flow Control

    func begin() {
        messages = []
        currentStep = .greeting
        isTyping = false
        showPills = false
        showCustomStepper = false

        appendAppMessage("Hey! Ready to train?", delay: 0.4)

        if hasLastWorkout {
            Task {
                try? await Task.sleep(for: .seconds(1.0))
                let msg = ChatMessage(text: lastWorkoutSummary, sender: .app, kind: .lastWorkoutCard)
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    messages.append(msg)
                }
                withAnimation(.easeInOut(duration: 0.8)) {
                    activeQuestionId = msg.id
                }
            }
        } else {
            advanceTo(.rounds, delay: 1.2)
        }
    }

    func selectLastWorkout() {
        activeQuestionId = nil
        rounds = lastRounds
        workSeconds = lastWork
        restSeconds = lastRest
        appendUserMessage("Same as last time!")
        advanceTo(.summary, delay: 0.6)
    }

    func selectNewWorkout() {
        activeQuestionId = nil
        appendUserMessage("New workout")
        advanceTo(.rounds, delay: 0.6)
    }

    func selectValue(for step: ConversationStep, value: Int, label: String) {
        activeQuestionId = nil
        appendUserMessage(label)
        showPills = false
        showCustomStepper = false

        switch step {
        case .rounds:
            rounds = value
            advanceTo(.work, delay: 0.6)
        case .work:
            workSeconds = value
            advanceTo(.rest, delay: 0.6)
        case .rest:
            restSeconds = value
            advanceTo(.summary, delay: 0.6)
        default:
            break
        }
    }

    func applyAndStart(_ timerModel: TimerModel) {
        timerModel.workDuration = workSeconds
        timerModel.restDuration = restSeconds
        timerModel.totalRounds = rounds
        timerModel.warmupDuration = 0
        timerModel.cooldownDuration = 0

        lastRounds = rounds
        lastWork = workSeconds
        lastRest = restSeconds

        timerModel.start()
    }

    func startOver() {
        begin()
    }

    // Custom stepper helpers
    var customStepperRange: ClosedRange<Int> {
        switch currentStep {
        case .rounds: return 1...30
        case .work: return 5...120
        case .rest: return 5...120
        default: return 1...100
        }
    }

    var customStepperStep: Int {
        currentStep == .rounds ? 1 : 5
    }

    var customStepperUnit: String {
        currentStep == .rounds ? "" : "s"
    }

    func showCustom() {
        switch currentStep {
        case .rounds: customValue = 8
        case .work: customValue = 30
        case .rest: customValue = 15
        default: customValue = 30
        }
        withAnimation(.easeOut(duration: 0.25)) {
            showCustomStepper = true
        }
    }

    func confirmCustom() {
        let label = currentStep == .rounds ? "\(customValue)" : "\(customValue)s"
        selectValue(for: currentStep, value: customValue, label: label)
    }

    // MARK: - Internal

    private func advanceTo(_ step: ConversationStep, delay: TimeInterval) {
        Task {
            isTyping = true
            try? await Task.sleep(for: .seconds(delay))
            isTyping = false
            currentStep = step

            let question: String
            switch step {
            case .rounds: question = "How many rounds?"
            case .work: question = "Work duration?"
            case .rest: question = "Rest between rounds?"
            case .summary: question = ""
            default: question = ""
            }

            if step == .summary {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    messages.append(ChatMessage(text: "Here's your workout:", sender: .app, kind: .summaryCard))
                }
            } else {
                let msg = ChatMessage(text: question, sender: .app, kind: .text)
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    messages.append(msg)
                }
                withAnimation(.easeInOut(duration: 0.8)) {
                    activeQuestionId = msg.id
                }
                try? await Task.sleep(for: .seconds(0.15))
                withAnimation(.easeOut(duration: 0.25)) {
                    showPills = true
                }
            }
        }
    }

    private func appendAppMessage(_ text: String, delay: TimeInterval) {
        Task {
            if delay > 0 {
                isTyping = true
                try? await Task.sleep(for: .seconds(delay))
                isTyping = false
            }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                messages.append(ChatMessage(text: text, sender: .app, kind: .text))
            }
        }
    }

    private func appendUserMessage(_ text: String) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            messages.append(ChatMessage(text: text, sender: .user, kind: .text))
        }
    }
}
