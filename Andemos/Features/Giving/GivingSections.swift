//
//  GivingSections.swift
//  Andemos
//
//  The Give tab's teaching, plan, collections, and gifts beyond money.
//  Teaching comes first: why we give, before where.
//

import SwiftUI

/// "Why we give": the Church's teaching, calm and short, with its sources.
struct WhyWeGiveBlock: View {
    var body: some View {
        StudyBlock(eyebrow: "Teaching first", title: "Why we give", tint: FormationTheme.charity.tint) {
            StudyParagraphs(paragraphs: [
                String(localized: "Everything we have is a gift from God. Giving is how we thank him, and how we love our neighbor as Christ loves us."),
                String(localized: "The Church asks each of us to help provide for her needs, each according to our means (CCC 2043)."),
                String(localized: "Love for the poor is part of the Church’s constant tradition. Giving to them is a work of justice pleasing to God (CCC 2443–2449)."),
                String(localized: "Jesus asks us to give in secret: “Do not let your left hand know what your right is doing” (Matthew 6:3–4)."),
                String(localized: "He praised the widow’s two small coins above the gifts of the rich, because she gave from her want (Mark 12:41–44). What matters is the heart, not the size."),
                String(localized: "The U.S. bishops call this stewardship: to receive God’s gifts gratefully, cultivate them responsibly, share them lovingly in justice with others, and return them with increase to the Lord.")
            ], citation: GivingTeaching.citation)
            ParishSourcesList(sources: [GivingTeaching.stewardship])
        }
    }
}

/// The reader's own plan, record, and Lent — private, on this device.
struct GivingPlanLinks: View {
    var body: some View {
        let plan = GivingStore.plan()
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            NavigationLink {
                GivingPlanView()
            } label: {
                FormationLinkRow(
                    title: "Your giving plan",
                    detail: plan.amountPerPeriodCents > 0
                        ? "\(MoneyFormatter.string(cents: plan.amountPerPeriodCents, currencyCode: plan.currencyCode)) \(plan.period.title.lowercased()) · reminders · Lent"
                        : "A share or an amount, where it goes, reminders, and Lent",
                    symbol: "list.bullet.clipboard",
                    tint: FormationTheme.charity.tint
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("giving.plan")

            NavigationLink {
                GiftRecordsView()
            } label: {
                FormationLinkRow(
                    title: "Gifts made elsewhere",
                    detail: "A private record for tax receipts, exportable as CSV",
                    symbol: "doc.text",
                    tint: FormationTheme.charity.tint
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("giving.records")

            Label("Only you can see your plan and record.", systemImage: "lock")
                .font(.andemos(.footnote))
                .foregroundStyle(AndemosColors.mutedText)
        }
    }
}

/// The Church's national collections and when they next fall.
struct ChurchCollectionsBlock: View {
    var body: some View {
        StudyBlock(eyebrow: "The Church’s collections", title: "Coming collections", tint: FormationTheme.charity.tint) {
            let today = Date()
            let collections = GivingDestinations.collections
                .compactMap { collection in collection.nextDate(from: today).map { (collection, $0) } }
                .sorted { $0.1 < $1.1 }
            ForEach(collections, id: \.0.id) { collection, date in
                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Text(collection.name).font(.andemos(.body).weight(.semibold)).fixedSize(horizontal: false, vertical: true)
                    Text(date.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
                        .font(.andemos(.subheadline))
                        .foregroundStyle(AndemosColors.accent)
                    Text(collection.summary).andemosSupporting()
                    Link(destination: collection.url) {
                        Label(collection.url.host() ?? "", systemImage: "arrow.up.right.square")
                            .font(.andemos(.footnote).weight(.medium))
                    }
                    .tint(AndemosColors.accent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if collection.id != collections.last?.0.id { Divider() }
            }
            Text("National dates in the United States. Some dioceses move a collection, so check your bulletin. Your diocese’s own appeal is set by your bishop.")
                .andemosDisclosure()
            ParishSourcesList(sources: [GivingDestinations.scheduleSource])
        }
    }
}

/// Gifts that need no money: the pantry, time, and the works of mercy.
struct BeyondMoneyBlock: View {
    let parish: ParishReference?

    var body: some View {
        StudyBlock(eyebrow: "Beyond money", title: "Gifts of things and time", tint: FormationTheme.charity.tint) {
            pantry

            NavigationLink {
                ParishVolunteerListView(parish: parish)
            } label: {
                FormationLinkRow(
                    title: "Give your time",
                    detail: "Volunteer at your parish, or with Catholic programs near home",
                    symbol: "hands.sparkles",
                    tint: FormationTheme.charity.tint
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("giving.volunteer")

            NavigationLink {
                WorksOfMercyThisWeekView()
            } label: {
                FormationLinkRow(
                    title: "The works of mercy this week",
                    detail: "Fourteen ways to give, most needing no money at all",
                    symbol: "heart",
                    tint: FormationTheme.charity.tint
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("giving.worksOfMercy")
        }
    }

    @ViewBuilder
    private var pantry: some View {
        if let parish {
            let office = ParishOffice.office(for: parish)
            if !office.pantryNeeds.isEmpty {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Label("\(parish.name) pantry needs", systemImage: "basket")
                        .font(.andemos(.body).weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    StudyBulletList(items: office.pantryNeeds, tint: FormationTheme.charity.tint)
                    if office.isSample {
                        Label("Sample list", systemImage: "testtube.2")
                            .font(.andemos(.caption).weight(.medium))
                            .foregroundStyle(AndemosColors.warning)
                    }
                    Text("Bring them to Mass or the parish office. Ask first about fresh food.")
                        .andemosSupporting()
                }
                .padding(AndemosSpacing.medium)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                .overlay { RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1) }
            } else {
                Text("Your parish hasn’t published a pantry list. Ask the office what it needs.").andemosSupporting()
            }
        } else {
            Text("Choose a home parish to see its pantry list here.").andemosSupporting()
        }
    }
}

/// The parish's volunteer needs, and service beyond the parish.
struct ParishVolunteerListView: View {
    let parish: ParishReference?

    var body: some View {
        FormationPage(title: String(localized: "Give your time")) {
            if let parish {
                let opportunities = SampleContent.volunteerOpportunities(for: parish.id)
                StudyBlock(eyebrow: "Your parish", title: .verbatim(parish.name), tint: FormationTheme.charity.tint) {
                    if opportunities.isEmpty {
                        Text("No volunteer needs published right now.").andemosSupporting()
                    }
                    ForEach(opportunities) { opportunity in
                        NavigationLink {
                            VolunteerDetailView(opportunity: opportunity)
                        } label: {
                            VolunteerRow(opportunity: opportunity)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            StudyBlock(eyebrow: "Beyond the parish", title: "Catholic volunteer programs", tint: FormationTheme.charity.tint) {
                NavigationLink {
                    VolunteerProgramsView()
                } label: {
                    FormationLinkRow(
                        title: "Serve beyond your parish",
                        detail: "Catholic volunteer programs near home and for a year or more",
                        symbol: "hands.sparkles",
                        tint: FormationTheme.charity.tint,
                        trailing: "\(VolunteerProgramsView.programs.count)"
                    )
                }
                .buttonStyle(.plain)
            }
            Text("Andemos never counts your hours. Serving is its own reward.")
                .andemosDisclosure()
        }
    }
}

/// The fourteen works of mercy, each with one way to live it this week.
struct WorksOfMercyThisWeekView: View {
    private let theme = FormationTheme.charity

    var body: some View {
        FormationPage(title: String(localized: "Works of mercy")) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: String(localized: "Give"),
                title: String(localized: "The works of mercy this week"),
                subtitle: String(localized: "Charitable actions by which we come to the aid of our neighbor in his spiritual and bodily necessities."),
                symbol: "heart"
            )
            CitationLabel(text: CharityStudy.worksCitation)

            works(.corporal, eyebrow: "For the body", title: "The corporal works of mercy")
            works(.spiritual, eyebrow: "For the soul", title: "The spiritual works of mercy")

            NavigationLink {
                CharityFormationView()
                    .environment(\.formationTopic, .charity)
            } label: {
                FormationLinkRow(
                    title: "Learn more about charity",
                    detail: "The works of mercy and Catholic social teaching",
                    symbol: "book",
                    tint: theme.tint
                )
            }
            .buttonStyle(.plain)

            Text("Ideas, not a checklist. Choose one, or none, and let it be quiet.")
                .andemosDisclosure()
        }
    }

    private func works(_ kind: WorkOfMercy.Kind, eyebrow: LocalizedStringResource, title: LocalizedStringResource) -> some View {
        StudyBlock(eyebrow: eyebrow, title: title, tint: theme.tint) {
            ForEach(CharityStudy.worksOfMercy.filter { $0.kind == kind }) { work in
                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Text(work.title).font(.andemos(.body).weight(.semibold))
                    Text(CharityStudy.thisWeek(work)).andemosBody()
                    if let scripture = work.scripture {
                        CitationLabel(text: scripture)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .contain)
            }
        }
    }
}
