import CoreLocation
import Foundation
import Network
import SwiftData

@MainActor
final class WeatherBackfillService {
    static let shared = WeatherBackfillService()

    private let monitor = NWPathMonitor()
    private var isRunning = false
    private var lastFillNotice: Date?

    var hasRecentRestore: Bool {
        if let lastFillNotice {
            return Date().timeIntervalSince(lastFillNotice) < 30
        }
        return false
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        monitor.pathUpdateHandler = { [weak self] path in
            if path.status == .satisfied {
                Task { @MainActor [weak self] in
                    await self?.backfillPendingCatches()
                }
            }
        }
        monitor.start(queue: .global(qos: .utility))
    }

    func backfillPendingCatches(context: ModelContext? = nil) async {
        let modelContext: ModelContext
        if let context {
            modelContext = context
        } else {
            guard let container = try? ModelContainer(for: Catch.self, Spot.self, Species.self) else { return }
            modelContext = ModelContext(container)
        }

        let descriptor = FetchDescriptor<Catch>(predicate: #Predicate { !$0.isWeatherFilled && $0.deletedAt == nil })
        guard let pending = try? modelContext.fetch(descriptor), !pending.isEmpty else { return }

        var restored = 0
        for catchItem in pending.prefix(20) {
            guard let latitude = catchItem.latitude, let longitude = catchItem.longitude else { continue }
            let location = CLLocation(latitude: latitude, longitude: longitude)
            guard let snapshot = await WeatherProvider.shared.historicalSnapshot(for: location, date: catchItem.date) else { continue }
            apply(snapshot: snapshot, to: catchItem)
            restored += 1
        }

        if restored > 0 {
            try? modelContext.save()
            lastFillNotice = .now
        }
    }

    private func apply(snapshot: WeatherSnapshot, to catchItem: Catch) {
        catchItem.temperature = snapshot.temperature
        catchItem.pressure = snapshot.pressure
        catchItem.pressureTrend = snapshot.pressureTrend
        catchItem.windSpeed = snapshot.windSpeed
        catchItem.windDirection = snapshot.windDirection
        catchItem.cloudCover = snapshot.cloudCover
        catchItem.humidity = snapshot.humidity
        catchItem.weatherCondition = snapshot.conditionCode
        let phase = MoonPhaseCalculator.phase(for: catchItem.date)
        catchItem.moonPhase = phase
        catchItem.moonPhaseName = MoonPhaseCalculator.name(for: phase)
        catchItem.isWeatherFilled = true
    }
}
