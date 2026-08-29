import Foundation

enum SolunarCalculator {
    static func feedingIntensity(for date: Date = .now) -> Int {
        MoonPhaseCalculator.feedingIntensity(for: MoonPhaseCalculator.phase(for: date))
    }

    static func nextFeedingWindow(after date: Date = .now) -> (start: Date, major: Bool)? {
        let phase = MoonPhaseCalculator.phase(for: date)
        let lagSeconds = phase * 24.84 * 3600

        guard let noon = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: date) else {
            return nil
        }

        var upperTransit = noon.addingTimeInterval(lagSeconds)
        if upperTransit < date.addingTimeInterval(-3600 * 12) {
            upperTransit = upperTransit.addingTimeInterval(86400)
        }

        let windows: [(Date, Bool)] = [
            (upperTransit, true),
            (upperTransit.addingTimeInterval(12.42 * 3600), true),
            (upperTransit.addingTimeInterval(-6.21 * 3600), false),
            (upperTransit.addingTimeInterval(6.21 * 3600), false)
        ]

        let upcoming = windows
            .map { window in window.0 < date ? (window.0.addingTimeInterval(86400), window.1) : window }
            .filter { $0.0 >= date }
            .min { $0.0 < $1.0 }
        return upcoming
    }
}
