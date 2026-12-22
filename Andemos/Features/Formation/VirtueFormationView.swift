//
//  VirtueFormationView.swift
//  Andemos
//
//  Formation 03 · Virtue — the virtues as the Church presents them, with the
//  capital sins they answer, the fruits of the Spirit, and the Beatitudes.
//

import SwiftUI

struct VirtueFormationView: View {
    private let theme = FormationTheme.virtue

    @State private var query = ""

    private var isSearching: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        FormationPage(title: theme.title) {
            if isSearching {
                searchResults
            } else {
                content
            }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Search virtues, vices, or areas of life")
    }

    // MARK: - Search

    @ViewBuilder
    private var searchResults: some View {
        let results = VirtueCatalog.search(query)

        if results.isEmpty {
            ContentUnavailableView.search(text: query)
        } else {
            Text("\(results.count) virtues", comment: "Number of virtues matching a search.")
                .andemosEyebrow()
            VStack(spacing: AndemosSpacing.small) {
                ForEach(results) { virtue in
                    VirtueLink(virtue: virtue)
                }
            }
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        FormationHero(theme: theme, tagline: "An habitual and firm disposition to do the good")
        StudyStatusNote()

        definitionCard

        if let today = VirtueCatalog.virtue(for: AndemosClock.now) {
            StudyBlock(eyebrow: "Consider today", title: "Virtue of the day", tint: theme.tint) {
                NavigationLink {
                    VirtueDetailView(virtue: today)
                } label: {
                    virtueOfTheDay(today)
                }
                .buttonStyle(.plain)
            }
        }

        StudyBlock(eyebrow: "\(VirtueCatalog.all.count) virtues in four families", title: "Explore the virtues", tint: theme.tint) {
            VStack(spacing: AndemosSpacing.small) {
                ForEach(VirtueFamily.allCases) { family in
                    NavigationLink {
                        VirtueFamilyView(family: family)
                    } label: {
                        FormationLinkRow(
                            title: .verbatim(family.title),
                            detail: .verbatim(family.subtitle),
                            symbol: family.symbolName,
                            tint: theme.tint,
                            trailing: "\(VirtueCatalog.virtues(in: family).count)"
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }

        FormationOrnament()

        capitalSinsBlock
        fruitsBlock
        beatitudesBlock

        StudyBlock(eyebrow: "Self-review", title: "Test your understanding", tint: theme.tint) {
            StudyCardDeck(cards: VirtueCatalog.reviewCards, tint: theme.tint)
        }

        StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: theme.tint) {
            StudySourcesList(sources: VirtueCatalog.sources, tint: theme.tint)
        }
    }

    private var definitionCard: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Image(systemName: "quote.opening")
                .font(.andemos(.title2))
                .opacity(0.6)
                .accessibilityHidden(true)
            Text(VirtueCatalog.definitionOfVirtue)
                .font(.andemosSerif(.title3))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            Label(VirtueCatalog.definitionCitation, systemImage: "book.closed")
                .font(.andemos(.footnote).weight(.medium))
                .opacity(0.85)
        }
        .foregroundStyle(.white)
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
        )
        .accessibilityElement(children: .combine)
    }

    private func virtueOfTheDay(_ virtue: Virtue) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack(alignment: .firstTextBaseline) {
                Text(virtue.name)
                    .font(.andemosSerif(.title))
                Text(virtue.latinName)
                    .font(.andemosSerif(.subheadline).italic())
                    .foregroundStyle(.secondary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            FormationChip(text: .verbatim(virtue.belongsTo ?? virtue.family.title), symbol: virtue.family.symbolName, tint: theme.tint)
            Text(virtue.definition)
                .font(.andemos(.subheadline))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if let example = virtue.examples.first {
                Text("Today, perhaps: \(example)")
                    .font(.andemos(.subheadline).weight(.medium))
                    .foregroundStyle(theme.tint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(AndemosSpacing.standard)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.large).strokeBorder(theme.tint.opacity(0.35), lineWidth: 1)
        }
        .contentShape(Rectangle())
    }

    // MARK: - Capital sins

    private var capitalSinsBlock: some View {
        StudyBlock(eyebrow: "Remedies", title: "The capital sins and their contrary virtues", tint: theme.tint) {
            VStack(spacing: AndemosSpacing.small) {
                ForEach(VirtueCatalog.capitalSinRemedies) { remedy in
                    if let virtue = VirtueCatalog.virtue(id: remedy.virtueID) {
                        NavigationLink {
                            VirtueDetailView(virtue: virtue)
                        } label: {
                            remedyRow(remedy, virtue: virtue)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            AndemosInfoLine("A traditional pairing, not a Catechism list.", label: "About these pairings", title: "About these pairings") {
                AndemosInfoSection("Where the pairings come from", symbol: "books.vertical",
                    "Pairing each capital sin with a contrary virtue is a long tradition of Christian moral teaching.",
                    "It is not a list the Catechism itself sets out.")
                AndemosInfoWhy(.teachingIsReviewed, "Andemos says where an idea comes from, so a tradition is never passed off as the Catechism’s own words.")
            }
            CitationLabel(text: VirtueCatalog.capitalSinCitation)
        }
    }

    private func remedyRow(_ remedy: CapitalSinRemedy, virtue: Virtue) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack(spacing: AndemosSpacing.small) {
                Text(remedy.sin)
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(AndemosColors.danger)
                Image(systemName: "arrow.right")
                    .font(.andemos(.caption).weight(.bold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Text(virtue.name)
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(theme.tint)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            Text(remedy.explanation)
                .font(.andemos(.footnote))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.small).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(remedy.sin), answered by \(virtue.name). \(remedy.explanation)")
    }

    // MARK: - Fruits and Beatitudes

    private var fruitsBlock: some View {
        StudyBlock(eyebrow: "Galatians 5", title: "The twelve fruits of the Spirit", tint: theme.tint) {
            HorizontalShelf(spacing: AndemosSpacing.small) {
                ForEach(Array(VirtueCatalog.fruits.enumerated()), id: \.element.id) { offset, fruit in
                    ShelfCard(width: 170, tint: theme.tint, filled: true) {
                        HStack {
                            Image(systemName: "leaf.fill")
                                .foregroundStyle(theme.tint)
                            Spacer()
                            Text("\(offset + 1) of 12")
                                .font(.andemos(.caption2).weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        Text(fruit.name).font(.andemosSerif(.title3))
                        Text(fruit.meaning)
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            CitationLabel(text: VirtueCatalog.fruitsCitation)
        }
    }

    private var beatitudesBlock: some View {
        StudyBlock(eyebrow: "The Sermon on the Mount", title: "The Beatitudes", tint: theme.tint) {
            Text(VirtueCatalog.beatitudesNote).andemosBody()
            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                ForEach(Array(VirtueCatalog.beatitudes.enumerated()), id: \.element.id) { offset, beatitude in
                    HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.medium) {
                        Text(romanNumeral(offset + 1))
                            .font(.andemosSerif(.footnote).weight(.bold))
                            .foregroundStyle(AndemosColors.brass)
                            .frame(width: 30, alignment: .leading)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(beatitude.text)
                                .font(.andemosSerif(.body))
                                .fixedSize(horizontal: false, vertical: true)
                            Text(beatitude.reference)
                                .font(.andemos(.caption).weight(.semibold))
                                .foregroundStyle(AndemosColors.mutedText)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(AndemosSpacing.standard)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.large).strokeBorder(AndemosColors.hairline, lineWidth: 1)
            }
            CitationLabel(text: VirtueCatalog.beatitudesCitation)
        }
    }

    private func romanNumeral(_ number: Int) -> String {
        ["I", "II", "III", "IV", "V", "VI", "VII", "VIII"][max(0, min(number - 1, 7))]
    }
}

// MARK: - Family

struct VirtueFamilyView: View {
    let family: VirtueFamily

    private let theme = FormationTheme.virtue

    /// Human virtues are grouped under the cardinal virtue they belong to.
    private var groups: [(title: String?, virtues: [Virtue])] {
        let virtues = VirtueCatalog.virtues(in: family)
        guard family == .human else { return [(nil, virtues)] }

        var order: [String] = []
        var byGroup: [String: [Virtue]] = [:]
        for virtue in virtues {
            let key = virtue.belongsTo ?? "Other"
            if byGroup[key] == nil { order.append(key) }
            byGroup[key, default: []].append(virtue)
        }
        return order.map { ($0, byGroup[$0] ?? []) }
    }

    var body: some View {
        FormationPage(title: family.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "Virtue",
                title: family.title,
                subtitle: family.subtitle,
                symbol: family.symbolName
            )

            StudyParagraphs(paragraphs: [family.overview], citation: family.citation)

            ForEach(groups, id: \.title) { group in
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    if let title = group.title {
                        Text(title)
                            .font(.andemos(.headline))
                            .foregroundStyle(theme.tint)
                            .padding(.top, AndemosSpacing.small)
                    }
                    ForEach(group.virtues) { virtue in
                        VirtueLink(virtue: virtue)
                    }
                }
            }
        }
    }
}

/// A row that opens one virtue.
struct VirtueLink: View {
    let virtue: Virtue

    var body: some View {
        NavigationLink {
            VirtueDetailView(virtue: virtue)
        } label: {
            HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                Text(String(virtue.name.prefix(1)))
                    .font(.andemosSerif(.title2))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        LinearGradient(colors: FormationTheme.virtue.heroColors, startPoint: .top, endPoint: .bottom),
                        in: RoundedRectangle(cornerRadius: AndemosRadius.small - 2)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.small) {
                        Text(virtue.name).font(.andemos(.body).weight(.semibold)).foregroundStyle(.primary)
                        Text(virtue.latinName)
                            .font(.andemosSerif(.footnote).italic())
                            .foregroundStyle(.secondary)
                    }
                    Text(virtue.definition)
                        .font(.andemos(.footnote))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .padding(AndemosSpacing.medium)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Detail

struct VirtueDetailView: View {
    let virtue: Virtue

    private let theme = FormationTheme.virtue

    private var remedies: [CapitalSinRemedy] {
        VirtueCatalog.capitalSinRemedies.filter { $0.virtueID == virtue.id }
    }

    var body: some View {
        FormationPage(title: virtue.name) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: virtue.belongsTo ?? virtue.family.title,
                title: virtue.name,
                subtitle: virtue.latinName,
                symbol: virtue.family.symbolName
            )

            StudyStatusNote()

            HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                Capsule().fill(theme.tint).frame(width: 4)
                Text(virtue.definition)
                    .font(.andemosSerif(.title3))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)

            StudyBlock(eyebrow: "Understanding", title: "What it is", tint: theme.tint) {
                StudyParagraphs(paragraphs: virtue.description)
            }

            StudyBlock(eyebrow: "Scope", title: "What it governs", tint: theme.tint) {
                StudyBulletList(items: virtue.covers, tint: theme.tint, symbol: "checkmark", symbolScale: .caption.weight(.bold))
            }

            StudyBlock(eyebrow: "In ordinary life", title: "What it looks like", tint: theme.tint) {
                HorizontalShelf {
                    ForEach(Array(virtue.examples.enumerated()), id: \.offset) { offset, example in
                        ShelfCard(width: 240, tint: AndemosColors.brass, filled: true) {
                            Image(systemName: "sparkle").foregroundStyle(AndemosColors.brass)
                            Text(example)
                                .font(.andemosSerif(.body))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

            StudyBlock(eyebrow: "Watch for", title: "What opposes it", tint: AndemosColors.danger) {
                StudyBulletList(items: virtue.opposedBy, tint: AndemosColors.danger, symbol: "xmark", symbolScale: .caption.weight(.bold))
            }

            if !remedies.isEmpty {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    ForEach(remedies) { remedy in
                        Label("The tradition sets \(virtue.name.lowercased()) against \(remedy.sin.lowercased()).", systemImage: "arrow.left.arrow.right")
                            .font(.andemos(.subheadline).weight(.medium))
                            .foregroundStyle(theme.tint)
                        Text(remedy.explanation).andemosSupporting()
                    }
                }
                .padding(AndemosSpacing.standard)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.tint.opacity(0.06), in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
            }

            StudyBlock(eyebrow: "Scripture", title: "Where to read", tint: theme.tint) {
                FlowLayout(spacing: AndemosSpacing.small) {
                    // Each passage opens in full, in the Douay-Rheims.
                    ForEach(virtue.scripture, id: \.self) { reference in
                        if let url = CitationLabel.url(for: reference) {
                            Link(destination: url) {
                                FormationChip(text: .verbatim(reference), symbol: "book", tint: theme.tint)
                            }
                            .accessibilityHint("Opens the passage")
                        } else {
                            FormationChip(text: .verbatim(reference), symbol: "book", tint: theme.tint)
                        }
                    }
                }
            }

            if let practice = virtue.practice {
                StudyBlock(eyebrow: "Make it yours", title: "A practice to try", tint: theme.tint) {
                    SuggestedPracticeList(practices: [practice], tint: theme.tint)
                }
            }

            StudyBlock(eyebrow: "Drafted from", title: "Citations", tint: theme.tint) {
                FlowLayout(spacing: AndemosSpacing.small) {
                    ForEach(virtue.citations, id: \.self) { citation in
                        CitationLabel(text: citation)
                    }
                }
            }
        }
    }
}
