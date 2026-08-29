import Foundation

enum UnitFormatter {
    static func weight(_ pounds: Double?, useMetric: Bool) -> String {
        guard let pounds else { return "" }
        return useMetric ? String(format: "%.1f kg", pounds * 0.453592) : String(format: "%.1f lbs", pounds)
    }

    static func length(_ inches: Double?, useMetric: Bool) -> String {
        guard let inches else { return "" }
        return useMetric ? String(format: "%.0f cm", inches * 2.54) : String(format: "%.0f in", inches)
    }

    static func temperature(_ fahrenheit: Double?) -> String {
        guard let fahrenheit else { return "" }
        return String(format: "%.0f°F", fahrenheit)
    }

    static func pressure(_ hectopascals: Double?) -> String {
        guard let hectopascals else { return "" }
        return String(format: "%.0f hPa", hectopascals)
    }

    static func trendSymbol(_ trend: String?) -> String {
        switch trend {
        case "rising": return "📈"
        case "falling": return "📉"
        default: return "➡️"
        }
    }
}
