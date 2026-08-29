import CoreLocation
import MapKit
import SwiftData
import SwiftUI

struct SpotMapView: View {
    @Query private var spots: [Spot]
    @Query(filter: #Predicate<Catch> { catchItem in catchItem.deletedAt == nil }, sort: \Catch.date, order: .reverse)
    private var catches: [Catch]
    @State private var selectedSpot: Spot?

    var body: some View {
        NavigationStack {
            Group {
                if spots.isEmpty {
                    emptyState
                } else {
                    mapContent
                }
            }
            .navigationTitle("My Spots")
            .sheet(item: $selectedSpot) { spot in
                SpotDetailView(spot: spot, catches: catchesAt(spot))
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "map.fill")
                .font(.system(size: 56))
                .foregroundStyle(Theme.ocean)
            Text("No spots yet")
                .font(.title3.bold())
            Text("Log a catch and your private spot map\nbuilds itself automatically.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var mapContent: some View {
        Map(initialPosition: initialRegion) {
            ForEach(spots) { spot in
                Marker(markerTitle(spot), coordinate: CLLocationCoordinate2D(latitude: spot.latitude, longitude: spot.longitude))
                    .tint(markerColor(spot))
            }
        }
        .overlay(alignment: .bottom) {
            legend
                .padding(.bottom, 96)
        }
    }

    private var initialRegion: MapCameraPosition {
        guard let first = spots.first else {
            return .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 39.8, longitude: -98.6),
                span: MKCoordinateSpan(latitudeDelta: 30, longitudeDelta: 30)
            ))
        }
        return .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: first.latitude, longitude: first.longitude),
            span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
        ))
    }

    private var legend: some View {
        HStack(spacing: 16) {
            legendItem(color: Theme.ocean, label: "Spot")
            legendItem(color: .red, label: "🔥 Hot (3+)")
            legendItem(color: Theme.gold, label: "⭐ PB Spot")
        }
        .font(.caption)
        .foregroundStyle(Theme.textSecondary)
        .catchCard()
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
        }
    }

    private func markerTitle(_ spot: Spot) -> String {
        spot.isHotSpot ? "🔥 \(spot.name)" : spot.name
    }

    private func markerColor(_ spot: Spot) -> Color {
        let spotCatches = catchesAt(spot)
        if spotCatches.contains(where: { $0.isPersonalBest }) {
            return Theme.gold
        }
        return spot.isHotSpot ? .red : Theme.ocean
    }

    private func catchesAt(_ spot: Spot) -> [Catch] {
        let spotLocation = CLLocation(latitude: spot.latitude, longitude: spot.longitude)
        return catches.filter { catchItem in
            guard let latitude = catchItem.latitude, let longitude = catchItem.longitude else { return false }
            let catchLocation = CLLocation(latitude: latitude, longitude: longitude)
            return catchLocation.distance(from: spotLocation) < 100
        }
    }
}

struct SpotDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let spot: Spot
    let catches: [Catch]

    var body: some View {
        NavigationStack {
            List {
                Section("Spot") {
                    LabeledContent("Name", value: spot.name)
                    LabeledContent("Total Catches", value: "\(spot.catchCount)")
                    if spot.isHotSpot {
                        Label("🔥 Hot Spot — 3 or more catches here", systemImage: "flame.fill")
                            .foregroundStyle(.red)
                    }
                    if let lastVisited = spot.lastVisited {
                        LabeledContent("Last Visited", value: lastVisited.formatted(date: .abbreviated, time: .omitted))
                    }
                }
                Section("Catches Here (\(catches.count))") {
                    if catches.isEmpty {
                        Text("No logged catches at this spot yet.")
                            .foregroundStyle(Theme.textTertiary)
                    }
                    ForEach(catches) { catchItem in
                        HStack {
                            Text(catchItem.speciesEmoji)
                            VStack(alignment: .leading) {
                                Text(catchItem.speciesName)
                                Text(catchItem.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            Spacer()
                            if catchItem.isPersonalBest {
                                Text("🏆")
                            }
                            Text(UnitFormatter.weight(catchItem.weight, useMetric: false))
                                .foregroundStyle(Theme.gold)
                        }
                    }
                }
            }
            .navigationTitle("Spot Detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
