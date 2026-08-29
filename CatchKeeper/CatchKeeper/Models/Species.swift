import Foundation
import SwiftData

@Model
final class Species {
    @Attribute(.unique) var id: UUID
    var name: String
    var emoji: String
    var scientificName: String
    var isFreshwater: Bool
    var personalBestWeight: Double?
    var personalBestDate: Date?
    var totalCaught: Int

    init(name: String, emoji: String, scientificName: String = "", isFreshwater: Bool = true) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.scientificName = scientificName
        self.isFreshwater = isFreshwater
        self.totalCaught = 0
    }

    static let seedData: [(name: String, emoji: String, scientific: String, freshwater: Bool)] = [
        ("Largemouth Bass", "🐟", "Micropterus salmoides", true),
        ("Smallmouth Bass", "🐟", "Micropterus dolomieu", true),
        ("Rainbow Trout", "🐟", "Oncorhynchus mykiss", true),
        ("Brook Trout", "🐟", "Salvelinus fontinalis", true),
        ("Brown Trout", "🐟", "Salmo trutta", true),
        ("Northern Pike", "🐟", "Esox lucius", true),
        ("Walleye", "🐟", "Sander vitreus", true),
        ("Channel Catfish", "🐟", "Ictalurus punctatus", true),
        ("Bluegill", "🐟", "Lepomis macrochirus", true),
        ("Crappie", "🐟", "Pomoxis", true),
        ("Yellow Perch", "🐟", "Perca flavescens", true),
        ("Striped Bass", "🐟", "Morone saxatilis", false),
        ("Salmon", "🐟", "Salmo salar", false),
        ("Carp", "🐟", "Cyprinus carpio", true),
        ("Muskellunge", "🐟", "Esox masquinongy", true),
        ("Snook", "🐟", "Centropomus undecimalis", false),
        ("Redfish", "🐟", "Sciaenops ocellatus", false),
        ("Tarpon", "🐟", "Megalops atlanticus", false),
        ("Snapper", "🐟", "Lutjanus", false),
        ("Flounder", "🐟", "Paralichthys", false),
        ("Mahi-Mahi", "🐟", "Coryphaena hippurus", false),
        ("Tuna", "🐟", "Thunnus", false),
        ("Shark", "🦈", "Selachii", false),
        ("Other", "🐠", "", true)
    ]

    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<Species>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }
        for item in seedData {
            context.insert(Species(name: item.name, emoji: item.emoji, scientificName: item.scientific, isFreshwater: item.freshwater))
        }
        try? context.save()
    }
}
