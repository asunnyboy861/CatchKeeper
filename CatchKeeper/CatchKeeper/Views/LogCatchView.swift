import PhotosUI
import SwiftData
import SwiftUI

struct LogCatchView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    var recorder: CatchRecorder

    @Query(sort: [SortDescriptor(\Species.totalCaught, order: .reverse), SortDescriptor(\Species.name)])
    private var speciesList: [Species]

    @AppStorage("useMetric") private var useMetric = false
    @State private var selectedSpecies: Species?
    @State private var weight: Double = 0
    @State private var lengthText = ""
    @State private var bait = ""
    @State private var lure = ""
    @State private var notes = ""
    @State private var spotName = ""
    @State private var isReleased = false
    @State private var photoItem: PhotosPickerItem?
    @State private var photoImage: UIImage?
    @State private var savedResult: SaveResult?
    @State private var showCelebration = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                if let result = savedResult {
                    savedView(result)
                } else {
                    recordingForm
                }

                if showCelebration {
                    PersonalBestCelebrationView(
                        speciesName: savedResult?.catchRecord.speciesName ?? "",
                        weight: savedResult?.catchRecord.weight,
                        previousBest: savedResult?.previousBest
                    ) {
                        withAnimation { showCelebration = false }
                    }
                    .zIndex(2)
                }
            }
            .navigationTitle("Log Catch")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .task {
            guard !recorder.isRecording else { return }
            await recorder.startRecording()
        }
    }

    private var recordingForm: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                statusStrip
                speciesSection
                weightSection
                optionalSection
                saveButton
            }
            .padding(16)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var statusStrip: some View {
        HStack(spacing: 16) {
            Label(recorder.currentLocation != nil ? "Location saved" : "No location", systemImage: "location.fill")
            Spacer()
            if let weather = recorder.currentWeather {
                Label("\(String(format: "%.0f°F", weather.temperature))", systemImage: "cloud.sun.fill")
            } else if recorder.isWeatherPending {
                Label("Weather pending", systemImage: "wifi.slash")
            }
        }
        .font(.caption)
        .foregroundStyle(Theme.textSecondary)
        .accessibilityElement(children: .combine)
    }

    private var speciesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What did you catch?")
                .font(.headline)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                ForEach(speciesList) { species in
                    speciesTile(species)
                }
            }
        }
    }

    private func speciesTile(_ species: Species) -> some View {
        let isSelected = selectedSpecies?.id == species.id
        return Button {
            HapticManager.shared.tap(.medium)
            selectedSpecies = species
        } label: {
            VStack(spacing: 4) {
                Text(species.emoji)
                    .font(.system(size: 34))
                Text(species.name)
                    .font(.caption2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption2)
                        .foregroundStyle(Theme.gold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                isSelected ? Theme.card.opacity(0.9) : Theme.surface,
                in: Theme.cardShape
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? Theme.gold : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Species: \(species.name)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var weightSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How big?")
                .font(.headline)
            Text(displayWeight)
                .font(.system(size: 44, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.gold)
                .frame(maxWidth: .infinity)
            Slider(value: $weight, in: 0...30, step: 0.1) { editing in
                if !editing { HapticManager.shared.tap(.light) }
            }
            .onChange(of: weight) { _, _ in
                HapticManager.shared.selectionTick()
            }
            .tint(Theme.gold)
            HStack {
                Text(useMetric ? "0 kg" : "0 lb")
                Spacer()
                Picker("Units", selection: $useMetric) {
                    Text("lbs").tag(false)
                    Text("kg").tag(true)
                }
                .pickerStyle(.segmented)
                .frame(width: 120)
                Spacer()
                Text(useMetric ? "14 kg" : "30 lb")
            }
            .font(.caption)
            .foregroundStyle(Theme.textTertiary)
        }
        .catchCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Weight: \(displayWeight)")
    }

    private var displayWeight: String {
        if weight == 0 { return useMetric ? "0 kg" : "0 lb" }
        return useMetric ? String(format: "%.1f kg", weight * 0.453592) : String(format: "%.1f lbs", weight)
    }

    private var optionalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Details (optional)")
                .font(.headline)

            HStack(spacing: 12) {
                Image(systemName: "camera.fill")
                    .foregroundStyle(Theme.gold)
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Text(photoImage == nil ? "Add Photo" : "Change Photo")
                }
                Spacer()
                if photoImage != nil {
                    Image(uiImage: photoImage!)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .accessibilityElement(children: .combine)

            Toggle("Catch & Release", isOn: $isReleased)
                .tint(Theme.ocean)

            LabeledRow(title: "Length", placeholder: useMetric ? "cm" : "in", text: $lengthText)
            LabeledRow(title: "Bait", placeholder: "e.g. Nightcrawler", text: $bait)
            LabeledRow(title: "Lure", placeholder: "e.g. Spinner", text: $lure)
            LabeledRow(title: "Spot Name", placeholder: recorder.currentLocation == nil ? "Hidden Lake" : "Auto", text: $spotName)

            VStack(alignment: .leading, spacing: 4) {
                Text("Notes")
                    .font(.caption)
                    .foregroundStyle(Theme.textTertiary)
                TextField("Anything memorable?", text: $notes, axis: .vertical)
                    .lineLimit(2...4)
                    .textFieldStyle(.roundedBorder)
            }
        }
        .catchCard()
    }

    private var saveButton: some View {
        Button(action: save) {
            Text("Save Catch")
                .font(.headline)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Theme.success, in: Capsule())
        }
        .disabled(selectedSpecies == nil)
        .opacity(selectedSpecies == nil ? 0.5 : 1)
        .accessibilityLabel("Save catch")
    }

    private func save() {
        guard let species = selectedSpecies else { return }
        let parsedLength: Double? = {
            let trimmed = lengthText.trimmingCharacters(in: .whitespaces)
            guard let value = Double(trimmed), value > 0 else { return nil }
            return useMetric ? value / 2.54 : value
        }()
        let parsedWeight: Double? = weight > 0 ? (useMetric ? weight / 0.453592 : weight) : nil

        let result = recorder.saveCatch(
            species: species,
            weight: parsedWeight,
            length: parsedLength,
            bait: bait.isEmpty ? nil : bait,
            lure: lure.isEmpty ? nil : lure,
            notes: notes.isEmpty ? nil : notes,
            isReleased: isReleased,
            photo: photoImage,
            spotName: spotName.isEmpty ? nil : spotName,
            context: modelContext
        )
        savedResult = result
        if result.isPersonalBest {
            showCelebration = true
        }
    }

    private func savedView(_ result: SaveResult) -> some View {
        VStack(spacing: 24) {
            Spacer()
            if !result.isPersonalBest {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(Theme.success)
                Text("Catch Saved!")
                    .font(.largeTitle.bold())
            }
            Spacer()

            VStack(spacing: 14) {
                if photoImage == nil {
                    PhotoCaptureRow(catchRecord: result.catchRecord, onAttached: { image in
                        photoImage = image
                    })
                }
                Button {
                    dismiss()
                } label: {
                    Text("Done")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Theme.gold, in: Capsule())
                }
                .accessibilityLabel("Done")
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
        }
    }
}

struct LabeledRow: View {
    let title: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)
            TextField(placeholder, text: $text)
                .textFieldStyle(.roundedBorder)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
    }
}

struct PhotoCaptureRow: View {
    let catchRecord: Catch
    let onAttached: (UIImage) -> Void
    @State private var photoItem: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $photoItem, matching: .images) {
            HStack {
                Image(systemName: "camera.fill")
                Text("Add Photo")
            }
            .font(.headline)
            .foregroundStyle(Theme.gold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.surface, in: Capsule())
        }
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    let compressed = image.jpegData(compressionQuality: 0.7)
                    catchRecord.photoData = compressed
                    onAttached(image)
                }
            }
        }
        .accessibilityLabel("Add photo to catch")
    }
}

struct PersonalBestCelebrationView: View {
    let speciesName: String
    let weight: Double?
    let previousBest: Double?
    let onDismiss: () -> Void
    @State private var animate = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.75).ignoresSafeArea()
            particles
            VStack(spacing: 18) {
                Text("🎉 ✨ 🎉")
                    .font(.system(size: 44))
                Text("NEW PERSONAL BEST!")
                    .font(.system(.title, design: .rounded, weight: .heavy))
                    .foregroundStyle(Theme.gold)
                Text(speciesName)
                    .font(.title2)
                if let weight {
                    Text(String(format: "%.1f lbs", weight))
                        .font(.system(size: 64, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.gold)
                }
                if let previousBest {
                    Text(String(format: "Previous best: %.1f lbs — beaten!", previousBest))
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
                Button(action: onDismiss) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 14)
                        .background(Theme.gold, in: Capsule())
                }
            }
            .padding(32)
        }
        .onAppear {
            animate = true
        }
    }

    private var particles: some View {
        ForEach(0..<14, id: \.self) { index in
            Circle()
                .fill(Theme.gold.opacity(0.8))
                .frame(width: 10, height: 10)
                .offset(
                    x: animate ? CGFloat(index % 7 - 3) * 90 : 0,
                    y: animate ? CGFloat((index / 7) % 2 == 0 ? -220 : 220) : 0
                )
                .opacity(animate ? 0 : 1)
                .animation(.easeOut(duration: 1.6), value: animate)
        }
    }
}
