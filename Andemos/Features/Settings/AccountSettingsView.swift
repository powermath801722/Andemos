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
                Text(MembershipPolicy.freeForEveryone)
            }
        }
        .andemosListBackground()
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About accounts", title: "About your account") {
                    AndemosInfoSection("Never required", symbol: "person.crop.circle.badge.questionmark",
                        "You never need an account to pray or find a parish, and no plan is needed for prayer, the guides to the sacraments, or parish information.")
                    AndemosInfoSection("What an account adds", symbol: "star",
                        "A patron saint, whose feast Andemos greets you on, and prayers saved to find again.")
                    AndemosInfoSection("Where it’s kept", symbol: "iphone",
                        "For now your account is kept on this device and in its backup — Andemos has no server — and an email address isn’t verified. With Sign in with Apple, Apple can hide your email from Andemos, and Andemos never sees your Apple Account password.")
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

            // Gifts can't be bought until the gift service is live, so an App
            // Store copy offers no way in; test builds keep the preview.
            if GiftAvailability.current.canSell || environment.distribution.showsTesterTools {
                NavigationLink {
                    GiftAYearView()
                } label: {
                    Label("Give a year to someone — for a baptism, a First Communion, a Confirmation", systemImage: "gift")
                        .font(.andemos(.subheadline).weight(.semibold))
                        .multilineTextAlignment(.leading)
                }
            }

            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("For organizations — planned").andemosEyebrow()
                Text("Schools, parishes, dioceses, and archdioceses")
                    .font(.andemosSerif(.title3))
                    .fixedSize(horizontal: false, vertical: true)
                Text("These plans are planned, not yet available, and subject to approval. None can be bought or activated today. If your school, parish, or diocese is interested, get in touch.")
                    .andemosSupporting()
                supportLink
            }

            ForEach(MembershipTier.organizations) { tier in
                tierCard(tier)
            }

            StudyBlock(eyebrow: "Planned — not yet available", title: "Sponsor your households", tint: AndemosColors.brass) {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(SponsoredAccess.status)
                        .andemosSupporting()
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

            StudyBlock(eyebrow: "In every plan, forever", title: "Free for everyone, always", tint: AndemosColors.success) {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    StudyBulletList(items: MembershipPolicy.neverGated, tint: AndemosColors.success, symbol: "lock.open", symbolScale: .caption)
                    Text(MembershipPolicy.paidPlansAdd)
                        .andemosSupporting()
                }
            }

            Text(MembershipPolicy.disclosure)
                .andemosDisclosure()

            // Required wherever subscriptions are sold (App Review 3.1.2).
            legalLinks
            NavigationLink("Privacy in brief") { PrivacyPolicyView() }
                .font(.andemos(.footnote).weight(.semibold))
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About plans", title: "About plans") {
                    AndemosInfoSection("What a plan adds", symbol: "graduationcap",
                        "Subscriptions add structured courses and reading plans that go deeper. Every prayer, the guides to the Mass and the sacraments, the calendar, the saints, the Catechism topic by topic, parish information, and your data are free in every plan.")
                    AndemosInfoSection("Prices and billing", symbol: "creditcard",
                        "Prices and billing periods come from the App Store and are shown before you confirm.",
                        "Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. Payment is charged to your Apple Account.",
                        "Your access comes from a verified App Store transaction, never from a setting on this device.",
                        "Manage or cancel in Settings › Apple Account › Subscriptions.")
                    AndemosInfoSection("For organizations", symbol: "building.columns",
                        "Plans for schools, parishes, dioceses, and archdioceses are planned, not yet available, and subject to approval. None can be bought or activated today.",
                        "Sponsored codes for households are planned too, subject to legal review and App Store approval.")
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
                } else if tier.isPlanned {
                    FormationChip(text: "Planned", symbol: "clock", tint: AndemosColors.brass, isSelected: false)
                }
            }
            Text(tier.title).font(.andemosSerif(.title2))
            Text(tier.tagline)
                .font(.andemos(.subheadline))
                .opacity(0.85)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                // A planned plan's features are what it would include, not
                // what anyone gets today, so they carry no checkmark.
                ForEach(tier.features, id: \.self) { feature in
                    Label(feature, systemImage: tier.isPlanned ? "circle.dashed" : "checkmark")
                        .font(.andemos(.footnote))
                        .opacity(tier.isPlanned ? 0.75 : 1)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel(tier.isPlanned ? Text("Planned: \(feature)") : Text(feature))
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
                } else {
                    // The auto-renewal terms sit beside the buttons they
                    // describe (App Review 3.1.2; auto-renewal laws).
                    VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                        if let trial = trialText(for: tier) {
                            Text(trial)
                        }
                        if let renewal = renewalText(for: tier) {
                            Text(renewal)
                        }
                        legalLinks
                    }
                    .font(.andemos(.caption))
                    .opacity(0.85)
                    .fixedSize(horizontal: false, vertical: true)
                }
            } else if tier.isPlanned {
                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Text("Planned — not yet available, and subject to approval. Nothing on this plan can be bought or activated today.")
                    supportLink
                }
                .font(.andemos(.caption))
                .opacity(0.85)
                .fixedSize(horizontal: false, vertical: true)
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

    /// "$5.99/month", from the App Store's own price and period.
    private func priceTerm(for product: MembershipProduct) -> String? {
        guard let storeProduct = store.product(for: product),
              let subscription = storeProduct.subscription
        else { return nil }
        return MembershipPolicy.priceTerm(price: storeProduct.displayPrice, period: BillingPeriod(subscription.subscriptionPeriod))
    }

    /// The plan's auto-renewal terms, with every price it is sold at.
    private func renewalText(for tier: MembershipTier) -> String? {
        MembershipPolicy.renewalDisclosure(planName: tier.title, prices: tier.products.compactMap(priceTerm(for:)))
    }

    /// The free-trial terms, only when the App Store offers this person a
    /// trial (`MembershipStore.isEligibleForIntroOffer`).
    private func trialText(for tier: MembershipTier) -> String? {
        guard let annual = tier.products.first(where: \.isAnnual),
              let storeProduct = store.product(for: annual),
              let subscription = storeProduct.subscription,
              let offer = subscription.introductoryOffer,
              offer.paymentMode == .freeTrial
        else { return nil }
        return MembershipPolicy.trialDisclosure(
            trial: BillingPeriod(offer.period),
            isEligible: store.isEligibleForIntroOffer,
            price: storeProduct.displayPrice,
            period: BillingPeriod(subscription.subscriptionPeriod)
        )
    }

    /// The Terms of Use and Privacy Policy, wherever a subscription is sold.
    private var legalLinks: some View {
        HStack(spacing: AndemosSpacing.large) {
            Link("Terms of Use", destination: MembershipPolicy.termsOfUseURL)
            Link("Privacy Policy", destination: MembershipPolicy.privacyPolicyURL)
        }
        .font(.andemos(.footnote).weight(.semibold))
    }

    /// The public support page, said to be public.
    private var supportLink: some View {
        VStack(alignment: .leading, spacing: 2) {
            Link(destination: MembershipPolicy.supportURL) {
                Label(MembershipPolicy.supportLinkTitle, systemImage: "questionmark.bubble")
            }
            .font(.andemos(.footnote).weight(.semibold))
            Text(MembershipPolicy.supportPrivacyNote)
                .font(.andemos(.caption))
                .opacity(0.75)
        }
    }
}

// MARK: - Privacy policy

/// What Andemos does with data, in plain words — taken from how the app is built,
/// not from aspirations. Linked from Plans, where Apple requires it. The full
/// policy is `MembershipPolicy.privacyPolicyURL`.
struct PrivacyPolicyView: View {
    static var sections: [StudySection] {
        [
            StudySection(title: String(localized: "Who is responsible"), paragraphs: [
                String(localized: "Andemos is designed by Jacob Ignatius Lain, who is responsible for how it handles your data.")
            ]),
            StudySection(title: String(localized: "What stays on your device"), paragraphs: [
                String(localized: "Your rule of life, practice records, journal, intentions, reflections, giving plan and gift records, reminders, the feast days you remember for others, parish and calendar choices, and profile are kept on this device and in your own device backup, if you back it up. Examination-of-conscience marks are in a protected file left out of backups. Andemos has no server and never receives any of it.")
            ]),
            StudySection(title: String(localized: "What leaves your device"), paragraphs: [
                String(localized: "Parish search sends the place you type to Apple Maps, then opens up to \(ParishWebsiteReader.maximumPages) church websites directly from your device to check that they are Catholic parishes. Like any website you visit, those sites see your device’s internet (IP) address. Pages you open in Andemos’s browser come from their own sites, and nothing they store is kept after you close the page.")
            ]),
            StudySection(title: String(localized: "Accounts"), paragraphs: [Self.accountsParagraph]),
            StudySection(title: String(localized: "Purchases"), paragraphs: [
                String(localized: "Subscriptions are handled by Apple. Andemos learns which plan you have from a verified App Store transaction and never sees your payment details.")
            ]),
            StudySection(title: String(localized: "Location"), paragraphs: [
                String(localized: "Andemos does not ask for your device’s location, and never uses location to guess whether you are at Mass.")
            ]),
            StudySection(title: String(localized: "On the Lock Screen"), paragraphs: [
                String(localized: "Widgets can show the names of your practices, including ones you wrote. Reminders show their titles: your own words for a prayer or giving reminder, and the names of the people whose feast days you remember. Both can appear on the Lock Screen. To keep them private, remove the widget, or turn off Show Previews in Settings › Notifications › Andemos.")
            ]),
            StudySection(title: String(localized: "Test builds"), paragraphs: [
                String(localized: "Development and TestFlight copies include tools for testers that can record answers from a usability test and a teaching reviewer’s name and credentials. They are kept on the device and shared only when the tester exports them. The App Store copy has no such tools.")
            ]),
            StudySection(title: String(localized: "What Andemos never does"), paragraphs: [
                String(localized: "No advertising, no tracking across apps, no selling of data. Your prayer notes, reflections, intentions, and giving are never shared with a parish, included in analytics, or sent to an AI service.")
            ]),
            StudySection(title: String(localized: "Your control"), paragraphs: [
                String(localized: "Settings › Privacy and your data exports everything Andemos keeps as one readable file — examination marks only if you choose to include them — or deletes all of it, with your reminders, widget content, and the browser’s website data, at any time, in every plan. App Store purchases belong to your Apple Account and stay with it. Account › Delete account removes your profile and password.")
            ])
        ]
    }

    /// Sign in with Apple is described only when it is offered.
    static var accountsParagraph: String {
        let email = String(localized: "An email account keeps your name and email on this device, with a salted hash of your password in the Keychain — never the password itself.")
        guard AppCapabilities.signInWithApple else { return email }
        return email + " " + String(localized: "Sign in with Apple gives Andemos an identifier and, the first time only, the name and email you choose to share; Apple can hide your real email.")
    }

    var body: some View {
        FormationPage(title: "Privacy Policy") {
            Text("Your inner life is yours.")
                .font(.andemosSerif(.title2))
                .fixedSize(horizontal: false, vertical: true)
            NumberedSteps(steps: Self.sections, tint: AndemosColors.success)
            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                Link(destination: MembershipPolicy.privacyPolicyURL) {
                    Label("The full Privacy Policy", systemImage: "hand.raised")
                }
                Link(destination: MembershipPolicy.supportURL) {
                    Label(MembershipPolicy.supportLinkTitle, systemImage: "questionmark.bubble")
                }
                Text(MembershipPolicy.supportPrivacyNote)
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(.andemos(.footnote).weight(.semibold))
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
            promise: "Reflections and intentions are kept on your device and in your own backup; examination-of-conscience marks stay on the device alone. None of it is ever sent to Andemos, a parish, an advertiser, or an AI service, and you can export or delete everything at any time.",
            why: "What you bring before God is between you and him. The Church protects every person’s privacy and good name, and holds the seal of confession absolute; an app has no business there.",
            sources: "CCC 2477, 2489–2492 · Code of Canon Law cc. 220, 983"
        ),
        Principle(
            title: "Prayer and preparing for the sacraments are never behind a paywall",
            promise: "Free for everyone, always: every prayer; the guides to the Mass and the sacraments, including preparing for them; the liturgical calendar and the saints; the Catechism, topic by topic, with links to its full text; parish search, Mass and confession times; giving to a parish or charity, when it opens; and your own data. Paid plans add structured courses and reading plans that go deeper — including the Church’s different schools and traditions of thought — never access to God.",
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
            Text("Plus and Family plans pay for structured courses, retreats, reading plans, and family tracks that go deeper — never for prayer or the guides to the sacraments. Gifts let you give a year to someone else, and they are never charged when it ends.")
                .andemosBody()
            Text("Planned, not yet available: plans for parishes, schools, and dioceses, and codes they could buy to sponsor a year for their own families. Both are subject to legal review and App Store approval.")
                .andemosBody()
            Text("Also planned, not yet available, and subject to legal review and App Store approval: giving to a parish, with one published fee (\(ParishGivingTerms.platformFeeFraction.formatted(.percent))), the same for every parish and shown before you give. It would open only after the parish, a payment provider that pays the parish directly, legal review, and the diocese have all agreed — Andemos never acts for them.",
                 comment: "Charter, how Andemos pays its way. %@: the published fee rate, e.g. 1%.")
                .andemosBody()
        }
    }
}
