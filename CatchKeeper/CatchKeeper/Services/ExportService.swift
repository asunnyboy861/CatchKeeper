import Foundation
import SwiftData

enum ExportService {
    static func csv(for catches: [Catch], useMetric: Bool) -> String {
        var lines = ["Date,Species,Weight,Length,Bait,Lure,Released,Latitude,Longitude,Spot,Temperature (F),Pressure (hPa),Wind (mph),Moon Phase,Notes"]
        let formatter = ISO8601DateFormatter()
        for item in catches {
            let weight = formatWeight(item.weight, useMetric: useMetric)
            let length = formatLength(item.length, useMetric: useMetric)
            let fields = [
                formatter.string(from: item.date),
                item.speciesName,
                weight,
                length,
                item.bait ?? "",
                item.lure ?? "",
                item.isReleased ? "yes" : "no",
                item.latitude.map { String(format: "%.6f", $0) } ?? "",
                item.longitude.map { String(format: "%.6f", $0) } ?? "",
                item.spotName ?? "",
                item.temperature.map { String(format: "%.1f", $0) } ?? "",
                item.pressure.map { String(format: "%.1f", $0) } ?? "",
                item.windSpeed.map { String(format: "%.1f", $0) } ?? "",
                item.moonPhaseName ?? "",
                (item.notes ?? "").replacingOccurrences(of: ",", with: ";")
            ]
            lines.append(fields.joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }

    static func gpx(for catches: [Catch]) -> String {
        var waypoints: [String] = []
        let formatter = ISO8601DateFormatter()
        for item in catches {
            guard let latitude = item.latitude, let longitude = item.longitude else { continue }
            let name = "\(item.speciesName)\(item.weight.map { String(format: " - %.1f lbs", $0) } ?? "")"
            let waypoint = """
                    <wpt lat="\(String(format: "%.6f", latitude))" lon="\(String(format: "%.6f", longitude))">
                        <time>\(formatter.string(from: item.date))</time>
                        <name>\(name)</name>
                    </wpt>
            """
            waypoints.append(waypoint)
        }
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="CatchKeeper" xmlns="http://www.topografix.com/GPX/1/1">
        \(waypoints.joined(separator: "\n"))
        </gpx>
        """
    }

    private static func formatWeight(_ pounds: Double?, useMetric: Bool) -> String {
        guard var value = pounds else { return "" }
        if useMetric { value *= 0.453592 }
        return String(format: "%.2f", value)
    }

    private static func formatLength(_ inches: Double?, useMetric: Bool) -> String {
        guard var value = inches else { return "" }
        if useMetric { value *= 2.54 }
        return String(format: "%.1f", value)
    }
}
