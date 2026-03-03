import UIKit

class HapticManager {
    private let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let mediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let lightGenerator = UIImpactFeedbackGenerator(style: .light)
    private let notificationGenerator = UINotificationFeedbackGenerator()

    init() {
        heavyGenerator.prepare()
        mediumGenerator.prepare()
        lightGenerator.prepare()
        notificationGenerator.prepare()
    }

    func heavyImpact() {
        heavyGenerator.impactOccurred()
        heavyGenerator.prepare()
    }

    func mediumImpact() {
        mediumGenerator.impactOccurred()
        mediumGenerator.prepare()
    }

    func lightImpact() {
        lightGenerator.impactOccurred()
        lightGenerator.prepare()
    }

    func successNotification() {
        notificationGenerator.notificationOccurred(.success)
        notificationGenerator.prepare()
    }
}
