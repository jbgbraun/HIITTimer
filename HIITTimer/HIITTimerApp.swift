import SwiftUI

@main
struct HIITTimerApp: App {
    @StateObject private var timerModel = TimerModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(timerModel)
                .preferredColorScheme(.dark)
        }
        .onChange(of: scenePhase) {
            timerModel.scenePhaseChanged(to: scenePhase)
        }
    }
}
