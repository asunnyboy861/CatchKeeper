import Foundation
import SwiftData

@Model
final class Catch {
    @Attribute(.unique) var id: UUID
    var date: Date
    var speciesName: String
    var speciesEmoji: String
    var weight: Double?
    var length: Double?
    var isReleased: Bool
    var bait: String?
    var lure: String?
    var notes: String?
    var latitude: Double?
    var longitude: Double?
    var spotName: String?
    var temperature: Double?
    var pressure: Double?
    var pressureTrend: String?
    var windSpeed: Double?
    var windDirection: Double?
    var cloudCover: Double?
    var humidity: Double?
    var weatherCondition: String?
    var moonPhase: Double?
    var moonPhaseName: String?
    var photoData: Data?
    var isPersonalBest: Bool
    var isWeatherFilled: Bool
    var deletedAt: Date?

    init(
        id: UUID = UUID(),
        date: Date = .now,
        speciesName: String,
        speciesEmoji: String = "🐟",
        weight: Double? = nil,
        length: Double? = nil,
        isReleased: Bool = false,
        bait: String? = nil,
        lure: String? = nil,
        notes: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        spotName: String? = nil
    ) {
        self.id = id
        self.date = date
        self.speciesName = speciesName
        self.speciesEmoji = speciesEmoji
        self.weight = weight
        self.length = length
        self.isReleased = isReleased
        self.bait = bait
        self.lure = lure
        self.notes = notes
        self.latitude = latitude
        self.longitude = longitude
        self.spotName = spotName
        self.isWeatherFilled = false
        self.isPersonalBest = false
    }
}
