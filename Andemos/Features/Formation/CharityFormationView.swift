//
//  CharityFormationView.swift
//  Andemos
//
//  Formation 05 · Charity — the works of mercy, Catholic social teaching, and
//  a directory of Catholic charities.
//

import SwiftUI

struct CharityFormationView: View {
    private let theme = FormationTheme.charity

    @State private var mercyKind: WorkOfMercy.Kind = .corporal

    private var works: [WorkOfMercy] {
        CharityStudy.worksOfMercy.filter { $0.kind == mercyKind }
    }

    var body: some View {
        FormationPage(title: theme.title) {
            FormationHero(theme: theme, tagline: "God is love, and whoever remains in love remains in God")
            StudyStatusNote()

            StudyBlock(eyebrow: "The greatest virtue", title: "Love that acts", tint: theme.tint) {
                StudyParagraphs(paragraphs: CharityStudy.introduction, citation: CharityStudy.introductionCitation)
            }

            worksBlock

            FormationOrnament()

            StudyBlock(eyebrow: "Catholic social teaching", title: "Seven themes", tint: theme.tint) {
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(Array(CharityStudy.themes.enumerated()), id: \.element.id) { offset, item in
                        NavigationLink {
                            SocialTeachingThemeView(item: item, number: offset + 1)
                        } label: {
                            FormationLinkRow(title: .verbatim(item.title), detail: .verbatim(item.summary), symbol: item.symbolName, tint: theme.tint)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            StudyBlock(eyebrow: "Principles", title: "How society should be ordered", tint: theme.tint) {
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(Array(CharityStudy.principles.enumerated()), id: \.element.id) { offset, principle in
                        ExpandableStudySection(section: principle, tint: theme.tint, index: offset + 1)
                    }
                }
            }

            StudyBlock(eyebrow: "Scripture", title: "Where charity is taught", tint: theme.tint) {
                ScripturePassageList(passages: CharityStudy.keyPassages, tint: theme.tint)
            }

            organizationsBlock

            StudyBlock(eyebrow: "Make it yours", title: "Add to your rule of life", tint: theme.tint) {
                SuggestedPracticeList(practices: CharityStudy.practices, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Self-review", title: "Test your understanding", tint: theme.tint) {
                StudyCardDeck(cards: CharityStudy.cards, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: theme.tint) {
                StudySourcesList(sources: CharityStudy.sources, tint: theme.tint)
            }
        }
    }

    // MARK: - Works of mercy

    private var worksBlock: some View {
        StudyBlock(eyebrow: "Fourteen works", title: "The works of mercy", tint: theme.tint) {
            Picker("Kind", selection: $mercyKind) {
                Text("Corporal").tag(WorkOfMercy.Kind.corporal)
                Text("Spiritual").tag(WorkOfMercy.Kind.spiritual)
            }
            .pickerStyle(.segmented)

            Text(mercyKind == .corporal
                 ? "Works that meet the bodily needs of our neighbor."
                 : "Works that meet the spiritual needs of our neighbor.")
            .andemosSupporting()

            HorizontalShelf {
                ForEach(Array(works.enumerated()), id: \.element.id) { offset, work in
                    ShelfCard(width: 230, tint: theme.tint) {
                        Text("\(offset + 1)")
                            .font(.andemosSerif(.title2).weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(LinearGradient(colors: theme.heroColors, startPoint: .top, endPoint: .bottom), in: Circle())
                        Text(work.title).font(.andemos(.headline))
                        Text(work.example)
                            .font(.andemos(.subheadline))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if let scripture = work.scripture {
                            Label(scripture, systemImage: "book")
                                .font(.andemos(.caption).weight(.semibold))
                                .foregroundStyle(theme.tint)
                        }
                    }
                }
            }
            CitationLabel(text: CharityStudy.worksCitation)
        }
    }

    // MARK: - Organizations

    private var organizationsBlock: some View {
        let organizations = OrganizationDirectory.organizations(in: .charity)

        return StudyBlock(eyebrow: "Serve and give", title: "Catholic charities", tint: theme.tint) {
            VStack(spacing: AndemosSpacing.small) {
                ForEach(organizations.prefix(3)) { organization in
                    NavigationLink {
                        OrganizationDetailView(organization: organization, theme: theme)
                    } label: {
                        OrganizationRow(organization: organization, tint: theme.tint)
                    }
                    .buttonStyle(.plain)
                }
            }
            NavigationLink {
                OrganizationDirectoryView(area: .charity, theme: theme)
            } label: {
                Label("Search all \(organizations.count) charities", systemImage: "magnifyingglass")
                    .font(.andemos(.body).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.standard)
                    .background(theme.tint, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            OrganizationDisclosureLine()
        }
    }
}

// MARK: - Social teaching theme

struct SocialTeachingThemeView: View {
    let item: SocialTeachingTheme
    let number: Int

    private let theme = FormationTheme.charity

    var body: some View {
        FormationPage(title: item.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "Social teaching · Theme \(number) of \(CharityStudy.themes.count)",
                title: item.title,
                symbol: item.symbolName
            )

            StudyStatusNote()

            HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                Capsule().fill(theme.tint).frame(width: 4)
                Text(item.summary)
                    .font(.andemosSerif(.title3))
                    .fixedSize(horizontal: false, vertical: true)
            }

            StudyBlock(eyebrow: "Understanding", title: "What the Church teaches", tint: theme.tint) {
                StudyParagraphs(paragraphs: item.explanation)
            }

            StudyBlock(eyebrow: "In practice", title: "Living it this week", tint: theme.tint) {
                StudyBulletList(items: item.inPractice, tint: theme.tint, symbol: "arrow.right", symbolScale: .caption.weight(.bold))
            }

            StudyBlock(eyebrow: "Drafted from", title: "Citations", tint: theme.tint) {
                FlowLayout(spacing: AndemosSpacing.small) {
                    ForEach(item.citations, id: \.self) { citation in
                        CitationLabel(text: citation)
                    }
                }
            }
        }
    }
}
