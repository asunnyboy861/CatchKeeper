import CoreLocation
import WeatherKit

struct WeatherSnapshot {
    var temperature: Double
    var pressure: Double
    var pressureTrend: String
    var windSpeed: Double
    var windDirection: Double
    var cloudCover: Double
    var humidity: Double
    var conditionCode: String
}

enum PressureTrendAnalyzer {
    static func analyze(_ trend: WeatherKit.PressureTrend) -> String {
        switch trend {
        case .rising: return "rising"
        case .falling: return "falling"
        case .steady: return "steady"
        @unknown default: return "steady"
        }
    }

    static func activityRating(for trend: String?) -> ActivityRating {
        switch trend {
        case "falling": return .excellent
        case "rising": return .good
        default: return .fair
        }
    }
}

enum ActivityRating: Int {
    case fair = 2
    case good = 3
    case excellent = 5

    var label: String {
        switch self {
        case .fair: return "Fair"
        case .good: return "Good"
        case .excellent: return "Excellent"
        }
    }

    var stars: String {
        String(repeating: "⭐", count: rawValue)
    }
}

@MainActor
final class WeatherProvider {
    static let shared = WeatherProvider()

    func currentSnapshot(for location: CLLocation) async -> WeatherSnapshot? {
        do {
            let weather = try await WeatherKit.WeatherService.shared.weather(for: location)
            return snapshot(from: weather.currentWeather)
        } catch {
            return nil
        }
    }

    func historicalSnapshot(for location: CLLocation, date: Date) async -> WeatherSnapshot? {
        do {
            let start = date.addingTimeInterval(-7200)
            let hourly = try await WeatherKit.WeatherService.shared.weather(
                for: location,
                including: .hourly(startDate: start, endDate: date.addingTimeInterval(3600))
            )
            guard let hour = hourly.forecast.last else { return nil }
            return snapshot(fromHour: hour)
        } catch {
            return nil
        }
    }

    private func snapshot(from current: CurrentWeather) -> WeatherSnapshot {
        WeatherSnapshot(
            temperature: current.temperature.converted(to: .fahrenheit).value,
            pressure: current.pressure.converted(to: .hectopascals).value,
            pressureTrend: PressureTrendAnalyzer.analyze(current.pressureTrend),
            windSpeed: current.wind.speed.converted(to: .milesPerHour).value,
            windDirection: current.wind.direction.converted(to: .degrees).value,
            cloudCover: current.cloudCover,
            humidity: current.humidity,
            conditionCode: String(describing: current.condition)
        )
    }

    private func snapshot(fromHour hour: HourWeather) -> WeatherSnapshot {
        WeatherSnapshot(
            temperature: hour.temperature.converted(to: .fahrenheit).value,
            pressure: hour.pressure.converted(to: .hectopascals).value,
            pressureTrend: "steady",
            windSpeed: hour.wind.speed.converted(to: .milesPerHour).value,
            windDirection: hour.wind.direction.converted(to: .degrees).value,
            cloudCover: hour.cloudCover,
            humidity: hour.humidity,
            conditionCode: String(describing: hour.condition)
        )
    }
}
