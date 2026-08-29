import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Catch> { catchItem in catchItem.deletedAt == nil }, sort: \Catch.date)
    private var catches: [Catch]
    @Query(filter: #Predicate<Catch> { catchItem in catchItem.deletedAt != nil })
    private var trashedCatches: [Catch]
    @StateObject private var purchaseManager = PurchaseManager.shared
    @AppStorage("useMetric") private var useMetric = false
    @State private var showPaywall = false

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            Form {
                proSection
                unitsSection
                dataSection
                supportSection
                legalSection
                aboutSection
            }
            .navigationTitle("More")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
        .preferredColorScheme(.dark)
    }

    private var proSection: some View {
        Section {
            if purchaseManager.isPro {
                Label("CatchKeeper Pro Active", systemImage: "crown.fill")
                    .foregroundStyle(Theme.gold)
            } else {
                Button {
                    showPaywall = true
                } label: {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(Theme.gold)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Upgrade to Pro")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text("Unlimited catches, advanced stats, export — $4.99 once")
                                .font(.caption)
                                .foregroundStyle(Theme.textTertiary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
                .accessibilityLabel("Upgrade to CatchKeeper Pro")
            }
            Button {
                Task { await purchaseManager.restorePurchases() }
            } label: {
                Text("Restore Purchase")
            }
        } header: {
            Text("CatchKeeper Pro")
        } footer: {
            Text("One-time purchase. No subscription. Ever.")
        }
    }

    private var unitsSection: some View {
        Section {
            Picker("Units", selection: $useMetric) {
                Text("Imperial (lbs / in)").tag(false)
                Text("Metric (kg / cm)").tag(true)
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } header: {
            Text("Units")
        }
    }

    private var dataSection: some View {
        Section {
            NavigationLink {
                TrashView()
            } label: {
                Label("Trash (\(trashedCatches.count))", systemImage: "trash")
            }
            NavigationLink {
                ExportView()
            } label: {
                Label("Export CSV / GPX", systemImage: "square.and.arrow.up.on.square")
            }
        } header: {
            Text("My Data")
        } footer: {
            Text("All data is stored locally on this device. Nothing is ever uploaded.")
        }
    }

    private var supportSection: some View {
        Section {
            NavigationLink {
                ContactSupportView()
            } label: {
                Label("Contact Support", systemImage: "envelope")
            }
        } header: {
            Text("Support")
        }
    }

    private var legalSection: some View {
        Section {
            Link(destination: URL(string: "https://asunnyboy861.github.io/CatchKeeper/privacy.html")!) {
                Label("Privacy Policy", systemImage: "hand.raised")
            }
            Link(destination: URL(string: "https://asunnyboy861.github.io/CatchKeeper/terms.html")!) {
                Label("Terms of Use", systemImage: "doc.text")
            }
            Link(destination: URL(string: "https://asunnyboy861.github.io/CatchKeeper/support.html")!) {
                Label("Support Page", systemImage: "questionmark.circle")
            }
        } header: {
            Text("Legal")
        }
    }

    private var aboutSection: some View {
        Section {
            LabeledContent("Total Catches", value: "\(catches.count)")
        } header: {
            Text("About")
        } footer: {
            Text("CatchKeeper — Private Fishing Journal\n\(appVersion)\nCatch it. Keep it. Forever.")
        }
    }
}
