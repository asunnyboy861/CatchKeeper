import CoreLocation
import SwiftUI
import SwiftData
import UIKit

struct SaveResult {
    let catchRecord: Catch
    let isPersonalBest: Bool
    let previousBest: Double?
}

@MainActor
@Observable
final class CatchRecorder {
    var isRecording = false
    var currentLocation: CLLocation?
    var currentWeather: WeatherSnapshot?
    var isWeatherPending = false

    private let weatherProvider = WeatherProvider.shared

    func startRecording() async {
        isRecording = true
        isWeatherPending = false
        HapticManager.shared.tap(.light)

        let location = await LocationManager.shared.getCurrentLocation()
        currentLocation = location

        if let location {
            currentWeather = await weatherProvider.currentSnapshot(for: location)
        } else {
            currentWeather = nil
        }
        if currentWeather == nil {
            isWeatherPending = true
        }
    }

    func reset() {
        isRecording = false
        currentLocation = nil
        currentWeather = nil
        isWeatherPending = false
    }

    func saveCatch(
        species: Species,
        weight: Double?,
        length: Double?,
        bait: String?,
        lure: String?,
        notes: String?,
        isReleased: Bool,
        photo: UIImage?,
        spotName: String?,
        context: ModelContext
    ) -> SaveResult {
        let phase = MoonPhaseCalculator.phase(for: .now)

        let newCatch = Catch(
            date: .now,
            speciesName: species.name,
            speciesEmoji: species.emoji,
            weight: weight,
            length: length,
            isReleased: isReleased,
            bait: bait,
            lure: lure,
            notes: notes,
            latitude: currentLocation?.coordinate.latitude,
            longitude: currentLocation?.coordinate.longitude,
            spotName: spotName
        )

        if let weather = currentWeather {
            newCatch.temperature = weather.temperature
            newCatch.pressure = weather.pressure
            newCatch.pressureTrend = weather.pressureTrend
            newCatch.windSpeed = weather.windSpeed
            newCatch.windDirection = weather.windDirection
            newCatch.cloudCover = weather.cloudCover
            newCatch.humidity = weather.humidity
            newCatch.weatherCondition = weather.conditionCode
            newCatch.moonPhase = phase
            newCatch.moonPhaseName = MoonPhaseCalculator.name(for: phase)
            newCatch.isWeatherFilled = true
        }

        if let photo {
            newCatch.photoData = compress(photo)
        }

        var previousBest: Double?
        var isPersonalBest = false
        if let weight {
            if let currentBest = species.personalBestWeight {
                previousBest = currentBest
                if weight > currentBest {
                    species.personalBestWeight = weight
                    species.personalBestDate = .now
                    newCatch.isPersonalBest = true
                    isPersonalBest = true
                    HapticManager.shared.celebrate()
                } else {
                    HapticManager.shared.success()
                }
            } else {
                species.personalBestWeight = weight
                species.personalBestDate = .now
                newCatch.isPersonalBest = true
                isPersonalBest = true
                HapticManager.shared.celebrate()
            }
        } else {
            HapticManager.shared.success()
        }

        species.totalCaught += 1

        if let location = currentLocation {
            updateSpot(at: location, spotName: spotName, context: context)
        }

        context.insert(newCatch)
        try? context.save()

        isRecording = false
        return SaveResult(catchRecord: newCatch, isPersonalBest: isPersonalBest, previousBest: previousBest)
    }

    private func compress(_ image: UIImage) -> Data? {
        let maxDimension: CGFloat = 1600
        var target = image
        if max(image.size.width, image.size.height) > maxDimension {
            let scale = maxDimension / max(image.size.width, image.size.height)
            let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let renderer = UIGraphicsImageRenderer(size: newSize)
            target = renderer.image { _ in
                image.draw(in: CGRect(origin: .zero, size: newSize))
            }
        }
        return target.jpegData(compressionQuality: 0.7)
    }

    private func updateSpot(at location: CLLocation, spotName: String?, context: ModelContext) {
        let descriptor = FetchDescriptor<Spot>()
        let spots = (try? context.fetch(descriptor)) ?? []

        if let existingSpot = spots.first(where: { spot in
            let spotLocation = CLLocation(latitude: spot.latitude, longitude: spot.longitude)
            return location.distance(from: spotLocation) < 50
        }) {
            existingSpot.catchCount += 1
            existingSpot.lastVisited = .now
            if existingSpot.catchCount >= 3 {
                existingSpot.isHotSpot = true
            }
        } else {
            let newSpot = Spot(
                name: spotName ?? "Spot \(spots.count + 1)",
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
            )
            newSpot.catchCount = 1
            newSpot.lastVisited = .now
            context.insert(newSpot)
        }
    }
}
