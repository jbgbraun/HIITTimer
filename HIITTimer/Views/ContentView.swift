import SwiftUI

struct ContentView: View {
    @EnvironmentObject var timerModel: TimerModel

    var body: some View {
        ZStack {
            timerModel.backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.6), value: timerModel.phase)

            Group {
                switch timerModel.phase {
                case .idle:
                    IdleView()
                case .ready:
                    ReadyView()
                case .warmup:
                    WarmupView()
                case .work:
                    WorkView()
                case .rest:
                    RestView()
                case .cooldown:
                    CooldownView()
                case .done:
                    DoneView()
                }
            }
            .transition(.opacity)
        }
        .onChange(of: timerModel.phase) {
            let active = timerModel.phase != .idle && timerModel.phase != .done
            UIApplication.shared.isIdleTimerDisabled = active
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(TimerModel())
}
