//
//  AccountAndMembershipTests.swift
//  AndemosTests
//
//  Email and Apple sign-in, signing out and back in, the password hash, and
//  the membership tiers and products.
//

import Foundation
import SwiftData
import Testing
@testable import Andemos

@MainActor
@Suite("Accounts", .serialized)
struct AccountTests {

    /// The store, with its container kept alive for the length of a test.
    @MainActor
    private struct Fixture {
        let container: ModelContainer
        let vault = InMemoryCredentialVault()
        let store: AccountStore

        init() throws {
            container = try TestStore.makeContainer()
            store = AccountStore(context: container.mainContext, vault: vault)
        }
    }

    @Test func signUpSignsIn() throws {
        let fixture = try Fixture()
        let store = fixture.store
        let vault = fixture.vault
        try store.signUp(name: "  Teresa Benedicta ", email: "Teresa@Example.org", password: "carmel1942")
        let profile = try #require(try store.profile())
        #expect(profile.displayName == "Teresa Benedicta")
        #expect(profile.email == "teresa@example.org")
        #expect(profile.method == .email)
        #expect(vault.hasPassword(for: "teresa@example.org"))
    }

    @Test func signOutThenSignInRestoresTheProfile() throws {
        let fixture = try Fixture()
        let store = fixture.store
        try store.signUp(name: "Pier Giorgio", email: "pg@example.org", password: "verso1alto")
        try store.signOut()
        #expect(try store.profile() == nil)

        #expect(throws: AccountStoreError.incorrectCredentials) {
            try store.signIn(email: "pg@example.org", password: "wrong-password1")
        }
        try store.signIn(email: " PG@example.org ", password: "verso1alto")
        #expect(try store.profile()?.displayName == "Pier Giorgio")
    }

    @Test func weakPasswordsAreRefused() throws {
        let fixture = try Fixture()
        let store = fixture.store
        #expect(throws: AccountStoreError.invalid(.passwordTooShort)) {
            try store.signUp(name: "A", email: "a@example.org", password: "abc1")
        }
        #expect(throws: AccountStoreError.invalid(.passwordNeedsLetterAndNumber)) {
            try store.signUp(name: "A", email: "a@example.org", password: "onlyletters")
        }
        #expect(try store.profile() == nil)
    }

    @Test func oneSignedInAccountAtATime() throws {
        let fixture = try Fixture()
        let store = fixture.store
        try store.signUp(name: "A", email: "a@example.org", password: "password1")
        #expect(throws: AccountStoreError.alreadySignedIn) {
            try store.signUp(name: "B", email: "b@example.org", password: "password2")
        }
        #expect(throws: AccountStoreError.alreadySignedIn) {
            try store.signInWithApple(userID: "apple.1", name: nil, email: nil)
        }
    }

    @Test func signingUpAgainWithTheSameEmailIsRefused() throws {
        let fixture = try Fixture()
        let store = fixture.store
        try store.signUp(name: "A", email: "a@example.org", password: "password1")
        try store.signOut()
        #expect(throws: AccountStoreError.accountExists) {
            try store.signUp(name: "A again", email: "a@example.org", password: "password2")
        }
    }

    @Test func aSignedOutAccountGivesWayToANewOne() throws {
        let fixture = try Fixture()
        let store = fixture.store
        try store.signUp(name: "A", email: "a@example.org", password: "password1")
        try store.signOut()
        try store.signUp(name: "B", email: "b@example.org", password: "password2")
        #expect(try store.profile()?.email == "b@example.org")
        #expect(!fixture.vault.hasPassword(for: "a@example.org"))
    }

    @Test func appleSignInKeepsTheNameAppleSharedFirst() throws {
        let fixture = try Fixture()
        let store = fixture.store
        var name = PersonNameComponents()
        name.givenName = "Carlo"
        name.familyName = "Acutis"
        try store.signInWithApple(userID: "apple.001", name: name, email: "x@privaterelay.appleid.com")
        #expect(try store.profile()?.method == .apple)
        #expect(try store.signedInAppleUserID() == "apple.001")

        // Apple sends no name or email on later sign-ins.
        try store.signOut()
        #expect(try store.signedInAppleUserID() == nil)
        try store.signInWithApple(userID: "apple.001", name: nil, email: nil)
        let profile = try #require(try store.profile())
        #expect(profile.displayName.contains("Carlo"))
        #expect(profile.email == "x@privaterelay.appleid.com")
    }

    @Test func deletingTheAccountRemovesThePassword() throws {
        let fixture = try Fixture()
        let store = fixture.store
        let vault = fixture.vault
        try store.signUp(name: "A", email: "a@example.org", password: "password1")
        try store.deleteAccount()
        #expect(try store.profile() == nil)
        #expect(!vault.hasPassword(for: "a@example.org"))
    }

    @Test func exportNeverIncludesCredentials() throws {
        let fixture = try Fixture()
        let store = fixture.store
        try store.signUp(name: "A", email: "a@example.org", password: "password1")
        let json = try store.exportJSON()
        #expect(!json.contains("password1"))
        #expect(!json.lowercased().contains("hash"))
    }

    @Test func passwordHashIsSaltedAndChecked() throws {
        let one = try PasswordHash.make(for: "password1")
        let two = try PasswordHash.make(for: "password1")
        #expect(one.hash != two.hash)
        #expect(one.matches("password1"))
        #expect(!one.matches("password2"))
    }
}

@Suite("Membership")
struct MembershipTests {

    @Test func everyTierIsPersonalOrAnOrganization() {
        let all = Set(MembershipTier.personal + MembershipTier.organizations)
        #expect(all == Set(MembershipTier.allCases))
        #expect(Set(MembershipTier.personal).isDisjoint(with: MembershipTier.organizations))
    }

    @Test func onlyPaidPersonalTiersArePurchasable() {
        for tier in MembershipTier.allCases {
            let expected = MembershipTier.personal.contains(tier) && tier != .free
            #expect(tier.isPurchasable == expected, "\(tier)")
            if tier.isPurchasable {
                #expect(tier.products.contains { $0.isAnnual })
                #expect(tier.products.contains(where: { !$0.isAnnual }))
            }
        }
    }

    @Test func highestEntitlementWins() {
        #expect(MembershipProduct.tier(forEntitledProductIDs: []) == .free)
        #expect(MembershipProduct.tier(forEntitledProductIDs: ["membership.plus.monthly", "membership.family.annual"]) == .family)
        #expect(MembershipProduct.tier(forEntitledProductIDs: ["membership.plus.year"]) == .plus)
        #expect(MembershipProduct.tier(forEntitledProductIDs: ["unknown.product"]) == .free)
    }

    /// Three plans for people, in order: Free, Plus, and Family, which is Plus
    /// for a household.
    @Test func thePersonalPlansAreFreePlusAndFamily() {
        #expect(MembershipTier.personal == [.free, .plus, .family])
        #expect(MembershipTier.free < .plus && MembershipTier.plus < .family)
        #expect(Set(MembershipTier.family.courses.map(\.id)).isSuperset(of: MembershipTier.plus.courses.map(\.id)))
    }

    /// Every product's identifier ends in how it's billed — which is how
    /// `isAnnual` and `isOneYearPass` read it — and is brand-neutral, because
    /// an identifier outlives any name the app has.
    @Test func everyProductNamesItsPeriod() {
        for product in MembershipProduct.allCases {
            let namesPeriod = [".annual", ".monthly", ".year"].contains { product.rawValue.hasSuffix($0) }
            #expect(namesPeriod, "\(product.rawValue)")
            #expect(product.rawValue.hasPrefix("membership."), "\(product.rawValue)")
        }
        // Monthly and annual for each plan, and a one-year pass for codes.
        #expect(MembershipProduct.allCases.count == 6)
        for tier in [MembershipTier.plus, .family] {
            #expect(tier.products.count == 2, "\(tier)")
            #expect(MembershipProduct.pass(for: tier)?.tier == tier)
        }
    }

    /// A pass is never sold on the Plans page; it comes from a code.
    @Test func passesAreOnlyRedeemed() {
        for tier in MembershipTier.allCases {
            let sellsAPass = tier.products.contains { $0.isOneYearPass }
            #expect(!sellsAPass, "\(tier)")
        }
    }

    /// A pass lasts exactly a year from redemption, and then simply ends.
    @Test func aPassLastsOneYear() throws {
        let calendar = Calendar(identifier: .gregorian)
        let start = try #require(calendar.date(from: DateComponents(year: 2027, month: 1, day: 6, hour: 10)))
        let almost = try #require(calendar.date(from: DateComponents(year: 2028, month: 1, day: 6, hour: 9, minute: 59)))
        let end = try #require(calendar.date(from: DateComponents(year: 2028, month: 1, day: 6, hour: 10)))
        #expect(MembershipProduct.passIsActive(purchasedAt: start, now: start))
        #expect(MembershipProduct.passIsActive(purchasedAt: start, now: almost))
        #expect(!MembershipProduct.passIsActive(purchasedAt: start, now: end))
        #expect(!MembershipProduct.passIsActive(purchasedAt: end, now: start))
    }

    @Test func everyTierDescribesItself() {
        for tier in MembershipTier.allCases {
            #expect(!tier.title.isEmpty && !tier.tagline.isEmpty && !tier.features.isEmpty)
        }
    }

    @Test func essentialsAreNeverGated() {
        #expect(MembershipPolicy.neverGated.contains { $0.localizedCaseInsensitiveContains("prayer") })
        #expect(MembershipPolicy.neverGated.contains { $0.localizedCaseInsensitiveContains("sacraments") })
    }
}
