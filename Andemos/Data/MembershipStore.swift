//
//  MembershipStore.swift
//  Andemos
//
//  Membership through StoreKit 2: the products and their App Store prices,
//  purchases, restoring, and the plan a person actually has.
//
//  The plan is computed only from verified transactions in
//  `Transaction.currentEntitlements`, never from a stored flag, so there is
//  nothing on the device to tamper with (`MembershipPolicy.disclosure`).
//
//  To try purchases in the Simulator, choose `Andemos.storekit` in the scheme's
//  Run › Options › StoreKit Configuration.
//

import Foundation
import StoreKit

@Observable
final class MembershipStore {

    /// The App Store's products, by identifier. Empty until loaded, and empty
    /// when the App Store (or a StoreKit configuration) is unavailable.
    private(set) var products: [String: Product] = [:]

    /// The highest plan among verified, unrevoked entitlements.
    private(set) var currentTier: MembershipTier = .free

    /// The product behind `currentTier`, if any.
    private(set) var currentProductID: String?

    private(set) var isLoading = false

    /// When an active one-year pass ends, if the plan comes from one.
    private(set) var currentPassEndDate: Date?

    /// Who gave the active pass: a parish (or school or diocese) or a person.
    private(set) var currentPassSource: CodeSource?

    /// Whether the App Store would give this Apple Account an introductory
    /// offer (the free trial). Plus and Family share one subscription group,
    /// so one answer covers every plan. False until the App Store says so,
    /// so trial wording is never shown to someone who has already had one.
    private(set) var isEligibleForIntroOffer = false

    /// Set by the offer-code sheet's completion.
    var redemptionMessage: String?

    /// Set when loading or purchasing fails, in words a reader can act on.
    var errorMessage: String?

    /// Shown once after a purchase that needs a parent's approval.
    var isPendingApproval = false

    /// Lives as long as the app: `AppEnvironment` owns the one store.
    @ObservationIgnored private var updatesTask: Task<Void, Never>?

    init() {
        // Renewals, refunds, Ask to Buy approvals, and purchases made on other
        // devices all arrive here.
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                }
                await self?.refreshEntitlements()
            }
        }
    }

    // MARK: - Loading

    func load() async {
        guard products.isEmpty, !isLoading else {
            await refreshEntitlements()
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let loaded = try await Product.products(for: MembershipProduct.allCases.map(\.rawValue))
            products = Dictionary(uniqueKeysWithValues: loaded.map { ($0.id, $0) })
        } catch {
            errorMessage = String(localized: "Plans could not be loaded from the App Store. Check your connection and try again.")
        }
        await refreshEntitlements()
    }

    func product(for membershipProduct: MembershipProduct) -> Product? {
        products[membershipProduct.rawValue]
    }

    /// Recomputes the plan from verified entitlements.
    func refreshEntitlements() async {
        var entitled: [String] = []
        var passEndDate: Date?
        var passSource: CodeSource?
        defer {
            currentPassEndDate = passEndDate
            currentPassSource = passSource
        }
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  transaction.revocationDate == nil
            else { continue }
            // A one-year pass (a parish's sponsored code or a gift) isn't
            // expired by the App Store; it ends a year after redemption.
            if let product = MembershipProduct(rawValue: transaction.productID), product.isOneYearPass {
                guard MembershipProduct.passIsActive(purchasedAt: transaction.purchaseDate, now: .now) else { continue }
                passEndDate = Calendar(identifier: .gregorian).date(byAdding: .year, value: 1, to: transaction.purchaseDate)
                passSource = CodeSource(offerID: transaction.offer?.id)
            }
            entitled.append(transaction.productID)
        }
        // Eligibility changes once someone subscribes, so ask again here.
        if let subscription = products.values.compactMap(\.subscription).first {
            isEligibleForIntroOffer = await subscription.isEligibleForIntroOffer
        } else {
            isEligibleForIntroOffer = false
        }
        let tier = MembershipProduct.tier(forEntitledProductIDs: entitled)
        currentTier = tier
        currentProductID = entitled
            .compactMap(MembershipProduct.init(rawValue:))
            .filter { $0.tier == tier }
            .first?.rawValue
    }

    // MARK: - Purchasing

    /// Buys a plan. Returns whether access changed.
    @discardableResult
    func purchase(_ membershipProduct: MembershipProduct) async -> Bool {
        guard let product = product(for: membershipProduct) else {
            errorMessage = String(localized: "This plan isn’t available from the App Store right now.")
            return false
        }
        do {
            switch try await product.purchase() {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    errorMessage = String(localized: "The App Store couldn’t verify this purchase, so nothing was unlocked. Try Restore purchases, or contact Apple if you were charged.")
                    return false
                }
                await transaction.finish()
                await refreshEntitlements()
                return true
            case .pending:
                isPendingApproval = true
                return false
            case .userCancelled:
                return false
            @unknown default:
                return false
            }
        } catch {
            errorMessage = String(localized: "The purchase didn’t go through. You have not been charged.")
            return false
        }
    }

    /// Asks the App Store to resend this Apple Account's purchases.
    func restore() async {
        do {
            try await AppStore.sync()
        } catch {
            errorMessage = String(localized: "Purchases could not be restored. Check that you are signed in to the App Store and try again.")
        }
        await refreshEntitlements()
    }
}

extension BillingPeriod {
    /// The App Store's period, in the terms the disclosure wording uses.
    init(_ period: Product.SubscriptionPeriod) {
        let unit: Unit = switch period.unit {
        case .day: .day
        case .week: .week
        case .month: .month
        case .year: .year
        @unknown default: .day
        }
        self.init(value: period.value, unit: unit)
    }
}
