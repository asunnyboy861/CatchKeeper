import MapKit
import SwiftData
import SwiftUI

struct CatchDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let catchItem: Catch

    @AppStorage("useMetric") private var useMetric = false
    @State private var showShare = false
    @State private var showDeleteConfirm = false
    @State private var editNotes = ""
    @State private var editBait = ""
    @State private var editSpotName = ""
    @State private var isEditing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let photoData = catchItem.photoData, let image = UIImage(data: photoData) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .clipShape(Theme.cardShape)
                            .accessibilityLabel("Catch photo")
                    }

                    headerCard
                    weatherCard
                    detailCard
                }
                .padding(16)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.background)
            .navigationTitle(catchItem.speciesName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            isEditing = true
                            editNotes = catchItem.notes ?? ""
                            editBait = catchItem.bait ?? ""
                            editSpotName = catchItem.spotName ?? ""
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("Catch options")
                }
            }
            .sheet(isPresented: $showShare) {
                ShareCardView(catchItem: catchItem)
            }
            .alert("Move to Trash?", isPresented: $showDeleteConfirm) {
                Button("Delete", role: .destructive) {
                    catchItem.deletedAt = .now
                    try? modelContext.save()
                    HapticManager.shared.warning()
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("You can restore it from the Trash within 30 days.")
            }
            .sheet(isPresented: $isEditing) {
                editSheet
            }
        }
        .preferredColorScheme(.dark)
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(catchItem.speciesEmoji)
                    .font(.system(size: 48))
                VStack(alignment: .leading) {
                    Text(catchItem.speciesName)
                        .font(.title2.bold())
                    Text(catchItem.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(Theme.textTertiary)
                }
                Spacer()
                Text(UnitFormatter.weight(catchItem.weight, useMetric: useMetric))
                    .font(.title.bold())
                    .foregroundStyle(Theme.gold)
            }
            if catchItem.isPersonalBest {
                Label("Personal Best", systemImage: "trophy.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.black)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Theme.gold, in: Capsule())
            }
            if catchItem.isReleased {
                Label("Caught & Released", systemImage: "arrow.uturn.backward.circle")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .catchCard()
    }

    private var weatherCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Conditions")
                .font(.headline)
            if catchItem.isWeatherFilled {
                HStack(spacing: 16) {
                    conditionItem(icon: "thermometer.medium", value: UnitFormatter.temperature(catchItem.temperature))
                    conditionItem(icon: "gauge.with.needle", value: UnitFormatter.pressure(catchItem.pressure))
                    conditionItem(icon: "wind", value: catchItem.windSpeed.map { String(format: "%.0f mph", $0) })
                    conditionItem(icon: "humidity.fill", value: catchItem.humidity.map { String(format: "%.0f%%", $0 * 100) })
                }
                HStack(spacing: 16) {
                    conditionItem(icon: "moon.fill", value: catchItem.moonPhaseName)
                    conditionItem(icon: "cloud.fill", value: catchItem.cloudCover.map { String(format: "%.0f%% clouds", $0 * 100) })
                }
            } else {
                Label("Weather pending — will be restored automatically when you're back online.", systemImage: "wifi.slash")
                    .font(.caption)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .catchCard()
    }

    private func conditionItem(icon: String, value: String?) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(Theme.ocean)
            Text(value ?? "—")
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var detailCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Details")
                .font(.headline)
            detailRow("Length", UnitFormatter.length(catchItem.length, useMetric: useMetric))
            detailRow("Bait", catchItem.bait)
            detailRow("Lure", catchItem.lure)
            detailRow("Spot", catchItem.spotName)
            if let latitude = catchItem.latitude, let longitude = catchItem.longitude {
                HStack {
                    Text("Coordinates")
                        .foregroundStyle(Theme.textTertiary)
                    Spacer()
                    Text(String(format: "%.4f, %.4f", latitude, longitude))
                        .font(.caption.monospaced())
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            detailRow("Notes", catchItem.notes)

            Button {
                showShare = true
            } label: {
                Label("Share Card", systemImage: "square.and.arrow.up")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.gold, in: Capsule())
            }
            .padding(.top, 6)
            .accessibilityLabel("Share location-safe catch card")
        }
        .catchCard()
    }

    private func detailRow(_ title: String, _ value: String?) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .foregroundStyle(Theme.textTertiary)
            Spacer()
            Text(value?.isEmpty == true ? "—" : (value ?? "—"))
                .font(.callout)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.trailing)
        }
    }

    private var editSheet: some View {
        NavigationStack {
            Form {
                TextField("Spot name", text: $editSpotName)
                TextField("Bait", text: $editBait)
                TextField("Notes", text: $editNotes, axis: .vertical)
            }
            .navigationTitle("Edit Catch")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isEditing = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        catchItem.notes = editNotes.isEmpty ? nil : editNotes
                        catchItem.bait = editBait.isEmpty ? nil : editBait
                        catchItem.spotName = editSpotName.isEmpty ? nil : editSpotName
                        try? modelContext.save()
                        isEditing = false
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
