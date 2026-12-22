//
//  TodayInTheChurch.swift
//  Andemos
//
//  Home's first moment: today in the Church. One stained-glass pane in the
//  day's own color — gold-edged on solemnities — with the season, the day,
//  what the priest wears, and the day's Scripture written out, ready to pray.
//  Beneath it, the prayer of this hour and today's witness side by side.
//
//  Nothing here is new content: the day comes from the calendar, the verse
//  from the reviewed daily invitations, the saint from the Cloud of
//  Witnesses. Only how they are shown has changed.
//

import SwiftUI

extension LiturgicalOccasion {
    /// The sign the day's pane carries: the dove at Pentecost, the cross in
    /// Lent and the Triduum, the Holy Name through Christmas, and the Chi-Rho
    /// — Christ, who comes and is risen — in Advent, Easter, and the year.
    var sacredSymbol: SacredSymbol {
        switch self {
        case .pentecost: .dove
        case .lent, .ashWednesday, .laetareSunday, .palmSunday, .holyThursday, .goodFriday, .holySaturday, .allSouls: .cross
        case .christmasDay, .christmasSeason: .ihs
        case .advent, .gaudeteSunday, .easterSeason, .easterSunday, .ordinaryTime, .solemnity: .chiRho
        }
    }
}

/// The day in the Church, with its Scripture, on stained glass.
struct TodayInTheChurchHero: View {
    let day: LiturgicalDay
    let invitation: DailyInvitation?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let theme = LiturgicalTheme.resolve(day.color)
        let ink = theme.onEmphasisSurface

        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            HStack(alignment: .top) {
                Text(day.seasonLine)
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(ink.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: AndemosSpacing.small)
                CandleGlow(size: 34)
                    .padding(.top, -6)
            }

            HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.medium) {
                if !dynamicTypeSize.isAccessibilitySize {
                    SacredMark(day.occasion.sacredSymbol, size: 26, relativeTo: .title)
                        .foregroundStyle(LiturgicalTheme.haloGold)
                        .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 4 }
                }
                Text(day.title)
                    .font(.andemosSerif(.largeTitle))
                    .foregroundStyle(ink)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // The rank in plain words, and the vestment's own color beside
            // its name, so the meaning never rests on color alone.
            FlowLayout(spacing: AndemosSpacing.small) {
                if day.rank >= .memorial, day.rank != .sunday {
                    capsule(day.plainRankTitle, ink: ink)
                }
                HStack(spacing: AndemosSpacing.small) {
                    let vestment = LiturgicalTheme.resolve(day.color)
                    Circle()
                        .fill(vestment.vestment)
                        .overlay {
                            Circle().strokeBorder(LiturgicalTheme.haloGold, lineWidth: vestment.vestmentNeedsOutline ? 1 : 0)
                        }
                        .frame(width: 10, height: 10)
                    Text(day.color.vestmentPhrase)
                }
                .font(.andemos(.footnote).weight(.medium))
                .foregroundStyle(ink.opacity(0.9))
                .padding(.horizontal, AndemosSpacing.medium)
                .padding(.vertical, 6)
                .background(ink.opacity(0.1), in: Capsule())
            }

            if let invitation {
                GoldRule()
                    .padding(.vertical, AndemosSpacing.xSmall)

                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(invitation.headline)
                        .font(.andemosSerif(.title2))
                        .foregroundStyle(ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if let passage = invitation.passageText {
                        Text(passage)
                            .font(.andemosSerif(.body).italic())
                            .lineSpacing(4)
                            .foregroundStyle(ink.opacity(0.92))
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text(invitation.body)
                            .andemosBody()
                            .foregroundStyle(ink.opacity(0.92))
                    }
                }

                ViewThatFits(in: .horizontal) {
                    HStack {
                        reference(invitation, ink: ink)
                        Spacer(minLength: AndemosSpacing.small)
                        prayButton(theme: theme)
                    }
                    VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                        reference(invitation, ink: ink)
                        prayButton(theme: theme)
                    }
                }
                .padding(.top, AndemosSpacing.xSmall)
            } else {
                Text(day.season.character)
                    .font(.andemosSerif(.body).italic())
                    .foregroundStyle(ink.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .andemosSacredSurface(day.color, gold: day.isMarkedInGold)
        .contentShape(RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func capsule(_ text: String, ink: Color) -> some View {
        Text(text)
            .font(.andemos(.footnote).weight(.semibold))
            .foregroundStyle(ink)
            .padding(.horizontal, AndemosSpacing.medium)
            .padding(.vertical, 6)
            .background(ink.opacity(0.1), in: Capsule())
    }

    private func reference(_ invitation: DailyInvitation, ink: Color) -> some View {
        Label(invitation.scriptureReference, systemImage: "book.closed")
            .font(.andemos(.subheadline).weight(.semibold))
            .foregroundStyle(ink.opacity(0.9))
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Drawn as a button for the eye; the whole pane is the link.
    private func prayButton(theme: LiturgicalTheme) -> some View {
        Label("Pray with it", systemImage: "hands.and.sparkles")
            .font(.andemos(.subheadline).weight(.semibold))
            .foregroundStyle(theme.emphasisSurface)
            .padding(.horizontal, AndemosSpacing.standard)
            .padding(.vertical, AndemosSpacing.small)
            .background(theme.onEmphasisSurface, in: Capsule())
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// A fine gold line that fades at both ends, like the gilt rule of a missal.
struct GoldRule: View {
    var body: some View {
        LinearGradient(
            colors: [LiturgicalTheme.haloGold.opacity(0), LiturgicalTheme.haloGold.opacity(0.8), LiturgicalTheme.haloGold.opacity(0)],
            startPoint: .leading, endPoint: .trailing
        )
        .frame(height: 1)
        .accessibilityHidden(true)
    }
}

/// A small glass card for Home's second row: the prayer of this hour, or
/// today's witness.
struct HomeMomentCard<Art: View>: View {
    let eyebrow: LocalizedStringResource
    let title: String
    let detail: String
    var italicDetail = false
    @ViewBuilder var art: Art

    /// One height for every card's art, so the words beside each other
    /// start on the same line.
    @ScaledMetric(relativeTo: .title3) private var artHeight: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            art
                .frame(height: artHeight, alignment: .bottomLeading)
            Text(eyebrow)
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(AndemosColors.mutedText)
                .fixedSize(horizontal: false, vertical: true)
            Text(title)
                .font(.andemosSerif(.title3).weight(.medium))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
            Text(detail)
                .font(italicDetail ? .andemosSerif(.subheadline).italic() : .subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .glassEffect(.regular.tint(AndemosColors.accent.opacity(0.06)).interactive(),
                     in: RoundedRectangle(cornerRadius: AndemosRadius.large, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: AndemosRadius.large, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// The saint's sign in a small arched window, in their group's colors.
struct SaintWindow: View {
    let saint: SaintProfile
    @ScaledMetric(relativeTo: .title3) private var width: CGFloat = 34

    var body: some View {
        ZStack {
            ArchedOpening()
                .fill(LinearGradient(colors: saint.group.theme.heroColors, startPoint: .top, endPoint: .bottom))
            ArchedOpening()
                .strokeBorder(LiturgicalTheme.haloGold.opacity(0.7), lineWidth: 1)
            Image(systemName: saint.symbolName)
                .font(.andemos(.subheadline).weight(.medium))
                .foregroundStyle(.white)
                .offset(y: width * 0.12)
        }
        .frame(width: width, height: width * 1.3)
        .accessibilityHidden(true)
    }
}

extension View {
    /// The zoom from a card into the page it opens, or the usual push with
    /// Reduce Motion.
    func andemosZoomDestination(id: some Hashable, in namespace: Namespace.ID, reduceMotion: Bool) -> some View {
        navigationTransition(
            reduceMotion
                ? AnyNavigationTransition(.automatic)
                : AnyNavigationTransition(.zoom(sourceID: id, in: namespace))
        )
    }
}

#Preview("Today in the Church") {
    ScrollView {
        if let day = LiturgicalCalendar().day(for: AndemosClock.now) {
            TodayInTheChurchHero(day: day, invitation: DailyInvitationLibrary.invitation(for: AndemosClock.now))
                .padding()
        }
    }
}
