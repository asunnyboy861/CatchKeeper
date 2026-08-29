import StoreKit
import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var purchaseManager = PurchaseManager.shared
    @State private var isPurchasing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header
                    featureList
                    purchaseSection
                    legalLinks
                }
                .padding(20)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Maybe Later") { dismiss() }
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.system(size: 48))
                .foregroundStyle(Theme.gold)
            Text("Unlock CatchKeeper Pro")
                .font(.title.bold())
            Text("You've logged your 3 free catches.\nUnlock everything with one simple purchase.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 20)
    }

    private var featureList: some View {
        VStack(alignment: .leading, spacing: 14) {
            featureRow("fish.fill", "Unlimited catches — forever")
            featureRow("chart.xyaxis.line", "Advanced stats: pressure, moon, solunar")
            featureRow("square.and.arrow.up", "Leak-proof share cards")
            featureRow("doc.badge.arrow.up", "CSV & GPX export")
            featureRow("flame.fill", "Hot spot auto-detection")
            featureRow("wifi", "Offline weather backfill")
            featureRow("trash", "Trash with 30-day restore")
            featureRow("sparkles", "All future updates included")
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: Theme.cardShape)
    }

    private func featureRow(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.gold)
                .frame(width: 24)
            Text(text)
                .font(.callout)
        }
        .accessibilityElement(children: .combine)
    }

    private var purchaseSection: some View {
        VStack(spacing: 14) {
            if let product = purchaseManager.proProduct {
                Button {
                    isPurchasing = true
                    Task {
                        _ = await purchaseManager.purchase(product)
                        isPurchasing = false
                        if purchaseManager.isPro {
                            dismiss()
                        }
                    }
                } label: {
                    VStack(spacing: 4) {
                        if isPurchasing {
                            ProgressView()
                                .tint(.black)
                        } else {
                            Text("Unlock CatchKeeper Pro")
                                .font(.headline)
                            Text("\(product.displayPrice) — One-time. No subscription. Ever.")
                                .font(.caption)
                        }
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Theme.gold, in: Capsule())
                }
                .accessibilityLabel("Purchase CatchKeeper Pro for \(product.displayPrice)")
            } else {
                VStack(spacing: 10) {
                    Text(purchaseManager.loadError ?? "Loading purchase options…")
                        .font(.caption)
                        .foregroundStyle(Theme.textTertiary)
                    if purchaseManager.isLoading {
                        ProgressView()
                    } else {
                        Button("Try Again") {
                            Task { await purchaseManager.loadProducts() }
                        }
                        .font(.caption.bold())
                    }
                }
                .padding()
            }

            Button("Restore Purchase") {
                Task { await purchaseManager.restorePurchases() }
            }
            .font(.caption)

            Text("Pay once, own it forever. That's the CatchKeeper promise.")
                .font(.caption2)
                .foregroundStyle(Theme.textTertiary)
        }
    }

    private var legalLinks: some View {
        HStack(spacing: 20) {
            Link("Privacy Policy", destination: URL(string: "https://asunnyboy861.github.io/CatchKeeper/privacy.html")!)
            Link("Terms of Use", destination: URL(string: "https://asunnyboy861.github.io/CatchKeeper/terms.html")!)
            Link("Support", destination: URL(string: "https://asunnyboy861.github.io/CatchKeeper/support.html")!)
        }
        .font(.caption2)
        .foregroundStyle(Theme.ocean)
        .padding(.bottom, 12)
    }
}
