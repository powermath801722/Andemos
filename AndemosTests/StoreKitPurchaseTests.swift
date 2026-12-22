//
//  StoreKitPurchaseTests.swift
//  AndemosTests
//
//  Real StoreKit, without the App Store: `SKTestSession` runs `Andemos.storekit`
//  (bundled into this test target only), so products load with their prices
//  and a purchase produces a verified transaction that `MembershipStore` reads.
//
//  Serialized, and every test starts and ends with no transactions, because
//  a test session's purchases are shared by the whole process.
//

import Foundation
import StoreKit
import StoreKitTest
import Testing
@testable import Andemos

@MainActor
@Suite("StoreKit purchases", .serialized)
struct StoreKitPurchaseTests {

    private func makeSession() throws -> SKTestSession {
        let session = try SKTestSession(configurationFileNamed: "Andemos")
        session.disableDialogs = true
        // Not `resetToDefaultState()`: it detaches the session from
        // Andemos.storekit, and StoreKit then returns no products at all.
        session.clearTransactions()
        return session
    }

    @Test func everyPlanLoadsWithItsPrice() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }

        let store = MembershipStore()
        await store.load()

        #expect(store.products.count == MembershipProduct.allCases.count)
        #expect(store.product(for: .plusAnnual)?.price == Decimal(string: "49.99"))
        #expect(store.product(for: .familyAnnual)?.price == Decimal(string: "89.99"))
        #expect(store.product(for: .plusYear)?.price == Decimal(string: "49.99"))
        #expect(store.product(for: .familyYear)?.price == Decimal(string: "89.99"))
        // Every yearly plan opens with a free week.
        for product in MembershipProduct.allCases where product.isAnnual {
            let offer = store.product(for: product)?.subscription?.introductoryOffer
            #expect(offer?.paymentMode == .freeTrial, "\(product.rawValue)")
        }
    }

    @Test func aPurchaseChangesThePlan() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }

        let store = MembershipStore()
        await store.load()
        #expect(store.currentTier == .free)

        _ = try await session.buyProduct(identifier: MembershipProduct.familyAnnual.rawValue)
        await store.refreshEntitlements()

        #expect(store.currentTier == .family)
        #expect(store.currentProductID == MembershipProduct.familyAnnual.rawValue)
    }

    @Test func aRefundTakesThePlanAway() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }

        let store = MembershipStore()
        _ = try await session.buyProduct(identifier: MembershipProduct.plusMonthly.rawValue)
        // A test-session purchase also reaches `currentEntitlements` a moment
        // later, so wait for it the same way as for the refund below.
        try await waitForTier(.plus, in: store)
        #expect(store.currentTier == .plus)

        let transaction = try #require(session.allTransactions().first)
        try session.refundTransaction(identifier: transaction.identifier)

        // A refund reaches StoreKit asynchronously — in the app it arrives
        // through `Transaction.updates` — so give it up to five seconds.
        try await waitForTier(.free, in: store)
        #expect(store.currentTier == .free)
    }

    /// Refreshes entitlements every 100 ms, for up to five seconds, until the
    /// store reaches `tier`.
    private func waitForTier(_ tier: MembershipTier, in store: MembershipStore) async throws {
        await store.refreshEntitlements()
        for _ in 0..<50 where store.currentTier != tier {
            try await Task.sleep(for: .milliseconds(100))
            await store.refreshEntitlements()
        }
    }
}
