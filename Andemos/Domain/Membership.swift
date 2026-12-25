//
//  Membership.swift
//  Andemos
//
//  Plans and the account profile.
//
//  What a subscription may never gate is fixed here, in one list and one
//  sentence (`MembershipPolicy.neverGated`, `.freeForEveryone`), so that no
//  plan can quietly put prayer, the guides to the sacraments, the calendar,
//  the saints, the Catechism, parish information, or giving behind a paywall.
//  Paid plans add structured courses and reading plans that go deeper.
//

import Foundation

/// A tier of access.
///
/// Three plans for people — Free, Plus, and Family — so choosing is simple.
/// Plus and Family are one App Store subscription group, ranked so the
/// highest verified one wins. Organization plans (Education, Parishes,
/// Dioceses, Archdioceses) are planned, not yet available: nothing in the app
/// can activate one yet (`MembershipStore.currentTier` comes only from App
/// Store purchases), so they are shown as "Planned" (`isPlanned`), subject to
/// approval, with a way to get in touch (`MembershipPolicy.supportURL`).
nonisolated enum MembershipTier: String, CaseIterable, Identifiable, Codable, Sendable, Comparable {
    case free
    case plus
    case family
    case education
    case parish
    case diocese
    case archdiocese

    var id: String { rawValue }

    private var rank: Int {
        switch self {
        case .free: 0
        case .plus: 1
        case .family: 2
        case .education: 3
        case .parish: 4
        case .diocese: 5
        case .archdiocese: 6
        }
    }

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rank < rhs.rank }

    /// Plans for a person or a household, in the order Plans shows them.
    static let personal: [MembershipTier] = [.free, .plus, .family]

    /// Plans for a school, parish, diocese, or archdiocese.
    static let organizations: [MembershipTier] = [.education, .parish, .diocese, .archdiocese]

    var title: String {
        switch self {
        case .free: String(localized: "Free")
        case .plus: String(localized: "Andemos Plus")
        case .family: String(localized: "Andemos Family")
        case .education: String(localized: "Andemos Education")
        case .parish: String(localized: "Andemos for Parishes")
        case .diocese: String(localized: "Andemos for Dioceses")
        case .archdiocese: String(localized: "Andemos for Archdioceses")
        }
    }

    var tagline: String {
        switch self {
        case .free: String(localized: "Everything you need to pray, practice, and find your parish.")
        case .plus: String(localized: "The whole study library: courses, retreats, reading plans, and guides.")
        case .family: String(localized: "Andemos Plus with tracks for children, teens, godparents, and grandparents. The monthly and annual plans can be shared with up to five others through Family Sharing.")
        case .education: String(localized: "For Catholic schools, religious education, and sacramental preparation programs.")
        case .parish: String(localized: "Small groups, a catechist’s kit, and tools for parish staff.")
        case .diocese: String(localized: "A formation pathway for every parish, with Andemos for Parishes and Andemos Education.")
        case .archdiocese: String(localized: "An archdiocese and its province, walking through the Creed together.")
        }
    }

    var symbolName: String {
        switch self {
        case .free: "house"
        case .plus: "books.vertical"
        case .family: "person.3.fill"
        case .education: "studentdesk"
        case .parish: "building.columns"
        case .diocese: "building.2.crop.circle"
        case .archdiocese: "map"
        }
    }

    /// What this tier adds over the one below it. Every line is something
    /// the app has today; anything not yet built is in `comingFeatures`.
    var features: [String] {
        switch self {
        case .free:
            [
                String(localized: "Daily rule of life, history, and optional streaks"),
                String(localized: "Prayer library, guided Rosary, Examen, and Lectio Divina"),
                String(localized: "Private journal and prayer intentions"),
                String(localized: "Liturgical calendar and saint of the day"),
                String(localized: "Worldwide parish search and temporary visits"),
                String(localized: "Study notes on virtues, sacraments, charity, and mission"),
                String(localized: "The Catechism, topic by topic, in its four parts, and The generous life"),
                String(localized: "Courses on prayer and the sacraments: The Mass, part by part; The seven sacraments; Learning to pray; and a guide to a general confession"),
                String(localized: "Mass Mode and Quiet Mode"),
                String(localized: "With an account: a patron saint, greeted on their feast, and saved prayers"),
                String(localized: "Prepare for Sunday: the coming Sunday’s readings, prayed ahead")
            ]
        case .plus:
            [
                String(localized: "Reading plans: the Gospels in 90 days, the New Testament in a year, and the Catechism in a year"),
                String(localized: "Courses on the Catechism: The Creed, article by article (8 sessions) and Life in Christ (8 sessions)"),
                String(localized: "Courses: The Interior Life, Reading Vatican II, the popes on the Church’s social teaching, Canon Law for the lay faithful, and the Fathers and Doctors on prayer"),
                String(localized: "Seasonal retreats for Advent (4 weeks) and Lent (6 weeks), and The generous life (6 weeks)"),
                String(localized: "Guides: writing a rule of life, and preparing for spiritual direction")
            ]
        case .family:
            [
                String(localized: "Everything in Andemos Plus — shared with up to five others through Family Sharing on the monthly and annual plans"),
                String(localized: "For children: the Creed (8 weeks), the commandments (6 weeks), Bible stories (8 weeks), and saints who taught the Church"),
                String(localized: "For teens: Why I believe, the commandments, Who do you say I am?, and Where does the Church say that?"),
                String(localized: "For godparents and grandparents: Walking with a godchild, and Handing on the faith"),
                String(localized: "A family rule of life, and Three generations: a four-week retreat for the whole family")
            ]
        case .education:
            [
                String(localized: "Every course, retreat, guide, and family track, for every student and catechist"),
                String(localized: "Classroom units with lesson plans and discussion questions: The Creed, Life in Christ, and Called to holiness"),
                String(localized: "Sacrament preparation stays free for every family, in Learn")
            ]
        case .parish:
            [
                String(localized: "Post Mass, confession, and adoration times, shown as unverified"),
                String(localized: "Small-group guides: The generous life (6 meetings) and The Creed (4 meetings)"),
                String(localized: "The catechist’s kit: seven steps for parish catechists"),
                String(localized: "Andemos Plus for parish staff and ministry leaders: every course, retreat, guide, and family track"),
                String(localized: "Sponsor Andemos Plus or Family for your households with codes the parish hands out")
            ]
        case .diocese:
            [
                String(localized: "Everything in Andemos for Parishes, for every parish in the diocese"),
                String(localized: "Andemos Education for diocesan schools and religious education"),
                String(localized: "From welcome to mission: a six-stage formation pathway for every parish")
            ]
        case .archdiocese:
            [
                String(localized: "Everything in Andemos for Dioceses, for the archdiocese"),
                String(localized: "The Creed through the Church’s year: a six-stage pathway for the whole province")
            ]
        }
    }

    /// What this tier will add once it is written, reviewed, or built — shown
    /// as "Coming", never as available.
    var comingFeatures: [String] {
        switch self {
        case .plus:
            [String(localized: "Church history: from the Apostles to today, the twenty-one councils, how doctrine developed, and how the Church is governed"),
             String(localized: "The archives: reading plans through the Church Fathers, the councils’ documents, and the encyclicals pope by pope, with a full timeline"),
             String(localized: "Live, small-group study led by trained catechists")]
        case .family:
            [String(localized: "Live study cohorts for parents, and separate ones for teens"),
             String(localized: "A shared family calendar of baptism days, name days, and anniversaries"),
             String(localized: "Shared intentions that each person chooses to add — never anyone’s journal")]
        case .education:
            [String(localized: "Classroom and cohort licenses, managed through Apple School Manager"),
             String(localized: "Catechist dashboards that show progress through lessons, never prayer or journals")]
        case .parish:
            [String(localized: "Parish-confirmed verification for your listing"),
             String(localized: "Post events, volunteer needs, and bulletins"),
             String(localized: "Online giving to the parish, once the parish, a payment provider, and legal review have each said yes"),
             String(localized: "Submit funding requests for review")]
        case .diocese:
            [String(localized: "Diocese-confirmed verification for every parish listing"),
             String(localized: "Diocesan news, events, and appeals in one place"),
             String(localized: "A dedicated support contact and onboarding for parish staff")]
        case .archdiocese:
            [String(localized: "Coordinated listings across the suffragan dioceses of the province"),
             String(localized: "Province-wide calendars, events, and pastoral letters"),
             String(localized: "Review of formation content by the archdiocese’s own theologians")]
        case .free:
            []
        }
    }

    /// Whether this tier is bought in the App Store.
    ///
    /// Organization tiers would be agreements with an institution rather than
    /// purchases by an individual; they are planned, not yet available.
    var isPurchasable: Bool { MembershipProduct.allCases.contains { $0.tier == self } }

    var isOrganization: Bool { Self.organizations.contains(self) }

    /// Described but not yet available: no organization plan can be activated
    /// today, and each is subject to approval (including App Store review of
    /// how it is sold). Shown as "Planned", never with checkmarks, so nothing
    /// reads as something you get now.
    var isPlanned: Bool { isOrganization }

    /// The App Store subscriptions that buy this tier; empty for organizations.
    /// One-year passes are reached only through a code (`MembershipProduct.isOneYearPass`).
    var products: [MembershipProduct] { MembershipProduct.products(for: self) }
}

/// A product, by its App Store identifier.
///
/// The identifiers are brand-neutral on purpose: an identifier can never
/// change once it is in App Store Connect, and the app's name might.
///
/// Monthly and annual plans are one auto-renewable subscription group,
/// `Membership` (see `Andemos.storekit`), so moving between them is an upgrade or
/// downgrade rather than a second subscription. The one-year passes are
/// non-renewing: they are what a parish's sponsored code or a gift code
/// unlocks, so nobody who was given a year is ever charged when it ends.
nonisolated enum MembershipProduct: String, CaseIterable, Identifiable, Sendable {
    case plusMonthly = "membership.plus.monthly"
    case plusAnnual = "membership.plus.annual"
    case familyMonthly = "membership.family.monthly"
    case familyAnnual = "membership.family.annual"
    case plusYear = "membership.plus.year"
    case familyYear = "membership.family.year"

    var id: String { rawValue }

    var tier: MembershipTier {
        switch self {
        case .plusMonthly, .plusAnnual, .plusYear: .plus
        case .familyMonthly, .familyAnnual, .familyYear: .family
        }
    }

    var isAnnual: Bool { rawValue.hasSuffix(".annual") }

    /// A year of access that ends on its own, never renewing; redeemed with a
    /// code, never sold on the Plans page.
    var isOneYearPass: Bool { rawValue.hasSuffix(".year") }

    var periodLabel: String {
        if isOneYearPass { return String(localized: "for one year") }
        return isAnnual ? String(localized: "per year") : String(localized: "per month")
    }

    /// The subscriptions the Plans page sells for a tier.
    static func products(for tier: MembershipTier) -> [MembershipProduct] {
        allCases.filter { $0.tier == tier && !$0.isOneYearPass }
    }

    /// The one-year pass for a tier, if it has one.
    static func pass(for tier: MembershipTier) -> MembershipProduct? {
        allCases.first { $0.tier == tier && $0.isOneYearPass }
    }

    /// The highest tier among a set of verified product identifiers.
    static func tier(forEntitledProductIDs ids: some Sequence<String>) -> MembershipTier {
        ids.compactMap(MembershipProduct.init(rawValue:))
            .map(\.tier)
            .max() ?? .free
    }

    /// The App Store doesn't expire a non-renewing subscription, so the app
    /// does: a pass lasts one year from its purchase, to the instant.
    static func passIsActive(purchasedAt purchase: Date, now: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> Bool {
        guard let end = calendar.date(byAdding: .year, value: 1, to: purchase) else { return false }
        return purchase <= now && now < end
    }
}

/// The length of a subscription's billing period or free trial, read from
/// StoreKit (`Product.SubscriptionPeriod`) but kept free of StoreKit so the
/// disclosure wording can be tested.
nonisolated struct BillingPeriod: Equatable, Sendable {
    enum Unit: Sendable { case day, week, month, year }
    var value: Int
    var unit: Unit

    static let month = BillingPeriod(value: 1, unit: .month)
    static let year = BillingPeriod(value: 1, unit: .year)

    /// "year", "month", "3 months": what follows the slash in "$49.99/year".
    var perPhrase: String {
        if value == 1 {
            return switch unit {
            case .day: String(localized: "day", comment: "Billing period after a price, as in $0.99/day.")
            case .week: String(localized: "week", comment: "Billing period after a price, as in $1.99/week.")
            case .month: String(localized: "month", comment: "Billing period after a price, as in $5.99/month.")
            case .year: String(localized: "year", comment: "Billing period after a price, as in $49.99/year.")
            }
        }
        return length
    }

    /// "1 week", "3 months": a length of time, for a free trial.
    var length: String {
        // Singular spelled out, so English never reads "1 weeks" before the
        // catalog has plural variants.
        if value == 1 {
            return switch unit {
            case .day: String(localized: "1 day", comment: "A length of time.")
            case .week: String(localized: "1 week", comment: "A length of time.")
            case .month: String(localized: "1 month", comment: "A length of time.")
            case .year: String(localized: "1 year", comment: "A length of time.")
            }
        }
        return switch unit {
        case .day: String(localized: "\(value) days", comment: "A length of time. %lld: number of days.")
        case .week: String(localized: "\(value) weeks", comment: "A length of time. %lld: number of weeks.")
        case .month: String(localized: "\(value) months", comment: "A length of time. %lld: number of months.")
        case .year: String(localized: "\(value) years", comment: "A length of time. %lld: number of years.")
        }
    }
}

nonisolated enum MembershipPolicy {

    /// Apple's standard licensed application end-user agreement, which applies
    /// until the app publishes its own terms.
    static let termsOfUseURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    /// The Privacy Policy, published where anyone can read it before
    /// downloading. The one link to it, wherever the app shows one.
    static let privacyPolicyURL = URL(string: "https://github.com/powermath801722/Andemos/blob/main/docs/PRIVACY.md")!

    /// Questions and support, for now a public GitHub issues page. Anything
    /// posted there is public, so the app never invites private details there.
    static let supportURL = URL(string: "https://github.com/powermath801722/Andemos/issues")!

    /// The label for `supportURL`, saying plainly that the page is public.
    static let supportLinkTitle = String(localized: "Questions and support (public GitHub page)")

    /// Said wherever the support link is offered.
    static let supportPrivacyNote = String(localized: "Anything posted there is public. Please don’t include personal details, confessions, intentions, or anything about your account or payments.")

    /// The promise, in one sentence, exactly as the code keeps it: these are
    /// never behind a plan. Every place that states the promise uses this.
    static let freeForEveryone = String(localized: "Free for everyone, always: every prayer, the guides to the Mass and the sacraments, the liturgical calendar, the saints, and the Catechism, topic by topic, with links to its full text.")

    /// What paid plans add — study, never access.
    static let paidPlansAdd = String(localized: "Paid plans add structured courses and reading plans that go deeper — including the Church’s different schools and traditions of thought.")

    /// The whole promise, as the Plans page and the Charter state it.
    static var promise: String { freeForEveryone + " " + paidPlansAdd }

    /// Never behind a subscription, in any plan, ever. The same promise as
    /// `freeForEveryone`, item by item, plus what isn't study at all.
    static let neverGated = [
        String(localized: "Every prayer, and the prayer library"),
        String(localized: "The guides to the Mass and the sacraments, including preparing for them"),
        String(localized: "The liturgical calendar and the saints"),
        String(localized: "The Catechism, topic by topic, with links to its full text"),
        String(localized: "Parish search, schedules, and contact information"),
        String(localized: "Giving to a parish or charity, when it opens"),
        String(localized: "Your own data, including export and deletion")
    ]

    /// How every subscription bills, shown with the plans.
    static let disclosure = String(localized: "Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. Payment is charged to your Apple Account. Manage or cancel in Settings › Apple Account › Subscriptions. Prices come from the App Store, and access comes from a verified App Store transaction, never from a setting on this device.")

    /// "$49.99/year": a price and the period it renews for.
    static func priceTerm(price: String, period: BillingPeriod) -> String {
        String(localized: "\(price)/\(period.perPhrase)", comment: "A subscription price and its billing period, e.g. $49.99/year.")
    }

    /// The auto-renewal terms beside a plan's purchase buttons, built from the
    /// App Store's own prices and periods ("$5.99/month or $49.99/year").
    static func renewalDisclosure(planName: String, prices: [String]) -> String? {
        guard !prices.isEmpty else { return nil }
        let joined = prices.formatted(.list(type: .or))
        return String(localized: "\(planName) renews automatically at \(joined) unless cancelled at least 24 hours before the end of the current period. Payment is charged to your Apple Account. Manage or cancel in Settings › Apple Account › Subscriptions.",
                      comment: "Auto-renewal terms. First %@: the plan name; second %@: its prices, e.g. $5.99/month or $49.99/year.")
    }

    /// The free-trial terms, only for someone the App Store says is eligible:
    /// a trial line shown to anyone else would promise what they won't get.
    static func trialDisclosure(trial: BillingPeriod?, isEligible: Bool, price: String, period: BillingPeriod) -> String? {
        guard isEligible, let trial else { return nil }
        return String(localized: "The free trial of \(trial.length) becomes \(priceTerm(price: price, period: period)) unless cancelled at least 24 hours before it ends.",
                      comment: "Free-trial terms. First %@: the trial length, e.g. 1 week; second %@: the price after it, e.g. $49.99/year.")
    }
}

// MARK: - Account

/// How a person signed in.
nonisolated enum SignInMethod: String, Codable, Sendable {
    case apple
    case email

    var title: String {
        switch self {
        case .apple: String(localized: "Sign in with Apple")
        case .email: String(localized: "Email")
        }
    }
}

/// The account profile shown in Account.
nonisolated struct AccountProfile: Equatable, Sendable {
    var displayName: String
    var email: String?
    var method: SignInMethod
    var createdAt: Date

    /// Up to two initials for the avatar.
    var initials: String {
        let words = displayName
            .split(whereSeparator: { $0.isWhitespace })
            .prefix(2)
        let letters = words.compactMap(\.first).map { String($0).uppercased() }
        return letters.isEmpty ? "?" : letters.joined()
    }
}

nonisolated enum AccountValidationError: Error, Equatable {
    case nameRequired
    case nameTooLong
    case invalidEmail
    case passwordTooShort
    case passwordTooLong
    case passwordNeedsLetterAndNumber
}

nonisolated enum AccountValidation {

    static let maximumNameLength = 60
    static let minimumPasswordLength = 8
    static let maximumPasswordLength = 128

    static func validatedName(_ raw: String) throws(AccountValidationError) -> String {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw .nameRequired }
        guard name.count <= maximumNameLength else { throw .nameTooLong }
        return name
    }

    /// A deliberately modest check: one "@", a non-empty local part, and a
    /// domain with a dot that does not start or end with one. Real
    /// verification happens by sending mail, which a server must do.
    static func validatedEmail(_ raw: String) throws(AccountValidationError) -> String {
        let email = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2 else { throw .invalidEmail }
        let local = parts[0]
        let domain = parts[1]
        guard !local.isEmpty,
              !email.contains(where: \.isWhitespace),
              domain.contains("."),
              !domain.hasPrefix("."),
              !domain.hasSuffix("."),
              !domain.contains("..")
        else { throw .invalidEmail }
        return email
    }

    /// At least eight characters with a letter and a number. Spaces are
    /// allowed, so a passphrase works.
    static func validatedPassword(_ password: String) throws(AccountValidationError) -> String {
        guard password.count >= minimumPasswordLength else { throw .passwordTooShort }
        guard password.count <= maximumPasswordLength else { throw .passwordTooLong }
        guard password.contains(where: \.isLetter), password.contains(where: \.isNumber) else {
            throw .passwordNeedsLetterAndNumber
        }
        return password
    }
}
