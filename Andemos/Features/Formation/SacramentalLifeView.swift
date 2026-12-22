//
//  SacramentalLifeView.swift
//  Andemos
//
//  Formation 04 · Sacramental life — the seven sacraments as education and
//  preparation, never as achievements (Charter, Principle 2).
//

import SwiftUI

struct SacramentalLifeView: View {
    private let theme = FormationTheme.sacramentalLife

    /// One question from each sacrament, for a mixed review deck.
    private var reviewCards: [StudyCard] {
        Sacrament.allCases.compactMap { $0.study.cards.first }
    }

    var body: some View {
        FormationPage(title: theme.title) {
            FormationHero(theme: theme, tagline: "Efficacious signs of grace, instituted by Christ")
            StudyStatusNote()

            SacramentsProtectedLine()

            definitionCard

            ForEach(SacramentGroup.allCases) { group in
                StudyBlock(eyebrow: .verbatim(group.citation), title: .verbatim(group.title), tint: theme.tint) {
                    Text(group.summary).andemosBody()
                    VStack(spacing: AndemosSpacing.small) {
                        ForEach(Sacrament.sacraments(in: group)) { sacrament in
                            NavigationLink {
                                SacramentDetailView(sacrament: sacrament)
                            } label: {
                                sacramentCard(sacrament)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            FormationOrnament()

            StudyBlock(eyebrow: "Prepare", title: "Going to confession", tint: theme.tint) {
                NavigationLink {
                    ConfessionGuideView()
                } label: {
                    FormationLinkRow(
                        title: "Confession guide",
                        detail: "The steps of the rite and an examination of conscience. Nothing is stored.",
                        symbol: "arrow.uturn.backward.circle",
                        tint: theme.tint
                    )
                }
                .buttonStyle(.plain)
            }

            StudyBlock(eyebrow: "Self-review", title: "Test your understanding", tint: theme.tint) {
                StudyCardDeck(cards: reviewCards, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: theme.tint) {
                StudySourcesList(sources: Sacrament.sources, tint: theme.tint)
            }
        }
    }

    private var definitionCard: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Text("What is a sacrament?")
                .font(.andemos(.caption).weight(.semibold))
                .textCase(nil)
                .opacity(0.85)
            Text(Sacrament.definition)
                .font(.andemosSerif(.title3))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            Label(Sacrament.definitionCitation, systemImage: "book.closed")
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

    private func sacramentCard(_ sacrament: Sacrament) -> some View {
        let study = sacrament.study

        return HStack(spacing: AndemosSpacing.medium) {
            ZStack {
                ArchedOpening()
                    .fill(LinearGradient(colors: theme.heroColors, startPoint: .top, endPoint: .bottom))
                Image(systemName: study.symbolName)
                    .font(.andemos(.body).weight(.medium))
                    .foregroundStyle(.white)
                    .offset(y: 4)
            }
            .frame(width: 44, height: 58)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(sacrament.title)
                    .font(.andemos(.body).weight(.semibold))
                    .foregroundStyle(.primary)
                Text(study.tagline)
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(study.catechism)
                    .font(.andemos(.caption).weight(.semibold))
                    .foregroundStyle(theme.tint)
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
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Detail

struct SacramentDetailView: View {
    let sacrament: Sacrament

    private let theme = FormationTheme.sacramentalLife

    private var study: SacramentStudy { sacrament.study }

    var body: some View {
        FormationPage(title: sacrament.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: study.group.title,
                title: sacrament.title,
                subtitle: study.tagline,
                symbol: study.symbolName
            )

            StudyStatusNote()

            StudyBlock(eyebrow: "Understand", title: "What the sacrament is", tint: theme.tint) {
                StudyParagraphs(paragraphs: study.overview)
            }

            signCard

            VStack(spacing: AndemosSpacing.small) {
                roleCard(title: "Minister", symbol: "person.badge.shield.checkmark", text: .verbatim(study.minister))
                roleCard(title: "Who receives it", symbol: "person.crop.circle.badge.checkmark", text: .verbatim(study.recipient))
            }

            StudyBlock(eyebrow: "Grace", title: "Its effects", tint: theme.tint) {
                StudyBulletList(items: study.effects, tint: theme.tint, symbol: "sparkle", symbolScale: .caption)
            }

            StudyBlock(eyebrow: "Prepare", title: "How to prepare", tint: theme.tint) {
                NumberedSteps(
                    steps: study.preparation.enumerated().map { offset, text in
                        StudySection(title: "Step \(offset + 1)", paragraphs: [text])
                    },
                    tint: theme.tint
                )
                if sacrament == .penance {
                    NavigationLink {
                        ConfessionGuideView()
                    } label: {
                        FormationLinkRow(
                            title: "Open the Confession guide",
                            detail: "Steps of the rite and an examination of conscience",
                            symbol: "list.bullet.clipboard",
                            tint: theme.tint
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            StudyBlock(eyebrow: "Living it", title: "For the whole of life", tint: theme.tint) {
                StudyParagraphs(paragraphs: study.living)
            }

            StudyBlock(eyebrow: "Scripture", title: "Where to read", tint: theme.tint) {
                FlowLayout(spacing: AndemosSpacing.small) {
                    ForEach(study.scripture, id: \.self) { reference in
                        FormationChip(text: .verbatim(reference), symbol: "book", tint: theme.tint)
                    }
                }
            }

            StudyBlock(eyebrow: "Self-review", title: "Test your understanding", tint: theme.tint) {
                StudyCardDeck(cards: study.cards, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Find", title: "At your parish", tint: theme.tint) {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Parish schedules and contact").font(.andemos(.body).weight(.semibold))
                        Text("Published by the parish. See the Parish tab.")
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "mappin.and.ellipse").foregroundStyle(theme.tint)
                }
                .padding(AndemosSpacing.medium)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.tint.opacity(0.06), in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
            }

            StudyBlock(eyebrow: "Drafted from", title: "References", tint: theme.tint) {
                FlowLayout(spacing: AndemosSpacing.small) {
                    CitationLabel(text: study.catechism)
                    CitationLabel(text: study.canonLaw)
                }
                StudySourcesList(sources: Sacrament.sources, tint: theme.tint)
            }

            SacramentsProtectedLine()
        }
    }

    private var signCard: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Label("The sign", systemImage: study.symbolName)
                .font(.andemos(.caption).weight(.semibold))
                .textCase(nil)
                .opacity(0.85)
            Text(study.sign)
                .font(.andemosSerif(.title3))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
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

    private func roleCard(title: LocalizedStringResource, symbol: String, text: LocalizedStringResource) -> some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            Image(systemName: symbol)
                .font(.andemos(.title3))
                .foregroundStyle(theme.tint)
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text(title).andemosEyebrow()
                Text(text).andemosBody()
            }
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Confession guide

/// The steps of the rite and an examination of conscience.
///
/// Nothing is saved: the examination is questions on screen and nothing else
/// (Charter, Principle 5).
struct ConfessionGuideView: View {
    private let theme = FormationTheme.sacramentalLife

    var body: some View {
        FormationPage(title: "Confession guide") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "Sacramental life",
                title: "Going to confession",
                subtitle: "The sacrament of conversion, confession, and forgiveness.",
                symbol: "arrow.uturn.backward.circle"
            )

            Label("Nothing on this page is saved, sent, or analyzed.", systemImage: "lock.shield")
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(AndemosColors.success)
                .padding(AndemosSpacing.medium)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AndemosColors.success.opacity(0.08), in: RoundedRectangle(cornerRadius: AndemosRadius.small))

            StudyBlock(eyebrow: "\(ConfessionGuide.steps.count) steps", title: "The rite", tint: theme.tint) {
                NumberedSteps(steps: ConfessionGuide.steps, tint: theme.tint)
                CitationLabel(text: ConfessionGuide.stepsCitation)
            }

            if let contrition = PrayerLibrary.prayer(id: "prayer.act-of-contrition") {
                NavigationLink {
                    PrayerDetailView(prayer: contrition)
                } label: {
                    FormationLinkRow(
                        title: .verbatim(contrition.title),
                        detail: "A traditional prayer of sorrow to pray before absolution",
                        symbol: "heart.text.square",
                        tint: theme.tint
                    )
                }
                .buttonStyle(.plain)
            }

            FormationOrnament()

            StudyBlock(eyebrow: "Examination of conscience", title: "By the Ten Commandments", tint: theme.tint) {
                AndemosInfoLine("Prompts for reflection, not a checklist. Nothing is saved.", label: "About the examination", title: "About the examination") {
                    AndemosInfoSection("How to use it", symbol: "text.magnifyingglass",
                        .verbatim(ConfessionGuide.examinationNote))
                    AndemosInfoSection("Nothing is kept", symbol: "lock.shield",
                        "Nothing on this page is saved, sent, or analyzed.")
                    AndemosInfoWhy(.innerLifeIsYours, "An examination of conscience belongs to you and your confessor alone.")
                }
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(ConfessionGuide.examination) { section in
                        ExpandableStudySection(section: section, tint: theme.tint)
                    }
                }
            }

            Text("If it has been many years, simply say so. The priest will help you.")
                .font(.andemosSerif(.body).italic())
                .foregroundStyle(theme.tint)
                .frame(maxWidth: .infinity, alignment: .center)
                .multilineTextAlignment(.center)
        }
    }
}

/// The one line on the sacrament pages saying what Andemos does and never does,
/// with the whole commitment in its info sheet.
struct SacramentsProtectedLine: View {
    var body: some View {
        AndemosInfoLine(
            "Andemos helps you prepare. It never records a sacrament.",
            label: "About Andemos and the sacraments",
            title: "Andemos and the sacraments"
        ) {
            AndemosInfoSection("What Andemos does", symbol: "book",
                "Andemos can help you understand and prepare for the sacraments, and find them at a parish.")
            AndemosInfoSection("What Andemos never does", symbol: "hand.raised",
                "Andemos does not administer, verify, or record the reception of any sacrament.",
                "It makes no claim about whether a sacrament was received, or about anyone’s disposition to receive it.")
            AndemosInfoSection("Your own situation", symbol: "person.2",
                "Speak with a priest.")
            AndemosInfoWhy(.sacramentsAreProtected, "A sacrament is an encounter with Christ, not an achievement, so it is never counted, scored, or rewarded.")
        }
    }
}
