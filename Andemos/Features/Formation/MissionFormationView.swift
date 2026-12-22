//
//  MissionFormationView.swift
//  Andemos
//
//  Formation 06 · Mission — the Church's missionary nature, the dimensions of
//  evangelization, patrons of the missions, and Catholic mission organizations.
//

import SwiftUI

struct MissionFormationView: View {
    private let theme = FormationTheme.mission

    var body: some View {
        FormationPage(title: theme.title) {
            FormationHero(theme: theme, tagline: "Go, therefore, and make disciples of all nations")
            StudyStatusNote()

            MissionSundayCard(theme: theme)

            StudyBlock(eyebrow: "Sent", title: "Missionary by nature", tint: theme.tint) {
                StudyParagraphs(paragraphs: MissionStudy.introduction, citation: MissionStudy.introductionCitation)
            }

            StudyBlock(eyebrow: "Four dimensions", title: "How the Church evangelizes", tint: theme.tint) {
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(Array(MissionStudy.dimensions.enumerated()), id: \.element.id) { offset, dimension in
                        ExpandableStudySection(section: dimension, tint: theme.tint, index: offset + 1, isExpanded: offset == 0)
                    }
                }
            }

            FormationOrnament()

            patronsBlock
            organizationsBlock

            StudyBlock(eyebrow: "Make it yours", title: "Add to your rule of life", tint: theme.tint) {
                SuggestedPracticeList(practices: MissionStudy.practices, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Self-review", title: "Test your understanding", tint: theme.tint) {
                StudyCardDeck(cards: MissionStudy.cards, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: theme.tint) {
                StudySourcesList(sources: MissionStudy.sources, tint: theme.tint)
            }
        }
    }

    // MARK: - Patrons

    private var patronsBlock: some View {
        StudyBlock(eyebrow: "Witnesses", title: "Patrons of the missions", tint: theme.tint) {
            HorizontalShelf {
                ForEach(MissionStudy.patrons) { patron in
                    // Each patron opens their life in the Cloud of Witnesses.
                    if let saint = Self.profile(for: patron) {
                        NavigationLink {
                            SaintDetailView(saint: saint)
                        } label: {
                            patronCard(patron)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Opens their story")
                    } else {
                        patronCard(patron)
                    }
                }
            }
        }
    }

    /// The library's profile for a patron: "St. Francis Xavier" is "Saint
    /// Francis Xavier" there, "Bl." is "Blessed".
    static func profile(for patron: MissionPatron) -> SaintProfile? {
        let name = patron.name
            .replacingOccurrences(of: "St. ", with: "Saint ")
            .replacingOccurrences(of: "Bl. ", with: "Blessed ")
        return SaintLibrary.all.first { $0.name == name }
            ?? SaintLibrary.all.first { $0.name.hasPrefix(name) }
            // "Saint Paul the Apostle" is "Saint Paul" in the library.
            ?? SaintLibrary.all
                .filter { name.hasPrefix($0.name + " ") }
                .max { $0.name.count < $1.name.count }
    }

    private func patronCard(_ patron: MissionPatron) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            ZStack {
                ArchedOpening()
                    .fill(LinearGradient(colors: theme.heroColors, startPoint: .top, endPoint: .bottom))
                LatinCross(thickness: 0.28, transomPosition: 0.32)
                    .fill(AndemosColors.brass)
                    .frame(width: 16, height: 26)
                    .offset(y: 6)
            }
            .frame(width: 48, height: 64)
            .accessibilityHidden(true)

            Text(patron.name)
                .font(.andemosSerif(.title3))
                .fixedSize(horizontal: false, vertical: true)
            Text(patron.years)
                .font(.andemos(.caption).weight(.semibold))
                .foregroundStyle(.secondary)
            Label("Feast: \(patron.feast)", systemImage: "calendar")
                .font(.andemos(.caption).weight(.semibold))
                .foregroundStyle(theme.tint)
            Text(patron.summary)
                .font(.andemos(.footnote))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, minHeight: 300, alignment: .topLeading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.large).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Organizations

    private var organizationsBlock: some View {
        let organizations = OrganizationDirectory.organizations(in: .mission)

        return StudyBlock(eyebrow: "Go, give, pray", title: "Mission organizations", tint: theme.tint) {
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
                OrganizationDirectoryView(area: .mission, theme: theme)
            } label: {
                Label("Search all \(organizations.count) mission organizations", systemImage: "magnifyingglass")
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

/// The next World Mission Sunday, with a countdown.
struct MissionSundayCard: View {
    let theme: FormationTheme

    private var today: Date { Calendar.current.startOfDay(for: AndemosClock.now) }

    var body: some View {
        if let sunday = MissionStudy.nextWorldMissionSunday(after: AndemosClock.now) {
            let days = Calendar.current.dateComponents([.day], from: today, to: Calendar.current.startOfDay(for: sunday)).day ?? 0

            HStack(alignment: .center, spacing: AndemosSpacing.large) {
                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Text("World Mission Sunday")
                        .font(.andemos(.caption).weight(.semibold))
                        .textCase(nil)
                        .opacity(0.85)
                    Text(sunday.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
                        .font(.andemosSerif(.title3))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("The second-to-last Sunday of October, when the whole Church prays and gives for the missions.")
                        .font(.andemos(.footnote))
                        .opacity(0.85)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                VStack(spacing: 0) {
                    Text(days == 0 ? "Today" : "\(days)")
                        .font(.andemosSerif(days == 0 ? .title2 : .largeTitle).weight(.semibold))
                        .monospacedDigit()
                    if days != 0 {
                        Text(days == 1 ? "day" : "days")
                            .font(.andemos(.caption).weight(.semibold))
                            .opacity(0.85)
                    }
                }
                .frame(width: 84, height: 84)
                .background(.white.opacity(0.15), in: Circle())
            }
            .foregroundStyle(.white)
            .padding(AndemosSpacing.large)
            .background(
                LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
            )
            .accessibilityElement(children: .combine)
        }
    }
}
