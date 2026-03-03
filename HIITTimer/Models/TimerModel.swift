import SwiftUI
import Combine

enum TimerPhase: Equatable {
    case idle
    case ready
    case warmup
    case work
    case rest
    case cooldown
    case done
}

@MainActor
class TimerModel: ObservableObject {
    // MARK: - Settings
    @Published var workDuration: Int = 30
    @Published var restDuration: Int = 15
    @Published var totalRounds: Int = 8
    @Published var warmupDuration: Int = 0
    @Published var cooldownDuration: Int = 0

    // MARK: - Timer State
    @Published var phase: TimerPhase = .idle
    @Published var timeRemaining: Double = 3
    @Published var currentRound: Int = 1
    @Published var elapsedWorkoutTime: TimeInterval = 0

    // MARK: - Internal
    private var timerCancellable: AnyCancellable?
    private var lastTick: Date?
    private var countdownTicksPlayed: Set<Int> = []
    private var backgroundedAt: Date?

    // MARK: - Managers
    let audioManager = AudioManager()
    let hapticManager = HapticManager()

    // MARK: - Computed
    var totalWorkoutSeconds: Int {
        warmupDuration + (workDuration + restDuration) * totalRounds - restDuration + cooldownDuration
    }

    var totalWorkoutFormatted: String {
        let minutes = totalWorkoutSeconds / 60
        let seconds = totalWorkoutSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var currentPhaseDuration: Double {
        switch phase {
        case .ready: return 3
        case .warmup: return Double(warmupDuration)
        case .work: return Double(workDuration)
        case .rest: return Double(restDuration)
        case .cooldown: return Double(cooldownDuration)
        default: return 0
        }
    }

    var progress: Double {
        guard currentPhaseDuration > 0 else { return 0 }
        return 1.0 - (timeRemaining / currentPhaseDuration)
    }

    var timeRemainingFormatted: String {
        let total = max(0, Int(ceil(timeRemaining)))
        let minutes = total / 60
        let seconds = total % 60
        if minutes > 0 {
            return String(format: "%d:%02d", minutes, seconds)
        } else {
            return String(format: "0:%02d", seconds)
        }
    }

    var accentColor: Color {
        switch phase {
        case .idle: return .white
        case .ready: return Color(hex: "F5A623")
        case .warmup: return Color(hex: "F5A623")
        case .work: return Color(hex: "22C55E")
        case .rest: return Color(hex: "8B5CF6")
        case .cooldown: return Color(hex: "8B5CF6")
        case .done: return .white
        }
    }

    var backgroundColor: Color {
        switch phase {
        case .idle, .done: return Color(hex: "0A0A0F")
        case .ready: return Color(hex: "0A0A0F")
        case .warmup: return Color(hex: "0F0E0A")
        case .work: return Color(hex: "0C1A0C")
        case .rest, .cooldown: return Color(hex: "0A0A12")
        }
    }

    var phaseLabel: String {
        switch phase {
        case .idle: return ""
        case .ready: return "GET READY"
        case .warmup: return "WARM UP"
        case .work: return "WORK"
        case .rest: return "REST"
        case .cooldown: return "COOL DOWN"
        case .done: return "COMPLETE"
        }
    }

    // MARK: - Actions

    func start() {
        currentRound = 1
        elapsedWorkoutTime = 0
        countdownTicksPlayed = []
        transitionTo(.ready)
    }

    func reset() {
        stopTimer()
        phase = .idle
        timeRemaining = 0
        currentRound = 1
        elapsedWorkoutTime = 0
    }

    func restart() {
        reset()
    }

    func scenePhaseChanged(to newPhase: ScenePhase) {
        switch newPhase {
        case .background:
            backgroundedAt = Date()
        case .active:
            guard let backgroundedAt else { return }
            let elapsed = Date().timeIntervalSince(backgroundedAt)
            self.backgroundedAt = nil
            fastForward(by: elapsed)
        default:
            break
        }
    }

    private func fastForward(by elapsed: TimeInterval) {
        guard phase != .idle && phase != .done else { return }

        var remaining = elapsed

        // Track elapsed workout time for non-ready phases
        if phase != .ready {
            elapsedWorkoutTime += min(remaining, timeRemaining)
        }

        while remaining > 0 {
            if timeRemaining > remaining {
                timeRemaining -= remaining
                remaining = 0
            } else {
                remaining -= timeRemaining
                timeRemaining = 0
                // Advance phase inline (without starting timers or playing sounds)
                switch phase {
                case .ready:
                    if warmupDuration > 0 {
                        phase = .warmup
                        timeRemaining = Double(warmupDuration)
                    } else {
                        phase = .work
                        timeRemaining = Double(workDuration)
                    }
                case .warmup:
                    phase = .work
                    timeRemaining = Double(workDuration)
                case .work:
                    if currentRound >= totalRounds {
                        if cooldownDuration > 0 {
                            phase = .cooldown
                            timeRemaining = Double(cooldownDuration)
                        } else {
                            phase = .done
                            stopTimer()
                            audioManager.playCompletion()
                            hapticManager.successNotification()
                            return
                        }
                    } else {
                        phase = .rest
                        timeRemaining = Double(restDuration)
                    }
                case .rest:
                    currentRound += 1
                    phase = .work
                    timeRemaining = Double(workDuration)
                case .cooldown:
                    phase = .done
                    stopTimer()
                    audioManager.playCompletion()
                    hapticManager.successNotification()
                    return
                default:
                    return
                }
                // Track elapsed workout time for the new phase (skip ready)
                if phase != .ready && phase != .done {
                    elapsedWorkoutTime += min(remaining, timeRemaining)
                }
            }
        }
        // Update lastTick so the running timer continues correctly
        lastTick = Date()
    }

    // MARK: - State Machine

    private func transitionTo(_ newPhase: TimerPhase) {
        countdownTicksPlayed = []

        withAnimation(.easeInOut(duration: 0.5)) {
            phase = newPhase
        }

        switch newPhase {
        case .ready:
            timeRemaining = 3
            audioManager.playTick()
            hapticManager.lightImpact()
            startTimer()

        case .warmup:
            timeRemaining = Double(warmupDuration)
            audioManager.playPhaseChange()
            hapticManager.mediumImpact()
            startTimer()

        case .work:
            timeRemaining = Double(workDuration)
            audioManager.playPhaseChange()
            hapticManager.heavyImpact()
            startTimer()

        case .rest:
            timeRemaining = Double(restDuration)
            audioManager.playPhaseChange()
            hapticManager.mediumImpact()
            startTimer()

        case .cooldown:
            timeRemaining = Double(cooldownDuration)
            audioManager.playPhaseChange()
            hapticManager.mediumImpact()
            startTimer()

        case .done:
            stopTimer()
            audioManager.playCompletion()
            hapticManager.successNotification()

        case .idle:
            break
        }
    }

    // MARK: - Timer

    private func startTimer() {
        stopTimer()
        lastTick = Date()

        timerCancellable = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
        lastTick = nil
    }

    private func tick() {
        guard let last = lastTick else { return }
        let now = Date()
        let delta = now.timeIntervalSince(last)
        lastTick = now

        if phase != .idle && phase != .done && phase != .ready {
            elapsedWorkoutTime += delta
        }

        timeRemaining -= delta

        // Countdown ticks at 3, 2, 1
        let secondsLeft = Int(ceil(timeRemaining))
        if secondsLeft >= 1 && secondsLeft <= 3 && !countdownTicksPlayed.contains(secondsLeft) {
            if timeRemaining <= Double(secondsLeft) && timeRemaining > Double(secondsLeft) - 0.1 {
                countdownTicksPlayed.insert(secondsLeft)
                audioManager.playTick()
                hapticManager.lightImpact()
            }
        }

        if timeRemaining <= 0 {
            timeRemaining = 0
            advancePhase()
        }
    }

    private func advancePhase() {
        switch phase {
        case .ready:
            if warmupDuration > 0 {
                transitionTo(.warmup)
            } else {
                transitionTo(.work)
            }

        case .warmup:
            transitionTo(.work)

        case .work:
            if currentRound >= totalRounds {
                if cooldownDuration > 0 {
                    transitionTo(.cooldown)
                } else {
                    transitionTo(.done)
                }
            } else {
                transitionTo(.rest)
            }

        case .rest:
            currentRound += 1
            transitionTo(.work)

        case .cooldown:
            transitionTo(.done)

        default:
            break
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
