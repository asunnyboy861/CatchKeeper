import Foundation

enum MoonPhaseCalculator {
    private static let referenceNewMoon = Date(timeIntervalSince1970: 947182440)
    private static let lunarMonth = 29.530588853

    static func phase(for date: Date = .now) -> Double {
        let daysSinceNewMoon = date.timeIntervalSince(referenceNewMoon) / 86400
        let cyclePosition = daysSinceNewMoon.truncatingRemainder(dividingBy: lunarMonth)
        let normalized = cyclePosition < 0 ? cyclePosition + lunarMonth : cyclePosition
        return normalized / lunarMonth
    }

    static func name(for phase: Double) -> String {
        switch phase {
        case 0..<0.03, 0.97...1.0: return "New Moon"
        case 0.03..<0.22: return "Waxing Crescent"
        case 0.22..<0.28: return "First Quarter"
        case 0.28..<0.47: return "Waxing Gibbous"
        case 0.47..<0.53: return "Full Moon"
        case 0.53..<0.72: return "Waning Gibbous"
        case 0.72..<0.78: return "Last Quarter"
        case 0.78..<0.97: return "Waning Crescent"
        default: return "New Moon"
        }
    }

    static func icon(for phase: Double) -> String {
        switch phase {
        case 0..<0.03, 0.97...1.0: return "moonphase.new.moon"
        case 0.03..<0.22: return "moonphase.waxing.crescent"
        case 0.22..<0.28: return "moonphase.first.quarter"
        case 0.28..<0.47: return "moonphase.waxing.gibbous"
        case 0.47..<0.53: return "moonphase.full.moon"
        case 0.53..<0.72: return "moonphase.waning.gibbous"
        case 0.72..<0.78: return "moonphase.last.quarter"
        case 0.78..<0.97: return "moonphase.waning.crescent"
        default: return "moonphase.new.moon"
        }
    }

    static func feedingIntensity(for phase: Double) -> Int {
        let distanceFromExtreme = min(abs(phase), abs(phase - 0.5), abs(phase - 1.0))
        if distanceFromExtreme < 0.05 { return 5 }
        if distanceFromExtreme < 0.15 { return 4 }
        if distanceFromExtreme < 0.20 { return 3 }
        return 2
    }
}
