import SwiftData
import SwiftUI

struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Catch> { catchItem in catchItem.deletedAt == nil }, sort: \Catch.date, order: .reverse)
    private var catches: [Catch]
    @StateObject private var purchaseManager = PurchaseManager.shared
    @State private var recorder = CatchRecorder()
    @State private var selectedTab = 0
    @State private var showLogCatch = false
    @State private var showPaywall = false
    @State private var showWelcome = true
    @AppStorage("hasOnboarded") private var hasOnboarded = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                TimelineView(onLogCatch: handleLogCatchTapped)
                    .tabItem { Label("Timeline", systemImage: "calendar") }
                    .tag(0)
                SpotMapView()
                    .tabItem { Label("Map", systemImage: "map.fill") }
                    .tag(1)
                StatsView()
                    .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
                    .tag(2)
                SettingsView()
                    .tabItem { Label("More", systemImage: "gearshape.fill") }
                    .tag(3)
            }

            logButton
                .padding(.bottom, 72)
        }
        .fullScreenCover(isPresented: $showLogCatch, onDismiss: { recorder.reset() }) {
            LogCatchView(recorder: recorder)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .fullScreenCover(isPresented: $showWelcome) {
            WelcomeView {
                hasOnboarded = true
                showWelcome = false
            }
        }
        .onAppear {
            showWelcome = !hasOnboarded
            Species.seedIfNeeded(context: modelContext)
            WeatherBackfillService.shared.start()
            purgeExpiredTrash()
        }
        .onChange(of: hasOnboarded) { _, newValue in
            showWelcome = !newValue
        }
    }

    private var logButton: some View {
        Button(action: handleLogCatchTapped) {
            HStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                Text("Log Catch")
                    .font(.headline)
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(Theme.gold, in: Capsule())
            .shadow(color: .black.opacity(0.4), radius: 8, y: 4)
        }
        .accessibilityLabel("Log a new catch")
    }

    private func handleLogCatchTapped() {
        HapticManager.shared.tap(.light)
        if purchaseManager.canLogMoreCatches(currentCount: catches.count) {
            showLogCatch = true
        } else {
            showPaywall = true
        }
    }

    private func purgeExpiredTrash() {
        let cutoff = Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .now
        let allCatches = (try? modelContext.fetch(FetchDescriptor<Catch>())) ?? []
        let expired = allCatches.filter { catchItem in
            if let deletedAt = catchItem.deletedAt {
                return deletedAt < cutoff
            }
            return false
        }
        for item in expired {
            modelContext.delete(item)
        }
        if !expired.isEmpty {
            try? modelContext.save()
        }
    }
}
