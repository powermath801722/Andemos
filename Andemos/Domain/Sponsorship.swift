//
//  Sponsorship.swift
//  Andemos
//
//  A year of Andemos Plus or Family that someone else gives: a parish, a
//  school, or a diocese for its households, or one person for another at a
//  sacramental milestone.
//
//  Both work through App Store offer codes for a non-renewing one-year pass
//  (`MembershipProduct.plusYear`, `.familyYear`), so:
//  - the giver decides. The plan is for a parish to obtain codes from the
//    team and hand them to whom it chooses. The app never decides who is
//    sponsored;
//  - access comes from a verified App Store transaction, like any purchase;
//  - nobody given a year is ever charged when it ends; it simply ends.
//
//  The charter's line holds: a code only ever unlocks study. Prayer, the
//  sacraments, parish information, giving, and a person's data are free for
//  everyone, sponsored or not (`MembershipPolicy.neverGated`).
//

import Foundation

/// Who gave a one-year pass, read from the offer code's identifier.
///
/// Offer codes are created in App Store Connect under a reference name. The
/// team names them by who pays: `parish-…`, `school-…`, `diocese-…` for an
/// institution's codes, `gift-…` for codes bought as a gift. The app shows
/// only the kind, never a name or a list of who redeemed what — a sponsor
/// learns how many codes were used, not by whom (Charter, Principle 5).
nonisolated enum CodeSource: String, Equatable, Sendable, CaseIterable {
    case parish
    case school
    case diocese
    case gift
    /// A code whose identifier doesn't follow the convention, or a pass
    /// bought outright.
    case other

    init(offerID: String?) {
        let prefix = offerID?.lowercased().split(separator: "-").first.map(String.init) ?? ""
        self = Self(rawValue: prefix) ?? .other
    }

    /// "A year of Andemos Plus from your parish."
    func headline(for tier: MembershipTier) -> String {
        switch self {
        case .parish: String(localized: "\(tier.title), a gift from your parish", comment: "Plan headline when a parish sponsored the plan. %@: the plan's name.")
        case .school: String(localized: "\(tier.title), a gift from your school", comment: "Plan headline when a school sponsored the plan. %@: the plan's name.")
        case .diocese: String(localized: "\(tier.title), a gift from your diocese", comment: "Plan headline when a diocese sponsored the plan. %@: the plan's name.")
        case .gift: String(localized: "\(tier.title), given to you", comment: "Plan headline when a person gave the plan as a gift. %@: the plan's name.")
        case .other: String(localized: "\(tier.title) for one year", comment: "Plan headline for a one-year pass. %@: the plan's name.")
        }
    }
}

/// What a parish, school, or diocese needs to know about sponsoring
/// households. Shown on the Plans page, marked planned.
///
/// Planned, not yet available. How the codes would be paid for is an open
/// question for legal review and App Store review: App Review Guideline
/// 3.1.3(c) lets an organization buy access for its own staff or students
/// outside in-app purchase, but says "Consumer, single user, or family sales
/// must use in-app purchase." A parish paying, by invoice, for codes its
/// households redeem for Plus or Family may count as a family sale, and so
/// may need to go through in-app purchase instead. Nothing is sold this way
/// until that is settled and approved.
nonisolated enum SponsoredAccess {

    /// Said wherever sponsorship is described.
    static let status = String(localized: "Planned, not yet available, and subject to legal review and App Store approval. Nothing here can be bought today.")

    /// How a sponsorship works, step by step, in the sponsor's words.
    static let steps: [String] = [
        String(localized: "Your parish, school, or diocese would choose how many households to sponsor, and for Plus or Family."),
        String(localized: "The team would send single-use codes, paid for by the institution — never charged to a family."),
        String(localized: "You would give the codes to whomever you choose: every registered household, a preparation class, new parishioners, those who can’t afford it."),
        String(localized: "A person taps Redeem a code in Plans. They have the plan for one year, and it never renews or charges them.")
    ]

    /// What a sponsor sees and never sees.
    static let privacy = String(localized: "A sponsor learns how many codes were redeemed — never who redeemed them, what they studied, or anything they wrote.")
}

// MARK: - Gifts

/// A moment when someone gives a year of study, most often a godparent or a
/// grandparent at a sacrament.
nonisolated enum GiftOccasion: String, CaseIterable, Identifiable, Sendable {
    case baptism
    case firstCommunion
    case confirmation
    case enteringTheChurch
    case marriage
    case ordination
    case religiousProfession
    case christmas
    case easter
    case justBecause

    var id: String { rawValue }

    var title: String {
        switch self {
        case .baptism: String(localized: "A baptism")
        case .firstCommunion: String(localized: "A First Communion")
        case .confirmation: String(localized: "A Confirmation")
        case .enteringTheChurch: String(localized: "Entering the Church at Easter")
        case .marriage: String(localized: "A wedding")
        case .ordination: String(localized: "An ordination")
        case .religiousProfession: String(localized: "A religious profession")
        case .christmas: String(localized: "Christmas")
        case .easter: String(localized: "Easter")
        case .justBecause: String(localized: "Just because")
        }
    }

    var symbolName: String {
        switch self {
        case .baptism: "drop"
        case .firstCommunion: "circle.circle"
        case .confirmation: "flame"
        case .enteringTheChurch: "door.left.hand.open"
        case .marriage: "heart"
        case .ordination: "hands.and.sparkles"
        case .religiousProfession: "rosette"
        case .christmas: "star"
        case .easter: "sunrise"
        case .justBecause: "gift"
        }
    }

    /// The plan that suits the occasion: a household plan for a baptism, a
    /// wedding, or Christmas; Plus for one person.
    var suggestedTier: MembershipTier {
        switch self {
        case .baptism, .firstCommunion, .marriage, .christmas, .easter: .family
        case .confirmation, .enteringTheChurch, .ordination, .religiousProfession, .justBecause: .plus
        }
    }

    /// A first line for the card, which the giver can change.
    var suggestedMessage: String {
        switch self {
        case .baptism: String(localized: "For the household of a new child of God — may you grow in faith together.")
        case .firstCommunion: String(localized: "On the day you first receive Jesus in the Eucharist — keep learning to love Him.")
        case .confirmation: String(localized: "Sealed with the Gift of the Holy Spirit — here’s a year to go deeper.")
        case .enteringTheChurch: String(localized: "Welcome home. Here’s a year to keep walking.")
        case .marriage: String(localized: "For your new household — may Christ be at the center of it.")
        case .ordination: String(localized: "For the years of study and preaching ahead. We are praying for you.")
        case .religiousProfession: String(localized: "For the life you have given to God. We are praying for you.")
        case .christmas: String(localized: "The Word became flesh. A year to know Him better.")
        case .easter: String(localized: "He is risen! A year to walk with Him.")
        case .justBecause: String(localized: "I’m praying for you.")
        }
    }
}

/// Whether gifts can be bought in the app.
///
/// A gift needs something only a third party can provide: a gift service
/// that verifies the giver's App Store purchase with Apple and hands back a
/// single-use code for the recipient. Until that service is live and has been
/// reviewed, the gift page explains gifts and points to a parish or to the
/// codes the team can send — it never takes money for a gift it can't deliver.
nonisolated struct GiftAvailability: Equatable, Sendable {
    /// A server that turns a verified gift purchase into a code.
    var fulfillmentServiceIsLive: Bool
    /// The gift products are approved in App Store Connect.
    var productsAreApproved: Bool

    static let current = GiftAvailability(fulfillmentServiceIsLive: false, productsAreApproved: false)

    var canSell: Bool { fulfillmentServiceIsLive && productsAreApproved }
}
