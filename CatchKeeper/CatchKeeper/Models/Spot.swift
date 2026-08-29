import Foundation
import SwiftData

@Model
final class Spot {
    @Attribute(.unique) var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var catchCount: Int
    var lastVisited: Date?
    var isHotSpot: Bool
    var createdAt: Date

    init(name: String, latitude: Double, longitude: Double) {
        self.id = UUID()
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.catchCount = 0
        self.isHotSpot = false
        self.createdAt = .now
    }
}
