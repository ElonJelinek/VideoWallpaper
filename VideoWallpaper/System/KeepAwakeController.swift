import Foundation

enum KeepAwakePreset: CaseIterable {
    case tenMinutes
    case fifteenMinutes
    case thirtyMinutes
    case oneHour
    case twoHours
    case fiveHours

    var duration: TimeInterval {
        switch self {
        case .tenMinutes: return 10 * 60
        case .fifteenMinutes: return 15 * 60
        case .thirtyMinutes: return 30 * 60
        case .oneHour: return 60 * 60
        case .twoHours: return 2 * 60 * 60
        case .fiveHours: return 5 * 60 * 60
        }
    }

    var titleKey: String {
        switch self {
        case .tenMinutes: return "keepAwake.10minutes"
        case .fifteenMinutes: return "keepAwake.15minutes"
        case .thirtyMinutes: return "keepAwake.30minutes"
        case .oneHour: return "keepAwake.1hour"
        case .twoHours: return "keepAwake.2hours"
        case .fiveHours: return "keepAwake.5hours"
        }
    }
}

final class KeepAwakeController {
    private var activity: NSObjectProtocol?
    private var expirationTimer: Timer?

    private(set) var activeDuration: TimeInterval?
    private(set) var expirationDate: Date?

    var isActive: Bool {
        activity != nil && expirationDate.map { $0 > Date() } == true
    }

    var isCustomDuration: Bool {
        guard let duration = activeDuration else { return false }
        return !KeepAwakePreset.allCases.contains {
            abs($0.duration - duration) < 0.5
        }
    }

    var remainingTime: TimeInterval? {
        guard isActive, let expirationDate = expirationDate else { return nil }
        return max(0, expirationDate.timeIntervalSinceNow)
    }

    func activate(for duration: TimeInterval) {
        guard duration > 0 else {
            deactivate()
            return
        }
        deactivate()
        activeDuration = duration
        expirationDate = Date(timeIntervalSinceNow: duration)
        activity = ProcessInfo.processInfo.beginActivity(
            options: [.idleDisplaySleepDisabled],
            reason: L("keepAwake.reason")
        )
        let timer = Timer(timeInterval: duration, repeats: false) { [weak self] _ in
            self?.deactivate()
        }
        RunLoop.main.add(timer, forMode: .common)
        expirationTimer = timer
    }

    func deactivate() {
        expirationTimer?.invalidate()
        expirationTimer = nil
        if let activity = activity {
            ProcessInfo.processInfo.endActivity(activity)
        }
        activity = nil
        activeDuration = nil
        expirationDate = nil
    }

    deinit {
        deactivate()
    }
}
