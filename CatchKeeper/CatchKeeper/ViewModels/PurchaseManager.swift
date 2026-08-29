import Combine
import Foundation
import StoreKit

@MainActor
final class PurchaseManager: ObservableObject {
    static let shared = PurchaseManager()

    static let freeTierLimit = 3

    @Published var isPro: Bool = false
    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var loadError: String?

    private let proId = "catchkeeper.pro.lifetime"
    private var transactionListener: Task<Void, Never>?

    private init() {
        transactionListener = listenForTransactions()
        Task {
            await loadProducts()
            await checkPurchased()
        }
    }

    var proProduct: Product? {
        products.first { $0.id == proId }
    }

    func loadProducts() async {
        isLoading = true
        do {
            products = try await Product.products(for: [proId])
            loadError = products.isEmpty ? "Purchase options are unavailable right now." : nil
        } catch {
            loadError = "Unable to load purchase options."
        }
        isLoading = false
    }

    func purchase(_ product: Product) async -> Bool {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await checkPurchased()
                    await transaction.finish()
                    HapticManager.shared.celebrate()
                    return true
                }
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            loadError = "Purchase failed. Please try again."
        }
        return false
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await checkPurchased()
        } catch {
            loadError = "Restore failed. Please try again."
        }
    }

    func canLogMoreCatches(currentCount: Int) -> Bool {
        isPro || currentCount < Self.freeTierLimit
    }

    private func checkPurchased() async {
        guard let result = await Transaction.currentEntitlement(for: proId) else {
            isPro = false
            return
        }
        if case .verified(let transaction) = result {
            isPro = transaction.revocationDate == nil
        } else {
            isPro = false
        }
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    Task { @MainActor [weak self] in
                        await self?.checkPurchased()
                    }
                }
            }
        }
    }

    deinit {
        transactionListener?.cancel()
    }
}
