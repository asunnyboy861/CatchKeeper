import Charts
import SwiftData
import SwiftUI

struct StatsView: View {
    @Query(filter: #Predicate<Catch> { catchItem in catchItem.deletedAt == nil }, sort: \Catch.date)
    private var catches: [Catch]
    @StateObject private var purchaseManager = PurchaseManager.shared
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Group {
                if catches.isEmpty {
                    emptyState
                } else {
                    statsContent
                }
            }
            .navigationTitle("Stats")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 56))
                .foregroundStyle(Theme.ocean)
            Text("No stats yet")
                .font(.title3.bold())
            Text("Log your first catch to start\nbuilding your achievement board.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var statsContent: some View {
        ScrollView {
            VStack(spacing: 16) {
                summaryRow
                personalBestsCard
                monthlyChartCard
                speciesCard
                pressureCard
                moonCard
            }
            .padding(16)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 120)
        }
    }

    private var summaryRow: some View {
        HStack(spacing: 12) {
            summaryItem(value: "\(catches.count)", label: "Total Catches")
            summaryItem(value: "\(speciesCount)", label: "Species")
            summaryItem(value: bestOverallWeight, label: "Best Catch")
        }
    }

    private var speciesCount: Int {
        Set(catches.map(\.speciesName)).count
    }

    private var bestOverallWeight: String {
        guard let best = catches.compactMap(\.weight).max() else { return "—" }
        return String(format: "%.1f lb", best)
    }

    private func summaryItem(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(Theme.gold)
            Text(label)
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .catchCard()
        .accessibilityElement(children: .combine)
    }

    private var personalBestsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Personal Bests", systemImage: "trophy.fill")
                .font(.headline)
                .foregroundStyle(Theme.gold)
            let bests = personalBests
            if bests.isEmpty {
                Text("Add weights to your catches to track personal bests.")
                    .font(.caption)
                    .foregroundStyle(Theme.textTertiary)
            }
            ForEach(bests, id: \.species) { entry in
                HStack {
                    Text(entry.species)
                    Spacer()
                    Text(String(format: "%.1f lbs", entry.weight))
                        .foregroundStyle(Theme.gold)
                }
                .font(.callout)
            }
        }
        .catchCard()
    }

    private var personalBests: [(species: String, weight: Double)] {
        var bests: [String: Double] = [:]
        for catchItem in catches {
            guard let weight = catchItem.weight else { continue }
            if let current = bests[catchItem.speciesName] {
                if weight > current { bests[catchItem.speciesName] = weight }
            } else {
                bests[catchItem.speciesName] = weight
            }
        }
        return bests.map { (species: $0.key, weight: $0.value) }
            .sorted { $0.weight > $1.weight }
    }

    private var monthlyChartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Catches by Month", systemImage: "chart.bar.fill")
                .font(.headline)
            Chart(monthlyCounts, id: \.month) { entry in
                BarMark(
                    x: .value("Month", entry.month, unit: .month),
                    y: .value("Catches", entry.count)
                )
                .foregroundStyle(Theme.ocean.gradient)
                .cornerRadius(4)
            }
            .frame(height: 180)
        }
        .catchCard()
    }

    private var monthlyCounts: [(month: Date, count: Int)] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: catches) { catchItem -> Date in
            calendar.date(from: calendar.dateComponents([.year, .month], from: catchItem.date)) ?? catchItem.date
        }
        return grouped.map { (month: $0.key, count: $0.value.count) }
            .sorted { $0.month < $1.month }
            .suffix(12)
    }

    private var speciesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Top Species", systemImage: "fish.fill")
                .font(.headline)
            Chart(topSpecies, id: \.name) { entry in
                SectorMark(
                    angle: .value("Catches", entry.count),
                    innerRadius: .ratio(0.55),
                    angularInset: 1.5
                )
                .foregroundStyle(by: .value("Species", entry.name))
                .cornerRadius(4)
            }
            .frame(height: 180)
            LegendRow(items: topSpecies.map { ($0.name, $0.count) })
        }
        .catchCard()
    }

    private var topSpecies: [(name: String, count: Int)] {
        let grouped = Dictionary(grouping: catches, by: \.speciesName)
        return grouped.map { (name: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
            .prefix(5)
            .map { $0 }
    }

    private var pressureCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Pressure Trend", systemImage: "gauge.with.needle")
                .font(.headline)
            if purchaseManager.isPro {
                Chart(recentPressures, id: \.date) { entry in
                    LineMark(
                        x: .value("Time", entry.date),
                        y: .value("Pressure", entry.pressure)
                    )
                    .foregroundStyle(Theme.gold)
                    .interpolationMethod(.catmullRom)
                }
                .chartYAxis {
                    AxisMarks(position: .trailing)
                }
                .frame(height: 160)
                if let latest = recentPressures.last {
                    let rating = PressureTrendAnalyzer.activityRating(for: latest.pressureTrend ?? nil)
                    Text("Current: \(latest.pressure, specifier: "%.0f") hPa — \(rating.label) \(rating.stars)")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            } else {
                lockedOverlay(text: "Pressure trend is a Pro feature")
            }
        }
        .catchCard()
    }

    private var recentPressures: [(date: Date, pressure: Double, pressureTrend: String?)] {
        catches.compactMap { catchItem in
            guard let pressure = catchItem.pressure else { return nil }
            return (date: catchItem.date, pressure: pressure, pressureTrend: catchItem.pressureTrend)
        }
        .suffix(20)
    }

    private var moonCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Moon & Feeding Windows", systemImage: "moon.fill")
                .font(.headline)
            if purchaseManager.isPro {
                let phase = MoonPhaseCalculator.phase()
                HStack(spacing: 16) {
                    Image(systemName: MoonPhaseCalculator.icon(for: phase))
                        .font(.system(size: 44))
                        .foregroundStyle(Theme.gold)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(MoonPhaseCalculator.name(for: phase))
                            .font(.callout.bold())
                        Text("Feeding intensity: " + String(repeating: "⭐", count: MoonPhaseCalculator.feedingIntensity(for: phase)))
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                        if let window = SolunarCalculator.nextFeedingWindow() {
                            Text("Next \(window.major ? "major" : "minor") window: \(window.start.formatted(date: .omitted, time: .shortened))")
                                .font(.caption)
                                .foregroundStyle(Theme.textTertiary)
                        }
                    }
                    Spacer()
                }
            } else {
                lockedOverlay(text: "Moon phase & solunar windows are Pro features")
            }
        }
        .catchCard()
    }

    private func lockedOverlay(text: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "lock.fill")
                .font(.title2)
                .foregroundStyle(Theme.gold)
            Text(text)
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            Button("Unlock with Pro") {
                showPaywall = true
            }
            .font(.caption.bold())
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }
}

struct LegendRow: View {
    let items: [(String, Int)]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(items, id: \.0) { name, count in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Theme.ocean)
                            .frame(width: 8, height: 8)
                        Text("\(name) (\(count))")
                            .font(.caption2)
                    }
                    .foregroundStyle(Theme.textSecondary)
                }
            }
        }
    }
}
