//
//  AccountSettingsView.swift
//  Andemos
//
//  Settings → Account: the profile, sign-in, and membership plans, bought
//  through StoreKit (`MembershipStore`).
//

import StoreKit
import SwiftUI

/// Settings → Account: the profile, sign-in, and membership, and nothing else.
struct AccountSettingsView: View {
    let environment: AppEnvironment

    @State private var isEditingProfile = false
    @State private var authenticationMode: AuthenticationMode?
    @State private var isConfirmingDelete = false

    private var profile: AccountProfile? {
        (try? environment.accountStore.profile()) ?? nil
    }

    var body: some View {
        AndemosList {
            profileSection

            // Only rows that do something: the patron saint and saved prayers
            // need an account, so they appear once there is one, and the Sign
            // in buttons above stand in for them until then.
            if profile != nil {
                YourAndemosSection(environment: environment, isSignedIn: true)
            }

            Section {
                NavigationLink {
                    MembershipView(environment: environment)
                } label: {
                    LabeledContent {
                        Text(environment.membershipStore.currentTier.title)
                    } label: {
                        Label("Plan", systemImage: "graduationcap")
                    }
                }
            } header: {
                Text("Membership")
            } footer: {
                Text("Prayer, parish information, and giving are always free.")
            }
        }
        .andemosListBackground()
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About accounts", title: "About your account") {
                    AndemosInfoSection("Never required", symbol: "person.crop.circle.badge.questionmark",
                        "You never need an account to pray or find a parish. Prayer, parish information, and giving are always free.")
                    AndemosInfoSection("What an account adds", symbol: "star",
                        "A patron saint, whose feast Andemos greets you on, and prayers saved to find again.")
                    AndemosInfoSection("Where it’s kept", symbol: "iphone",
                        "For now your account stays on this device, and an email address isn’t verified. With Sign in with Apple, Apple can hide your email from Andemos, and Andemos never sees your Apple Account password.")
                    AndemosInfoWhy(.innerLifeIsYours, "Prayer needs no sign-in. An account only adds what you ask for, and it stays with you.")
                }
            }
        }
        .sheet(isPresented: $isEditingProfile) {
            ProfileEditor(environment: environment, profile: profile)
                .andemosDisplayPreferences()
        }
        .sheet(item: $authenticationMode) { mode in
            AuthenticationSheet(environment: environment, mode: mode)
                .andemosDisplayPreferences()
        }
        .confirmationDialog(
            "Delete your account?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete account", role: .destructive) {
                environment.perform { try environment.accountStore.deleteAccount() }
                environment.memberStore.clearAccountData()
            }
        } message: {
            Text("Your name, email, password, patron saint, and saved prayers are removed from this device. Your practices, journal, intentions, and reading plans stay. Subscriptions are managed by Apple and are not cancelled.")
        }
    }

    @ViewBuilder
    private var profileSection: some View {
        Section {
            if let profile {
                HStack(spacing: AndemosSpacing.medium) {
                    ProfileAvatar(profile: profile, size: 56)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(profile.displayName).font(.andemos(.headline))
                        if let email = profile.email {
                            Text(email).font(.andemos(.subheadline)).foregroundStyle(.secondary)
                        }
                        Text("Member since \(profile.createdAt.formatted(.dateTime.month(.wide).year()))")
                            .font(.andemos(.caption))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, AndemosSpacing.xSmall)

                Button("Edit profile", systemImage: "pencil") { isEditingProfile = true }
                Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right") {
                    environment.perform { try environment.accountStore.signOut() }
                }
                Button("Delete account", systemImage: "person.crop.circle.badge.minus", role: .destructive) {
                    isConfirmingDelete = true
                }
            } else {
                HStack(spacing: AndemosSpacing.medium) {
                    AndemosIcon(variant: .seasonal)
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Not signed in").font(.andemos(.headline))
                        Text("Sign in to pick a patron saint and save prayers.")
                            .font(.andemos(.subheadline))
                            .foregroundStyle(.secondary)
                    }
                }
                Button("Sign in", systemImage: "person.crop.circle") {
                    authenticationMode = .signIn
                }
                .accessibilityIdentifier("account.signIn")
                Button("Create an account", systemImage: "person.crop.circle.badge.plus") {
                    authenticationMode = .createAccount
                }
                .accessibilityIdentifier("account.createAccount")
            }
        } header: {
            Text("Profile")
        } footer: {
            Text("You never need an account to pray or find a parish.")
        }
    }
}

/// Initials in the house colors.
struct ProfileAvatar: View {
    let profile: AccountProfile
    var size: CGFloat = 44

    var body: some View {
        Text(profile.initials)
            .font(.custom(AndemosTypeface.serifFamily, fixedSize: size * 0.4).weight(.semibold))
            .foregroundStyle(AndemosColors.onEmphasisSurface)
            .frame(width: size, height: size)
            .background(AndemosColors.emphasisSurface, in: Circle())
            .accessibilityHidden(true)
    }
}

// MARK: - Profile editor

private struct ProfileEditor: View {
    let environment: AppEnvironment
    let profile: AccountProfile?

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                    if profile?.method == .email {
                        LabeledContent("Email", value: email)
                    } else {
                        TextField("Email (optional)", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                } footer: {
                    Text(profile?.method == .email
                         ? "Up to \(AccountValidation.maximumNameLength) characters. You sign in with this email, so it can’t be changed here."
                         : "Up to \(AccountValidation.maximumNameLength) characters. Your email is not verified or used until Andemos has a server.")
                }
            }
            .andemosListBackground()
            .navigationTitle("Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var saved = false
                        environment.perform {
                            try environment.accountStore.saveProfile(name: name, email: email)
                            saved = true
                        }
                        if saved { dismiss() }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                name = profile?.displayName ?? ""
                email = profile?.email ?? ""
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Membership

struct MembershipView: View {
    let environment: AppEnvironment

    @State private var isManagingSubscription = false
    @State private var isRedeemingCode = false
    @State private var purchasing: MembershipProduct?

    private var store: MembershipStore { environment.membershipStore }

    var body: some View {
        FormationPage(title: "Plans") {
            Text("Everything essential is free.")
                .font(.andemosSerif(.title2))
                .fixedSize(horizontal: false, vertical: true)

            ForEach(MembershipTier.personal) { tier in
                tierCard(tier)
            }

            HStack(spacing: AndemosSpacing.medium) {
                Button("Restore purchases") {
                    Task { await store.restore() }
                }
                Spacer()
                if store.currentTier != .free, store.currentPassEndDate == nil {
                    Button("Manage subscription") { isManagingSubscription = true }
                } else {
                    // Codes from a parish, school, diocese, or a gift.
                    Button("Redeem a code") { isRedeemingCode = true }
                }
            }
            .font(.andemos(.subheadline).weight(.semibold))

            NavigationLink {
                GiftAYearView()
            } label: {
                Label("Give a year to someone — for a baptism, a First Communion, a Confirmation", systemImage: "gift")
                    .font(.andemos(.subheadline).weight(.semibold))
                    .multilineTextAlignment(.leading)
            }

            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("For organizations").andemosEyebrow()
                Text("Schools, parishes, dioceses, and archdioceses")
                    .font(.andemosSerif(.title3))
                    .fixedSize(horizontal: false, vertical: true)
                Text("Arranged with Andemos’s team, not bought by individuals.")
                    .andemosSupporting()
            }

            ForEach(MembershipTier.organizations) { tier in
                tierCard(tier)
            }

            StudyBlock(eyebrow: "For parishes, schools, and dioceses", title: "Sponsor your households", tint: AndemosColors.brass) {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    ForEach(Array(SponsoredAccess.steps.enumerated()), id: \.offset) { index, step in
                        Label {
                            Text(step).fixedSize(horizontal: false, vertical: true)
                        } icon: {
                            Text("\(index + 1)").font(.andemos(.footnote).weight(.bold).monospacedDigit())
                        }
                        .font(.andemos(.subheadline))
                    }
                    Text(SponsoredAccess.privacy)
                        .andemosSupporting()
                }
            }

            StudyBlock(eyebrow: "In every plan, forever", title: "Never behind a paywall", tint: AndemosColors.success) {
                StudyBulletList(items: MembershipPolicy.neverGated, tint: AndemosColors.success, symbol: "lock.open", symbolScale: .caption)
            }

            Text("Prices come from the App Store and show before you confirm.")
                .andemosDisclosure()

            // Required wherever subscriptions are sold (App Review 3.1.2).
            HStack(spacing: AndemosSpacing.large) {
                Link("Terms of Use", destination: MembershipPolicy.termsOfUseURL)
                NavigationLink("Privacy Policy") { PrivacyPolicyView() }
            }
            .font(.andemos(.footnote).weight(.semibold))
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About plans", title: "About plans") {
                    AndemosInfoSection("What a plan adds", symbol: "graduationcap",
                        "Subscriptions add depth of study. They never gate prayer, the sacraments, parish information, giving, or your data.")
                    AndemosInfoSection("Prices and billing", symbol: "creditcard",
                        "Prices and billing periods come from the App Store and are shown before you confirm.",
                        "Your access comes from a verified App Store transaction, never from a setting on this device.",
                        "You can cancel at any time in your Apple Account settings.")
                    AndemosInfoSection("For organizations", symbol: "building.columns",
                        "Plans for schools, parishes, dioceses, and archdioceses are licensed to the institution and arranged with Andemos’s team, not bought by individuals.",
                        "Each includes Andemos Plus for its staff, and can sponsor Plus or Family for its households.")
                }
            }
        }
        .manageSubscriptionsSheet(isPresented: $isManagingSubscription)
        // The redeemed pass arrives through `Transaction.updates`, which the
        // store already listens to; refresh in case the app missed it.
        .offerCodeRedemption(options: [], isPresented: $isRedeemingCode) { _ in
            Task { await store.refreshEntitlements() }
        }
        .task { await store.load() }
        .alert(
            "Waiting for approval",
            isPresented: Binding(get: { store.isPendingApproval }, set: { store.isPendingApproval = $0 })
        ) {
            Button("OK") { store.isPendingApproval = false }
        } message: {
            Text("The purchase needs approval from the family organizer. Your plan changes as soon as it’s approved.")
        }
        .alert(
            "Something went wrong",
            isPresented: Binding(get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })
        ) {
            Button("OK") { store.errorMessage = nil }
        } message: {
            Text(store.errorMessage ?? "")
        }
    }

    private func tierCard(_ tier: MembershipTier) -> some View {
        let isCurrent = tier == store.currentTier

        return VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            HStack(alignment: .top) {
                Image(systemName: tier.symbolName)
                    .font(.andemos(.title2))
                    .foregroundStyle(isCurrent ? AndemosColors.onEmphasisSurface : AndemosColors.brass)
                    .accessibilityHidden(true)
                Spacer()
                if isCurrent {
                    FormationChip(text: "Your plan", tint: AndemosColors.onEmphasisSurface, isSelected: false)
                }
            }
            Text(tier.title).font(.andemosSerif(.title2))
            Text(tier.tagline)
                .font(.andemos(.subheadline))
                .opacity(0.85)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                ForEach(tier.features, id: \.self) { feature in
                    Label(feature, systemImage: "checkmark")
                        .font(.andemos(.footnote))
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Promised, not yet available — said plainly.
                ForEach(tier.comingFeatures, id: \.self) { feature in
                    Label {
                        Text("\(feature) — Coming")
                    } icon: {
                        Image(systemName: "clock")
                    }
                    .font(.andemos(.footnote))
                    .opacity(0.75)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text("Coming: \(feature)"))
                }
            }

            if isCurrent, let end = store.currentPassEndDate {
                // A year someone gave: say who, and that it simply ends.
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.currentPassSource.map { $0.headline(for: tier) } ?? tier.title)
                        .font(.andemos(.footnote).weight(.semibold))
                    Text("Until \(end.formatted(date: .long, time: .omitted)). It never renews or charges you.")
                        .font(.andemos(.caption))
                        .opacity(0.8)
                }
            } else if tier.isPurchasable {
                HStack(spacing: AndemosSpacing.small) {
                    ForEach(MembershipProduct.products(for: tier)) { product in
                        purchaseButton(product, onEmphasis: isCurrent)
                    }
                }
                if store.products.isEmpty, !store.isLoading {
                    Text("Prices come from the App Store and aren’t available right now.")
                        .font(.andemos(.caption))
                        .opacity(0.75)
                } else if let trial = trialText(for: tier) {
                    Text(trial)
                        .font(.andemos(.caption))
                        .opacity(0.75)
                }
            } else if tier.isOrganization {
                Text("Arranged directly with your school, parish, or diocese.")
                    .font(.andemos(.caption))
                    .opacity(0.75)
            }
        }
        .foregroundStyle(isCurrent ? AndemosColors.onEmphasisSurface : .primary)
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            isCurrent ? AnyShapeStyle(AndemosColors.emphasisSurface) : AnyShapeStyle(AndemosColors.surface),
            in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
                .strokeBorder(isCurrent ? Color.clear : AndemosColors.hairline, lineWidth: 1)
        }
    }

    private func purchaseButton(_ product: MembershipProduct, onEmphasis: Bool) -> some View {
        let storeProduct = store.product(for: product)
        let isOwned = store.currentProductID == product.rawValue

        return Button {
            purchasing = product
            Task {
                await store.purchase(product)
                purchasing = nil
            }
        } label: {
            VStack(spacing: 2) {
                if purchasing == product {
                    ProgressView()
                } else {
                    Text(product.isAnnual ? "Annual" : "Monthly")
                        .font(.andemos(.footnote).weight(.semibold))
                    Text(isOwned ? String(localized: "Current") : storeProduct.map { "\($0.displayPrice) \(product.periodLabel)" } ?? "—")
                        .font(.andemos(.caption))
                        .opacity(0.8)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AndemosSpacing.small)
            .background(onEmphasis ? AndemosColors.onEmphasisSurface.opacity(0.15) : AndemosColors.hairline.opacity(0.5),
                        in: RoundedRectangle(cornerRadius: 8))
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .disabled(storeProduct == nil || isOwned || purchasing != nil)
        .accessibilityLabel(Text("\(product.tier.title), \(product.isAnnual ? String(localized: "annual") : String(localized: "monthly"))"))
        .accessibilityValue(Text(isOwned ? String(localized: "Current plan") : storeProduct.map { "\($0.displayPrice) \(product.periodLabel)" } ?? ""))
    }

    /// "Annual plans start with a one-week free trial", when the App Store
    /// offers one to this person.
    private func trialText(for tier: MembershipTier) -> String? {
        guard let annual = tier.products.first(where: \.isAnnual),
              let offer = store.product(for: annual)?.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial
        else { return nil }
        let unit: Calendar.Component = switch offer.period.unit {
        case .day: .day
        case .week: .weekOfMonth
        case .month: .month
        case .year: .year
        @unknown default: .day
        }
        var components = DateComponents()
        components.setValue(offer.period.value, for: unit)
        let length = DateComponentsFormatter.localizedString(from: components, unitsStyle: .full) ?? ""
        return String(localized: "The annual plan starts with a free trial of \(length).")
    }
}

// MARK: - Privacy policy

/// What Andemos does with data, in plain words — taken from how the app is built,
/// not from aspirations. Linked from Plans, where Apple requires it.
struct PrivacyPolicyView: View {
    private let sections: [StudySection] = [
        StudySection(title: "What stays on your device", paragraphs: ["Your rule of life, practice records, journal, prayer intentions, saint reflections, recorded gifts and service, parish choices, and profile are stored on this device only. Nothing is uploaded, and Andemos has no server today."]),
        StudySection(title: "Accounts", paragraphs: ["An email account keeps your name and email on this device, with a salted hash of your password in the Keychain — never the password itself. Sign in with Apple gives Andemos an identifier and, the first time only, the name and email you choose to share; Apple can hide your real email."]),
        StudySection(title: "Purchases", paragraphs: ["Subscriptions are handled by Apple. Andemos learns which plan you have from a verified App Store transaction and never sees your payment details."]),
        StudySection(title: "Location", paragraphs: ["Andemos does not ask for your device’s location. Parish search sends the place you type to Apple Maps to find churches there, and Andemos never uses location to guess whether you are at Mass."]),
        StudySection(title: "What Andemos never does", paragraphs: ["No advertising, no tracking across apps, no selling of data. Your prayer notes, reflections, intentions, and giving are never shared with a parish, included in analytics, or sent to an AI service."]),
        StudySection(title: "Your control", paragraphs: ["Settings › Privacy and your data exports everything as readable JSON or deletes everything, at any time, in every plan. Account › Delete account removes your profile and password."])
    ]

    var body: some View {
        FormationPage(title: "Privacy Policy") {
            Text("Your inner life is yours.")
                .font(.andemosSerif(.title2))
                .fixedSize(horizontal: false, vertical: true)
            NumberedSteps(steps: sections, tint: AndemosColors.success)
        }
    }
}

// MARK: - Charter

/// The Charter for readers: what the name means, the eight promises Andemos
/// keeps, why each one exists and where it comes from, and how the app pays
/// its way without breaking them. The full working Charter, with the code and
/// tests behind each rule, is `CatholicProductCharter.md`.
struct CharterView: View {
    /// One promise: what it means for the reader, why it exists, and the
    /// Scripture, Catechism, and canon law it rests on.
    private struct Principle: Identifiable {
        let title: LocalizedStringResource
        let promise: LocalizedStringResource
        let why: LocalizedStringResource
        /// Citations, shown as written.
        let sources: String
        var id: String { sources }
    }

    private let principles: [Principle] = [
        Principle(
            title: "Grace is not a score",
            promise: "Virtue Points and streaks are optional and off until you turn them on. They record only practices you choose to track, and never claim to measure holiness or God’s favor. Sacraments, Mass, and gifts never earn points.",
            why: "Grace is a free gift, not a reward we earn. A number that feels like the point can wound the scrupulous, who feel lost after a broken streak, and flatter the proud, who feel holy after a long one.",
            sources: "Ephesians 2:8–9 · Matthew 6:1–6 · CCC 2007"
        ),
        Principle(
            title: "The sacraments are protected",
            promise: "Andemos helps you understand the sacraments, prepare for them, and find a parish that celebrates them. It never records, verifies, or rewards receiving them.",
            why: "The sacraments are Christ’s own action, working by his power, not ours. They are received with reverence and in communion with the Church, not collected or displayed.",
            sources: "1 Corinthians 11:27–29 · CCC 1128 · Code of Canon Law cc. 843, 916"
        ),
        Principle(
            title: "Charity is not a competition",
            promise: "Your giving is private. There are no donor rankings, no rewards that grow with a gift, and no stories that use people’s suffering. Every fee is shown before you give, and covering it is always your choice.",
            why: "Christ asks that the left hand not know what the right is doing, and God loves a cheerful giver, not a pressured one. The poor are persons, not material for a campaign.",
            sources: "Matthew 6:3–4 · 2 Corinthians 9:7 · CCC 2443–2449"
        ),
        Principle(
            title: "Teaching is reviewed, sourced, and never generated",
            promise: "Every study note carries its sources and its review status. Nothing unreviewed is presented as the Church’s teaching, and Andemos never uses AI to answer questions of faith.",
            why: "The faith is handed on, not invented. You deserve to see where each line comes from and to check it yourself in the Church’s own documents.",
            sources: "CCC 85 · Code of Canon Law cc. 823, 827, 838"
        ),
        Principle(
            title: "Your inner life is yours",
            promise: "Reflections, intentions, and examinations of conscience stay on your device. They are never sent to a parish, an advertiser, or an AI service, and you can export or delete everything at any time.",
            why: "What you bring before God is between you and him. The Church protects every person’s privacy and good name, and holds the seal of confession absolute; an app has no business there.",
            sources: "CCC 2477, 2489–2492 · Code of Canon Law cc. 220, 983"
        ),
        Principle(
            title: "Prayer and the sacraments are never behind a paywall",
            promise: "Free in every plan, forever: prayer and the prayer library; everything to do with the sacraments, including preparation; parish search, Mass and confession times; giving to a parish or charity; and your own data. Plans add depth of study, never access to God.",
            why: "Freely you have received, freely give. Charging for prayer would turn the app into a toll on the way to God.",
            sources: "Matthew 10:8 · Matthew 21:12–13 · Acts 8:18–24 · Code of Canon Law cc. 848, 1380"
        ),
        Principle(
            title: "The app serves; it does not harvest",
            promise: "No advertising, no tracking across apps, no sale of data, and no tricks to keep you scrolling. Andemos counts success by tasks you finish easily, not by time in the app.",
            why: "Free apps usually sell your attention. Andemos would rather walk you to your parish and let you put the phone down.",
            sources: "CCC 2184–2188, 2426, 2493–2499"
        ),
        Principle(
            title: "The Church’s calendar and law are kept exactly",
            promise: "Feasts, colors, holy days of obligation, and days of fasting and abstinence follow the Church’s own norms for your country, and are checked against the bishops’ published calendars.",
            why: "The liturgical year belongs to the whole Church. Getting a holy day wrong could lead someone to miss Mass or fast on the wrong day.",
            sources: "Code of Canon Law cc. 1246, 1250–1253"
        )
    ]

    var body: some View {
        FormationPage(title: "Charter") {
            VStack(alignment: .leading, spacing: AndemosSpacing.large) {
                nameSection
                promisesHeader
                ForEach(Array(principles.enumerated()), id: \.element.id) { offset, principle in
                    principleCard(number: offset + 1, principle)
                }
                moneySection
                Text("This Charter has not yet been reviewed by a priest or qualified theologian. Its citations show where each rule comes from; they are not a ruling on it.")
                    .andemosDisclosure()
            }
        }
    }

    // MARK: - Sections

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text("What “Andemos” means")
                .andemosEyebrow()
            Text("Let us walk.")
                .andemosHeadline()
            Text("Andemos is Spanish for “let us walk.” On the road to Emmaus, Jesus walked beside two discouraged disciples, opened the Scriptures to them, and they knew him in the breaking of the bread. That is the whole app in one story: walking beside you where you are, opening the Scriptures, and leading you to the Eucharist and your parish. Andemos never stands in for the parish. It walks you to it.")
                .andemosBody()
            Text(verbatim: "Luke 24:13–35 · Isaiah 2:5 · Galatians 5:25 · John 14:6")
                .andemosSupporting()
        }
    }

    private var promisesHeader: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
            Text("Eight promises")
                .andemosHeadline()
            Text("Each promise is also written as a test in the app’s code. If a change ever breaks one, the build fails, and the code has to change — never the promise.")
                .andemosSupporting()
        }
    }

    private func principleCard(number: Int, _ principle: Principle) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.small) {
                Text(verbatim: "\(number)")
                    .font(.andemosSerif(.title3).weight(.semibold))
                    .foregroundStyle(AndemosColors.brass)
                    .accessibilityHidden(true)
                Text(principle.title)
                    .font(.andemosSerif(.title3).weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(principle.promise)
                .andemosBody()
            VStack(alignment: .leading, spacing: 2) {
                Text("Why")
                    .andemosEyebrow()
                Text(principle.why)
                    .andemosBody()
                    .foregroundStyle(.secondary)
            }
            Text(verbatim: principle.sources)
                .andemosSupporting()
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AndemosColors.surface, in: .rect(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }

    private var moneySection: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text("How Andemos pays its way")
                .andemosHeadline()
            Text("Plus and Family plans pay for depth of study — courses, retreats, reading plans, family tracks — never for prayer or the sacraments. Parishes, schools, and dioceses can pay for program tools, or sponsor a year for their own families, who then pay nothing. Gifts let you give a year to someone else, and they are never charged when it ends.")
                .andemosBody()
            Text("Giving to a parish carries one published fee, the same for every parish and shown before you give. Parish giving opens only after the parish, a payment provider that pays the parish directly, legal review, and the diocese have all agreed — Andemos never acts for them.")
                .andemosBody()
        }
    }
}
