//
//  GivingView.swift
//  Andemos
//
//  Funding requests with an honest breakdown.
//
//  Nothing here moves money. The donate action is deliberately disabled until the
//  legal entity, payment provider, fee disposition, refund policy, and App Store
//  eligibility are resolved (Charter, "Money").
//

import SwiftUI

struct GivingView: View {
    private enum Filter: String, CaseIterable, Identifiable {
        case open = "Open"
        case completed = "Completed"
        var id: String { rawValue }
    }

    @State private var detailRequest: FundingRequest?
    @State private var filter: Filter = .open
    @State private var scope: FundingScope?
    @State private var category: FundingCategory?
    @State private var closingSoonOnly = false

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    private var today: Date { AndemosClock.now }

    /// The reader's parish, for its pantry list and volunteer needs.
    private var activeParish: ParishReference? {
        (try? appEnvironment?.parishStore.activeParish(at: today)) ?? nil
    }

    /// Every funding request so far is a sample, so they appear only in
    /// development and TestFlight builds. An App Store copy shows none —
    /// nor the section that would hold them — until real giving opens.
    private var showsFundingRequests: Bool {
        (appEnvironment?.distribution ?? AppDistribution.launchDefault()).showsSampleContent
    }

    private var visible: [FundingRequest] {
        guard showsFundingRequests else { return [] }
        return SampleContent.fundingRequests.filter(\.status.isPubliclyVisible)
    }

    private var requests: [FundingRequest] {
        FundingFilter.apply(visible, scope: scope, category: category, closingSoonOnly: closingSoonOnly, at: today)
            .filter { filter == .open ? $0.status.acceptsDonations : !$0.status.acceptsDonations }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AndemosSpacing.large) {
                header
                WhyWeGiveBlock()
                GivingPlanLinks()
                ChurchCollectionsBlock()

                if showsFundingRequests {
                    VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                        Text("Needs you can support").andemosEyebrow()
                        Text("Funding requests")
                            .font(.andemosSerif(.title2))
                            .accessibilityAddTraits(.isHeader)
                        Text("Examples in this test build. Giving in Andemos isn’t open yet.")
                            .andemosSupporting()
                    }
                    filterChips

                    Picker("Show", selection: $filter) {
                        ForEach(Filter.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    if requests.isEmpty {
                        ContentUnavailableView(
                            "Nothing here",
                            systemImage: "line.3.horizontal.decrease.circle",
                            description: Text(filter == .open ? "No open requests match these filters." : "No completed requests match these filters.")
                        )
                    }

                    ForEach(requests) { request in
                        FundingCard(request: request) {
                            detailRequest = request
                        }
                    }
                }

                FormationOrnament()

                BeyondMoneyBlock(parish: activeParish)
                beyondBlock
            }
            .padding(AndemosSpacing.large)
            .andemosPage()
        }
        .andemosScreenBackground()
        .navigationTitle("Give")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                // The fine print lives one tap away instead of under every request.
                AndemosInfoButton("About giving", title: "How giving works", summary: "Nothing here moves money yet.", identifier: "give.howItWorks") {
                    principlesBlock
                    feesBlock
                    lifecycleBlock
                    if showsFundingRequests {
                        prerequisiteNotice
                    }
                    AndemosInfoWhy(.charityIsNotACompetition, "Giving is between you and God. Andemos shows each need plainly, ranks no one, and shows every fee before you give.")
                }
            }
        }
        // Presented from the optional item itself, so the sheet can never open
        // without a request to show.
        .sheet(item: $detailRequest) { request in
            FundingDetailView(request: request)
                .andemosDisplayPreferences()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text("Give where it’s needed")
                .andemosDisplay()
            Text("Your gifts stay private. No rankings, no pressure.")
                .andemosSupporting()
        }
    }

    private var filterChips: some View {
        FlowLayout(spacing: AndemosSpacing.small) {
                // Where the need is, as one compact menu rather than a shelf
                // of cards.
                Menu {
                    Picker("Where", selection: $scope) {
                        Label("Everywhere", systemImage: "square.grid.2x2").tag(FundingScope?.none)
                        ForEach(FundingScope.allCases) { item in
                            Label(item.title, systemImage: item.symbolName).tag(FundingScope?.some(item))
                        }
                    }
                } label: {
                    FormationChip(
                        text: .verbatim(scope?.title ?? String(localized: "Everywhere")),
                        symbol: "chevron.down",
                        tint: AndemosColors.accent,
                        isSelected: scope != nil
                    )
                }
                Button { closingSoonOnly.toggle() } label: {
                    FormationChip(text: "Closing soon", symbol: "calendar.badge.clock", tint: AndemosColors.warning, isSelected: closingSoonOnly)
                }
                ForEach(FundingCategory.allCases) { item in
                    Button { category = (category == item) ? nil : item } label: {
                        FormationChip(text: .verbatim(item.title), symbol: item.symbolName, tint: AndemosColors.accent, isSelected: category == item)
                    }
                }
                if category != nil || closingSoonOnly || scope != nil {
                    Button {
                        category = nil
                        closingSoonOnly = false
                        scope = nil
                    } label: {
                        FormationChip(text: "Clear", symbol: "xmark", tint: AndemosColors.mutedInk)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Explanations

    private var principlesBlock: some View {
        AndemosInfoSection("Charity is not a competition", symbol: "heart") {
            AndemosInfoList(
                "No leaderboards, badges, or points for giving — ever.",
                "Plain order: open requests first, then by deadline, never by how urgent a request can be made to sound.",
                "Beneficiaries are described without names, photographs, or medical details.",
                "Every request shows who verified it and what that means.",
                "One published fee, the same for every request, shown before you give — and covering it is your choice."
            )
            CitationLabel(text: "Matthew 6:3–4 · CCC 2447")
        }
    }

    private var feesBlock: some View {
        // The same published rate every gift uses (`ParishGivingTerms`).
        let rate = ParishGivingTerms.platformFeeBasisPoints
        let deducted = try? makeDonationQuote(totalCents: 2_500, feeBasisPoints: rate)
        let added = try? makeDonationQuoteAddingFee(donationCents: 2_500, feeBasisPoints: rate)

        return AndemosInfoSection("Where the fee comes from", symbol: "percent") {
            Text("Andemos plans one published fee, the same for every request and every parish. It is taken from your gift unless you choose to cover it. Giving isn’t available yet: the fee is subject to legal review and App Store approval.")
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: AndemosSpacing.small) { feeCards(deducted: deducted, added: added) }
                VStack(alignment: .leading, spacing: AndemosSpacing.small) { feeCards(deducted: deducted, added: added) }
            }
            // The amount and rate are formatted values, so no bare % sits in the
            // localized string where it could be read as a format specifier.
            Text("Example: a \(Decimal(25).formatted(.currency(code: "USD"))) gift at a \(ParishGivingTerms.platformFeeFraction.formatted(.percent)) platform fee. Payment-provider fees are separate and not included.",
                 comment: "Fee example. First %@: the gift amount ($25.00); second %@: the fee rate (1%).")
                .andemosSupporting()
        }
    }

    @ViewBuilder
    private func feeCards(deducted: DonationQuote?, added: DonationQuote?) -> some View {
        if let deducted {
            feeCard("Taken from your gift", explanation: .verbatim(PlatformFeeDisposition.deductedFromDonation.donorExplanation), quote: deducted)
        }
        if let added {
            feeCard("If you cover the fee", explanation: .verbatim(PlatformFeeDisposition.addedToPayment.donorExplanation), quote: added)
        }
    }

    private func feeCard(_ title: LocalizedStringResource, explanation: LocalizedStringResource, quote: DonationQuote) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text(title).font(.andemos(.subheadline).weight(.semibold))
            Text(explanation)
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Divider()
            LabeledContent("You pay", value: MoneyFormatter.string(cents: quote.totalCents, currencyCode: quote.currencyCode))
            LabeledContent("Fee", value: MoneyFormatter.string(cents: quote.platformFeeCents, currencyCode: quote.currencyCode))
            LabeledContent("They receive", value: MoneyFormatter.string(cents: quote.beneficiaryCents, currencyCode: quote.currencyCode))
        }
        .font(.andemos(.caption))
        .padding(AndemosSpacing.medium)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
    }

    private var lifecycleBlock: some View {
        AndemosInfoSection("How a gift moves", symbol: "arrow.triangle.turn.up.right.circle") {
            NumberedSteps(
                steps: DonationLifecycleState.happyPath.map { StudySection(title: $0.title, paragraphs: [$0.explanation]) },
                tint: AndemosColors.accent
            )
            Text("If something goes wrong").font(.andemos(.subheadline).weight(.semibold))
            ForEach(DonationLifecycleState.exceptions, id: \.self) { state in
                HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                    Image(systemName: state.symbolName)
                        .foregroundStyle(AndemosColors.warning)
                        // Capped, so it keeps to its column beside the words.
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                        .frame(width: 22)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(state.title).font(.andemos(.subheadline).weight(.semibold))
                        Text(state.explanation)
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            Text("A campaign’s balance counts only settled money, so an interrupted payment can never inflate it.")
                .andemosDisclosure()
        }
    }

    private var beyondBlock: some View {
        StudyBlock(eyebrow: "Beyond the parish", title: "Other ways to give", tint: FormationTheme.charity.tint) {
            NavigationLink {
                OrganizationDirectoryView(area: .charity, theme: .charity)
                    .environment(\.formationTopic, .charity)
            } label: {
                FormationLinkRow(
                    title: "Catholic charities",
                    detail: "Relief, refugees, health, and the poor — on their own sites",
                    symbol: "building.2",
                    tint: FormationTheme.charity.tint,
                    trailing: "\(OrganizationDirectory.organizations(in: .charity).count)"
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                OrganizationDirectoryView(area: .mission, theme: .mission)
                    .environment(\.formationTopic, .mission)
            } label: {
                FormationLinkRow(
                    title: "Mission organizations",
                    detail: "Mission dioceses, lay mission, and evangelization",
                    symbol: "globe.americas",
                    tint: FormationTheme.mission.tint,
                    trailing: "\(OrganizationDirectory.organizations(in: .mission).count)"
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var prerequisiteNotice: some View {
        AndemosInfoSection("Not yet transactional", symbol: "exclamationmark.triangle") {
            Text("These requests are examples. Before real giving can open, Andemos needs:")
            AndemosInfoList(
                "the legal entity that receives the funds",
                "an approved payment provider",
                "verification of each organization",
                "refund and chargeback handling",
                "a clear answer on who issues tax receipts",
                "eligibility under the App Store Review Guidelines"
            )
        }
    }
}

/// Everything a donor is owed before deciding.
struct FundingDetailView: View {
    let request: FundingRequest

    /// Every request so far is a sample, shown only in test builds.
    private var isExample: Bool { SampleContent.isSample(request) }

    @Environment(\.dismiss) private var dismiss

    /// Amounts in minor units. The donor can adjust before seeing the split.
    @State private var amountCents: Int64 = 2_500

    /// The giver chose to cover the fee. Never preselected (Charter, Principle 3).
    @State private var coversFee = false

    private let presets: [Int64] = [1_000, 2_500, 5_000, 10_000]

    private var quote: DonationQuote? {
        try? makeDonationQuote(forDonationOf: amountCents, to: request, coversFee: coversFee)
    }

    var body: some View {
        NavigationStack {
            AndemosList {
                Section {
                    VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                        if isExample {
                            ExampleTag("Example appeal — not a real request. No one is raising these funds.")
                        }
                        Text(request.status.title)
                            .font(.andemos(.subheadline).weight(.semibold))
                            .foregroundStyle(request.status.acceptsDonations ? AndemosColors.accent : AndemosColors.success)
                        Text(request.title).andemosHeadline()
                        ProgressView(value: request.progress).tint(AndemosColors.accent)
                        Text("\(money(request.raisedCents)) of \(money(request.goalCents)) · \(Int((request.progress * 100).rounded()))%")
                            .font(.andemos(.subheadline).weight(.medium))
                            .monospacedDigit()
                    }
                    .padding(.vertical, AndemosSpacing.xSmall)
                }

                Section("What the funds are for") {
                    Text(request.summary).andemosBody()
                    LabeledContent("Beneficiary", value: request.publicBeneficiaryDescription)
                }

                Section("Who is responsible") {
                    LabeledContent("Organization", value: request.organizationName)
                    VerificationBadge(level: request.verification, showsExplanation: true, isExample: isExample)
                    // A sample was never approved by anyone, so it shows no date.
                    if !isExample, let approvedAt = request.approvedAt {
                        LabeledContent(
                            "Approved",
                            value: approvedAt.formatted(date: .abbreviated, time: .omitted)
                        )
                    }
                    LabeledContent("Status", value: request.status.title)
                }

                Section("Amounts") {
                    LabeledContent("Goal", value: money(request.goalCents))
                    LabeledContent("Received", value: money(request.raisedCents))
                    LabeledContent("Remaining", value: money(request.remainingCents))
                    LabeledContent("Deadline", value: request.expiresAt?.formatted(date: .abbreviated, time: .omitted) ?? "None set")
                    LabeledContent("Reach", value: request.scope.title)
                }

                Section("When the goal is met") {
                    Label(request.whenFullyFunded, systemImage: "checkmark.seal")
                        .fixedSize(horizontal: false, vertical: true)
                }

                if request.status.acceptsDonations {
                    calculatorSection
                }

                Section("If the goal is passed or the request closes") {
                    Text(request.surplusPolicy).andemosBody()
                }

                Section("Tax treatment") {
                    switch request.isTaxDeductible {
                    case true:
                        Text("Gifts to this request are tax-deductible.")
                    case false:
                        Text("Gifts to this request are not tax-deductible.")
                    case nil:
                        // Silence is correct here: claiming deductibility that has not
                        // been legally established would be a misrepresentation.
                        Text("""
                            Deductibility has not been established for this request. \
                            Andemos will not state a tax treatment until it has been \
                            confirmed for the receiving entity.
                            """)
                        .andemosDisclosure()
                    }
                }

                Section {
                    let activation = GivingActivation.preview
                    // No Donate button that looks as if it works: an example
                    // can never take a gift, and real giving isn't open.
                    Label("Donating isn’t available in test builds", systemImage: "nosign")
                        .font(.andemos(.body).weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("funding.donateUnavailable")

                    if !activation.isOpen {
                        // Giving opens only when every party with authority
                        // over it has said yes; the app can't say it for them.
                        Text("Giving opens when each of these has said yes. Nothing will be charged in this preview.")
                            .andemosDisclosure()
                        ForEach(activation.waitingOn) { authority in
                            Label(authority.title, systemImage: "clock")
                                .font(.andemos(.footnote))
                        }
                    }
                }
            }
            .andemosListBackground()
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    private var calculatorSection: some View {
        Section {
            HStack(spacing: AndemosSpacing.small) {
                ForEach(presets, id: \.self) { preset in
                    Button {
                        amountCents = preset
                    } label: {
                        Text(money(preset))
                            .font(.andemos(.subheadline).weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AndemosSpacing.small)
                            .background(
                                amountCents == preset ? AndemosColors.accent : AndemosColors.accent.opacity(0.1),
                                in: RoundedRectangle(cornerRadius: AndemosRadius.small - 4)
                            )
                            .foregroundStyle(amountCents == preset ? AndemosColors.onAccent : AndemosColors.accent)
                    }
                    .buttonStyle(.plain)
                }
            }

            Stepper(value: $amountCents, in: 100...1_000_000, step: 100) {
                LabeledContent("Gift", value: money(amountCents))
            }

            Toggle("Cover the fee, so the beneficiary receives the whole gift", isOn: $coversFee)

            if let quote {
                LabeledContent("You would pay", value: money(quote.totalCents))
                LabeledContent("Platform fee (\(feePercentage))", value: money(quote.platformFeeCents))
                LabeledContent("To the beneficiary", value: money(quote.beneficiaryCents))
                    .fontWeight(.semibold)
            }
        } header: {
            Text("See the split before you decide")
        } footer: {
            Text(quote?.disposition.donorExplanation ?? request.feeDisposition.donorExplanation)
                .font(.andemos(.footnote))
        }
    }

    private func money(_ cents: Int64) -> String {
        MoneyFormatter.string(cents: cents, currencyCode: request.currencyCode)
    }

    private var feePercentage: String {
        (Double(request.feeBasisPoints) / 10_000).formatted(
            .percent.precision(.fractionLength(0...2))
        )
    }
}

#Preview("Give") {
    NavigationStack {
        GivingView()
    }
}

#Preview("Funding details") {
    FundingDetailView(request: SampleContent.fundingRequests[0])
}
