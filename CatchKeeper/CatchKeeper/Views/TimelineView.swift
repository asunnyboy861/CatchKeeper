import SwiftData
import SwiftUI

struct TimelineView: View {
    let onLogCatch: () -> Void

    @Query(filter: #Predicate<Catch> { catchItem in catchItem.deletedAt == nil }, sort: \Catch.date, order: .reverse)
    private var catches: [Catch]
    @AppStorage("useMetric") private var useMetric = false
    @State private var searchText = ""
    @State private var selectedCatch: Catch?

    private var filteredCatches: [Catch] {
        guard !searchText.isEmpty else { return catches }
        let query = searchText.lowercased()
        return catches.filter { catchItem in
            catchItem.speciesName.lowercased().contains(query)
                || (catchItem.spotName?.lowercased().contains(query) ?? false)
                || (catchItem.bait?.lowercased().contains(query) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if catches.isEmpty {
                    emptyState
                } else {
                    catchList
                }
            }
            .navigationTitle("CatchKeeper")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("📅 Today")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .searchable(text: $searchText, prompt: "Search species, spot, bait")
            .sheet(item: $selectedCatch) { catchItem in
                CatchDetailView(catchItem: catchItem)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("📭")
                .font(.system(size: 72))
            Text("No catches yet")
                .font(.title2.bold())
            Text("Tap below to log your first")
                .foregroundStyle(Theme.textSecondary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var catchList: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                if filteredCatches.isEmpty {
                    Text("No matches for “\(searchText)”")
                        .foregroundStyle(Theme.textTertiary)
                        .padding(.top, 40)
                }
                ForEach(filteredCatches) { catchItem in
                    Button {
                        HapticManager.shared.tap(.light)
                        selectedCatch = catchItem
                    } label: {
                        CatchCardView(catchItem: catchItem, useMetric: useMetric)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Catch: \(catchItem.speciesName)")
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 120)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
    }
}

struct CatchCardView: View {
    let catchItem: Catch
    let useMetric: Bool

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter
    }()

    private func relativeDate(_ date: Date) -> String {
        Self.relativeFormatter.localizedString(for: date, relativeTo: .now)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Text(catchItem.speciesEmoji)
                    .font(.system(size: 40))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(catchItem.speciesName)
                            .font(.headline)
                        if catchItem.isPersonalBest {
                            Text("🏆 PB")
                                .font(.caption2.bold())
                                .foregroundStyle(.black)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Theme.gold, in: Capsule())
                        }
                    }
                    Text(relativeDate(catchItem.date))
                        .font(.caption)
                        .foregroundStyle(Theme.textTertiary)
                }
                Spacer()
                Text(UnitFormatter.weight(catchItem.weight, useMetric: useMetric))
                    .font(.title3.bold())
                    .foregroundStyle(Theme.gold)
            }

            HStack(spacing: 14) {
                if let spotName = catchItem.spotName {
                    Label(spotName, systemImage: "location.fill")
                }
                if let temp = catchItem.temperature {
                    Label(UnitFormatter.temperature(temp), systemImage: "cloud.sun.fill")
                }
                if let pressure = catchItem.pressure {
                    Label(UnitFormatter.pressure(pressure), systemImage: "gauge.with.needle")
                }
                if let moon = catchItem.moonPhaseName {
                    Label(moon, systemImage: "moon.fill")
                }
                if catchItem.isReleased {
                    Text("Released")
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Theme.surface, in: Capsule())
                }
            }
            .font(.caption)
            .foregroundStyle(Theme.textSecondary)
            .lineLimit(1)

            if let photoData = catchItem.photoData, let image = UIImage(data: photoData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .accessibilityLabel("Catch photo")
            }
        }
        .catchCard()
    }
}
