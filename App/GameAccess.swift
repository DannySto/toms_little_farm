import Observation
import StoreKit
import UIKit

@MainActor @Observable
final class GameAccess {
    enum Game {
        case western(Activity)
        case eastern(EastGame)
    }

    enum Status {
        case pending, noPurchase, unavailable, failed
    }

    static let productID = "nl.tomslittlefarm.app.allgames"

    private(set) var hasFullAccess = false
    private(set) var product: Product?
    private(set) var busy = false
    private(set) var status: Status?

    func allows(_ game: Game) -> Bool {
        if case .western(.apples) = game { return true }
        return hasFullAccess
    }

    func observeTransactions() async {
        for await result in Transaction.updates {
            guard case .verified(let transaction) = result,
                  transaction.productID == Self.productID else { continue }
            await refresh()
            await transaction.finish()
        }
    }

    func refresh() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID,
               transaction.productType == .nonConsumable,
               transaction.revocationDate == nil {
                hasFullAccess = true
                status = nil
                return
            }
        }
        hasFullAccess = false
    }

    func loadProduct() async {
        guard product == nil, !hasFullAccess, !busy else { return }
        busy = true
        defer { busy = false }
        do {
            product = try await Product.products(for: [Self.productID]).first { $0.type == .nonConsumable }
            status = product == nil ? .unavailable : nil
        } catch {
            if !Task.isCancelled { status = .unavailable }
        }
    }

    func purchase(in scene: UIWindowScene? = nil) async {
        guard let product, !hasFullAccess, !busy else { return }
        busy = true
        status = nil
        defer { busy = false }
        do {
            let result: Product.PurchaseResult
            if let scene {
                result = try await product.purchase(confirmIn: scene)
            } else {
                result = try await product.purchase()
            }
            switch result {
            case .success(.verified(let transaction)):
                await refresh()
                await transaction.finish()
            case .success(.unverified):
                status = .failed
            case .pending:
                status = .pending
            case .userCancelled:
                break
            @unknown default:
                status = .failed
            }
        } catch {
            status = .failed
        }
    }

    func restore() async {
        guard !busy else { return }
        busy = true
        status = nil
        defer { busy = false }
        do {
            try await AppStore.sync()
            await refresh()
            if !hasFullAccess { status = .noPurchase }
        } catch {
            status = .failed
        }
    }
}
