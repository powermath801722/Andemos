//
//  FormationComponents.swift
//  Andemos
//
//  The shared visual language of the Formation screens: one palette per theme,
//  a hero header, sourced study blocks, self-review cards, and source lists.
//

import SwiftUI
import UIKit

// MARK: - Themes

/// The six Formation themes, in their suggested — never required — order.
enum FormationTheme: Int, CaseIterable, Identifiable, Hashable {
    case prayer = 1
    case scripture
    case virtue
    case sacramentalLife
    case charity
    case mission

    var id: Int { rawValue }

    var number: String { String(format: "%02d", rawValue) }

    var title: String {
        switch self {
        case .prayer: String(localized: "Prayer")
        case .scripture: String(localized: "Scripture")
        case .virtue: String(localized: "Virtue")
        case .sacramentalLife: String(localized: "Sacramental life")
        case .charity: String(localized: "Charity")
        case .mission: String(localized: "Mission")
        }
    }

    var subtitle: String {
        switch self {
        case .prayer: String(localized: "Learning to attend")
        case .scripture: String(localized: "Encountering the Word")
        case .virtue: String(localized: "Forming habits of the good")
        case .sacramentalLife: String(localized: "Understanding the Church’s sacraments")
        case .charity: String(localized: "Responding to the needs of others")
        case .mission: String(localized: "Living the faith in the world")
        }
    }

    var latinName: String {
        switch self {
        case .prayer: "Oratio"
        case .scripture: "Verbum Dei"
        case .virtue: "Virtus"
        case .sacramentalLife: "Sacramenta"
        case .charity: "Caritas"
        case .mission: "Missio"
        }
    }

    var symbol: String {
        switch self {
        case .prayer: "hands.and.sparkles"
        case .scripture: "text.book.closed"
        case .virtue: "leaf"
        case .sacramentalLife: "drop"
        case .charity: "heart"
        case .mission: "figure.walk"
        }
    }

    /// A short inventory of what the theme contains, counted from the data.
    var highlights: [String] {
        switch self {
        case .prayer:
            ["\(PrayerLibrary.all.count) prayers", "Rosary", "Examen", "Lectio"]
        case .scripture:
            ["73 books", "4 senses", "16-day plan"]
        case .virtue:
            ["\(VirtueCatalog.all.count) virtues", "12 fruits", "8 Beatitudes"]
        case .sacramentalLife:
            ["7 sacraments", "Confession guide"]
        case .charity:
            ["14 works of mercy", "\(CharityStudy.themes.count) social themes", "\(OrganizationDirectory.organizations(in: .charity).count) organizations"]
        case .mission:
            ["\(MissionStudy.patrons.count) patrons", "\(OrganizationDirectory.organizations(in: .mission).count) organizations"]
        }
    }

    /// Accent for symbols and rules on ordinary surfaces. Lightens in the dark.
    var tint: Color {
        switch self {
        case .prayer: Self.dynamic(light: (84, 57, 108), dark: (178, 152, 200))
        case .scripture: Self.dynamic(light: (128, 96, 36), dark: (214, 180, 112))
        case .virtue: Self.dynamic(light: (35, 61, 49), dark: (138, 178, 152))
        case .sacramentalLife: Self.dynamic(light: (34, 70, 118), dark: (140, 172, 214))
        case .charity: Self.dynamic(light: (140, 40, 38), dark: (216, 126, 120))
        case .mission: Self.dynamic(light: (150, 84, 50), dark: (222, 160, 120))
        }
    }

    /// Fixed, deep colors for the hero. White text sits on these in either
    /// appearance, so they do not change with the color scheme.
    var heroColors: [Color] {
        switch self {
        case .prayer: [Self.rgb(84, 57, 108), Self.rgb(40, 27, 56)]
        case .scripture: [Self.rgb(128, 96, 36), Self.rgb(66, 48, 16)]
        case .virtue: [Self.rgb(35, 61, 49), Self.rgb(16, 30, 24)]
        case .sacramentalLife: [Self.rgb(34, 70, 118), Self.rgb(16, 34, 64)]
        case .charity: [Self.rgb(140, 40, 38), Self.rgb(72, 18, 18)]
        case .mission: [Self.rgb(150, 84, 50), Self.rgb(78, 40, 20)]
        }
    }

    private static func rgb(_ r: Double, _ g: Double, _ b: Double) -> Color {
        Color(red: r / 255, green: g / 255, blue: b / 255)
    }

    private static func dynamic(
        light: (Double, Double, Double),
        dark: (Double, Double, Double)
    ) -> Color {
        Color(
            uiColor: UIColor { traits in
                let value = traits.userInterfaceStyle == .dark ? dark : light
                return UIColor(red: value.0 / 255, green: value.1 / 255, blue: value.2 / 255, alpha: 1)
            }
        )
    }
}

// MARK: - Page scaffold

/// The scrolling page every Formation screen sits on.
extension EnvironmentValues {
    /// The theme of Learn a page belongs to, so it wears that theme's color
    /// over the season's background.
    @Entry var formationTopic: FormationTheme? = nil
}

struct FormationPage<Content: View>: View {
    let title: String
    /// A celebration the page is about — a saint's feast — honored with the
    /// feast halo instead of today's.
    var honoring: Celebration? = nil
    @ViewBuilder var content: Content

    @Environment(\.formationTopic) private var topic

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: AndemosSpacing.xLarge) {
                content
            }
            .padding(.horizontal, AndemosSpacing.large)
            .padding(.vertical, AndemosSpacing.standard)
            .andemosPage()
        }
        // Up and down only: nothing on a study page may nudge it sideways.
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .andemosScreenBackground(honoring: honoring, accent: topic?.tint)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Hero

/// The colored banner at the top of each theme: one slim band — symbol,
/// title, and a line of tagline — so the page's content starts in the first
/// screenful instead of below a tall card.
struct FormationHero: View {
    let theme: FormationTheme
    var title: String?
    var tagline: String?
    var eyebrow: String?

    var body: some View {
        HStack(alignment: .center, spacing: AndemosSpacing.medium) {
            Image(systemName: theme.symbol)
                .font(.andemos(.title3))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(.white.opacity(0.16), in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text(title ?? theme.title)
                    .font(.andemosSerif(.title3).weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(tagline ?? theme.subtitle)
                    .font(.andemos(.footnote))
                    .opacity(0.9)
                    // Wraps in full: a tagline cut short at large sizes
                    // loses the very words that explain the theme.
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, AndemosSpacing.standard)
        .padding(.vertical, AndemosSpacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: AndemosRadius.medium, style: .continuous)
        )
        .accessibilityElement(children: .combine)
    }
}

/// A compact header for detail pages beneath a theme: a small arched mark
/// beside the title, about the height of two lines of text.
struct FormationDetailHeader: View {
    let theme: FormationTheme
    let eyebrow: String
    let title: String
    var subtitle: String?
    var symbol: String?

    var body: some View {
        HStack(alignment: .center, spacing: AndemosSpacing.medium) {
            ZStack {
                ArchedOpening()
                    .fill(
                        LinearGradient(
                            colors: theme.heroColors,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                Image(systemName: symbol ?? theme.symbol)
                    .font(.andemos(.body).weight(.medium))
                    .foregroundStyle(.white)
                    .offset(y: 4)
            }
            .frame(width: 30, height: 40)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.andemosSerif(.title3).weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                if let subtitle {
                    Text(subtitle)
                        .font(.andemos(.footnote))
                        .foregroundStyle(.secondary)
                        // Never cut short: at large sizes the line wraps.
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Review status

/// The status line shown on every study screen (Charter, Principle 4): one
/// quiet line, still honest about the review, never a warning box. How the
/// guides are made, and where to read the Church's own words, are one tap
/// away.
struct StudyStatusNote: View {
    var body: some View {
        AndemosInfoLine(
            "\(StudyNotes.statusTitle) · not yet reviewed",
            label: "About this study guide",
            title: "About study guides",
            summary: .verbatim(StudyNotes.disclosure),
            identifier: "study.status"
        ) {
            AndemosInfoSection("Not yet reviewed", symbol: "checkmark.seal",
                "Andemos writes its study guides from the sources cited on each page.",
                "No qualified reviewer has approved them yet, so Andemos never presents them as the Church’s teaching.")
            AndemosInfoSection("The Church’s own words", symbol: "books.vertical",
                "Open a page’s sources — the Catechism, Scripture, and the Church’s documents — to read the text itself.")
            AndemosInfoWhy(.teachingIsReviewed, "Every study note carries its sources and its review status, so nothing unreviewed passes for the Church’s teaching.")
        }
    }
}

/// The one line under any list of Catholic organizations, with the rest of
/// what Andemos does and doesn't stand behind in its info sheet.
struct OrganizationDisclosureLine: View {
    var body: some View {
        AndemosInfoLine(
            "Listed so you can find them. Not partners of Andemos.",
            label: "About these organizations",
            title: "About these organizations"
        ) {
            AndemosInfoSection("What a listing means", symbol: "building.2",
                "Andemos lists these organizations so you can find them.",
                "Andemos has no partnership with them, receives nothing from them, and has not verified their programs.")
            AndemosInfoSection("Before you give or volunteer", symbol: "safari",
                "Read each organization’s own site first.")
            AndemosInfoWhy(.charityIsNotACompetition, "Andemos points you to the work itself and takes nothing for it, so a listing is never an advertisement.")
        }
    }
}

/// The one line under the prayers Andemos reproduces, saying why the Creed, the
/// Hours, and the Mass are linked instead.
struct LiturgicalTextsLine: View {
    var body: some View {
        AndemosInfoLine(
            "The Creed, the Hours, and the Mass are linked, not copied.",
            label: "About liturgical texts",
            title: "About liturgical texts"
        ) {
            AndemosInfoSection("Approved translations", symbol: "text.book.closed",
                "The Nicene Creed, the Liturgy of the Hours, and the texts of the Mass are published by the bishops’ conferences in approved translations.")
            AndemosInfoSection("Why Andemos links to them", symbol: "link",
                "Andemos opens the official texts instead of reproducing them, so what you pray is always the approved version.")
        }
    }
}

// MARK: - Blocks

/// A titled block of study content with a short tinted rule.
struct StudyBlock<Content: View>: View {
    var eyebrow: LocalizedStringResource?
    let title: LocalizedStringResource
    var tint: Color = AndemosColors.accent
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.standard) {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                if let eyebrow {
                    Text(eyebrow).andemosEyebrow()
                }
                Text(title)
                    .font(.andemosSerif(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Capsule()
                    .fill(tint)
                    .frame(width: 32, height: 3)
                    .padding(.top, 2)
                    .accessibilityHidden(true)
            }
            content
        }
    }
}

/// Paragraphs with an optional citation beneath them.
struct StudyParagraphs: View {
    let paragraphs: [String]
    var citation: String?
    /// Study text opens with its first paragraph and a Read more, so a page
    /// is never a wall of text; a saint's story passes false to stay open.
    var collapses = true

    @State private var isExpanded = false

    private var visible: [String] {
        collapses && !isExpanded ? Array(paragraphs.prefix(1)) : paragraphs
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            ForEach(Array(visible.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph).andemosBody()
            }
            if collapses, paragraphs.count > 1 {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
                } label: {
                    Label(isExpanded ? "Show less" : "Read more", systemImage: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.andemos(.subheadline).weight(.semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(AndemosColors.accent)
            }
            if let citation {
                CitationLabel(text: citation)
            }
        }
    }
}

/// A source locator, e.g. "CCC 1803 · Philippians 4:8".
struct CitationLabel: View {
    let text: String

    /// Each reference in the citation that can be opened, e.g. "CCC 2447"
    /// or "Matthew 6:3–4".
    private var references: [(title: String, url: URL)] {
        text.components(separatedBy: " · ").compactMap { part in
            let part = part.trimmingCharacters(in: .whitespaces)
            guard let url = Self.url(for: part) else { return nil }
            return (part, url)
        }
    }

    var body: some View {
        let references = references
        if references.isEmpty {
            chip(showsMenuHint: false)
        } else {
            // A real control: tapping opens the source in Andemos's browser.
            Menu {
                ForEach(references, id: \.title) { reference in
                    Link(destination: reference.url) {
                        Label(Self.menuTitle(for: reference.title), systemImage: Self.symbol(for: reference.title))
                    }
                }
            } label: {
                chip(showsMenuHint: true)
            }
            .accessibilityLabel("Source: \(text)")
            .accessibilityHint("Opens the text")
        }
    }

    private func chip(showsMenuHint: Bool) -> some View {
        HStack(spacing: AndemosSpacing.xSmall) {
            Label(text, systemImage: "book.closed")
            if showsMenuHint {
                Image(systemName: "arrow.up.right")
                    .font(.andemos(.caption2).weight(.bold))
                    .accessibilityHidden(true)
            }
        }
        .font(.andemos(.footnote).weight(.medium))
        .foregroundStyle(showsMenuHint ? AndemosColors.accent : AndemosColors.mutedText)
        .padding(.horizontal, AndemosSpacing.medium)
        .padding(.vertical, AndemosSpacing.xSmall + 2)
        // Rounded rather than a capsule, so it stays a chip when it wraps.
        .background(AndemosColors.hairline.opacity(0.45), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityLabel("Source: \(text)")
    }

    private static func isCatechism(_ part: String) -> Bool { part.hasPrefix("CCC") }
    private static func isCanonLaw(_ part: String) -> Bool { part.hasPrefix("CIC") }

    /// Scripture: a book name, then chapter and verse, e.g. "1 John 4:8".
    private static func isScripture(_ part: String) -> Bool {
        part.range(of: #"^(?:[1-3] )?[A-Z][a-z]+(?: [a-z]+ [A-Z][a-z]+)? \d+(?::[\d–,:\- ]+)?$"#, options: .regularExpression) != nil
    }

    static func url(for part: String) -> URL? {
        if isCatechism(part) {
            return URL(string: "https://www.vatican.va/archive/ENG0015/_INDEX.HTM")
        }
        if isCanonLaw(part) {
            return URL(string: "https://www.vatican.va/archive/cod-iuris-canonici/cic_index_en.html")
        }
        if part.hasPrefix("ST ") {
            // St. Thomas Aquinas, Summa Theologiae.
            return URL(string: "https://www.newadvent.org/summa/")
        }
        if isScripture(part) {
            var components = URLComponents(string: "https://www.biblegateway.com/passage/")
            components?.queryItems = [
                URLQueryItem(name: "search", value: part.replacingOccurrences(of: "–", with: "-")),
                URLQueryItem(name: "version", value: "DRA")
            ]
            return components?.url
        }
        return nil
    }

    private static func menuTitle(for part: String) -> String {
        if isCatechism(part) { return String(localized: "Catechism \(part.dropFirst(4))") }
        if isCanonLaw(part) { return String(localized: "Code of Canon Law \(part.dropFirst(4))") }
        if part.hasPrefix("ST ") { return String(localized: "Summa Theologiae \(part.dropFirst(3))") }
        return String(localized: "Read \(part)")
    }

    private static func symbol(for part: String) -> String {
        isScripture(part) ? "text.book.closed" : "books.vertical"
    }
}

/// A list with tinted markers.
struct StudyBulletList: View {
    let items: [String]
    var tint: Color = AndemosColors.accent
    var symbol: String = "circle.fill"
    var symbolScale: Font = .system(size: 6)

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.medium) {
                    Image(systemName: symbol)
                        .font(symbolScale)
                        .foregroundStyle(tint)
                        .accessibilityHidden(true)
                    Text(item).andemosBody()
                }
            }
        }
    }
}

/// A raised card that expands to show a `StudySection`.
struct ExpandableStudySection: View {
    let section: StudySection
    var tint: Color = AndemosColors.accent
    var index: Int?
    @State var isExpanded: Bool = false

    @Environment(\.andemosReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                andemosAnimated(reduceMotion: reduceMotion) { isExpanded.toggle() }
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.medium) {
                    if let index {
                        Text(String(format: "%02d", index))
                            .font(.andemos(.caption).weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(tint)
                    }
                    Text(section.title)
                        .font(.andemos(.body).weight(.semibold))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: AndemosSpacing.small)
                    Image(systemName: "chevron.down")
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .padding(AndemosSpacing.standard)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")

            if isExpanded {
                VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                    ForEach(Array(section.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                        Text(paragraph).andemosBody()
                    }
                    if !section.bullets.isEmpty {
                        StudyBulletList(items: section.bullets, tint: tint)
                    }
                    if let citation = section.citation {
                        CitationLabel(text: citation)
                    }
                }
                .padding([.horizontal, .bottom], AndemosSpacing.standard)
                .transition(.opacity)
            }
        }
        .background(AndemosColors.surface)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(tint)
                .frame(width: 4)
                .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium)
                .strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
    }
}

/// A vertical timeline of numbered steps.
struct NumberedSteps: View {
    let steps: [StudySection]
    var tint: Color = AndemosColors.accent

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { offset, step in
                HStack(alignment: .top, spacing: AndemosSpacing.standard) {
                    VStack(spacing: 0) {
                        Text("\(offset + 1)")
                            .font(.andemos(.subheadline).weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            // Capped, so the number always fits its circle.
                            .dynamicTypeSize(...DynamicTypeSize.xLarge)
                            .frame(width: 30, height: 30)
                            .background(tint, in: Circle())
                        if offset < steps.count - 1 {
                            Rectangle()
                                .fill(tint.opacity(0.3))
                                .frame(width: 2)
                                .frame(maxHeight: .infinity)
                        }
                    }
                    .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                        Text(step.title)
                            .font(.andemos(.body).weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(Array(step.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.andemos(.subheadline))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if !step.bullets.isEmpty {
                            StudyBulletList(items: step.bullets, tint: tint)
                        }
                    }
                    .padding(.bottom, AndemosSpacing.large)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Step \(offset + 1). \(step.title)")
                }
            }
        }
    }
}

/// A large figure with a label, for the at-a-glance strips.
struct StatTile: View {
    let value: LocalizedStringResource
    let label: LocalizedStringResource
    var tint: Color = AndemosColors.accent

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
            Text(value)
                .font(.andemosSerif(.title).weight(.semibold))
                .foregroundStyle(tint)
                .monospacedDigit()
            Text(label)
                .font(.andemos(.caption).weight(.medium))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium)
                .strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A quiet ornament between major parts of a page.
struct FormationOrnament: View {
    var tint: Color = AndemosColors.brass

    var body: some View {
        HStack(spacing: AndemosSpacing.medium) {
            Rectangle().fill(AndemosColors.hairline).frame(height: 1)
            LatinCross(thickness: 0.3, transomPosition: 0.33)
                .fill(tint)
                .frame(width: 9, height: 14)
            Rectangle().fill(AndemosColors.hairline).frame(height: 1)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Shelves

/// Cards side by side in a grid that wraps down the page.
///
/// It used to be a sideways-scrolling carousel. Readers found the rows
/// sliding under their thumb while they scrolled down, and the cards hidden
/// off the right edge were easy to miss, so every card now sits in view and
/// the page only ever scrolls one way.
struct HorizontalShelf<Content: View>: View {
    var spacing: CGFloat = AndemosSpacing.medium
    @ViewBuilder var content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // One column at accessibility sizes, so long words never hyphenate
        // across a half-width card.
        LazyVGrid(
            columns: Array(
                repeating: GridItem(.flexible(), spacing: spacing, alignment: .top),
                count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
            ),
            alignment: .leading,
            spacing: spacing
        ) {
            content
        }
    }
}

/// A card for shelves. It fills its grid column; `width` is kept so existing
/// call sites read the same, but no longer fixes the size.
struct ShelfCard<Content: View>: View {
    var width: CGFloat = 220
    var tint: Color = AndemosColors.accent
    var filled: Bool = false
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            content
            Spacer(minLength: 0)
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(minHeight: 150, alignment: .topLeading)
        .background(filled ? AnyShapeStyle(tint.opacity(0.08)) : AnyShapeStyle(AndemosColors.surface), in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(filled ? Color.clear : AndemosColors.hairline, lineWidth: 1)
        }
        .overlay(alignment: .top) {
            Capsule().fill(tint).frame(height: 3).padding(.horizontal, AndemosSpacing.standard)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Chips

/// A rounded tag.
struct FormationChip: View {
    let text: LocalizedStringResource
    var symbol: String?
    var tint: Color = AndemosColors.accent
    var isSelected: Bool = false

    var body: some View {
        HStack(spacing: AndemosSpacing.xSmall) {
            if let symbol {
                Image(systemName: symbol).font(.andemos(.caption))
            }
            Text(text).font(.andemos(.footnote).weight(.medium))
        }
        .padding(.horizontal, AndemosSpacing.medium)
        .padding(.vertical, AndemosSpacing.small - 2)
        .foregroundStyle(isSelected ? Color.white : tint)
        .background(isSelected ? tint : tint.opacity(0.1), in: Capsule())
        .overlay {
            Capsule().strokeBorder(tint.opacity(isSelected ? 0 : 0.25), lineWidth: 1)
        }
    }
}

/// A choice of one, as chips that wrap onto a second line instead of
/// squeezing labels until they are cut off, as a segmented control does
/// with four long words on an iPhone.
struct AndemosChoiceChips<Value: Hashable, Item: Identifiable>: View {
    let items: [Item]
    @Binding var selection: Value
    let value: (Item) -> Value
    let title: (Item) -> String
    var tint: Color = AndemosColors.accent

    var body: some View {
        FlowLayout(spacing: AndemosSpacing.small) {
            ForEach(items) { item in
                let isSelected = value(item) == selection
                Button {
                    selection = value(item)
                } label: {
                    FormationChip(text: .verbatim(title(item)), tint: tint, isSelected: isSelected)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

/// Lays out children left to right, wrapping onto new lines.
struct FlowLayout: Layout {
    var spacing: CGFloat = AndemosSpacing.small

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(proposal: proposal, subviews: subviews)
        let width = rows.map(\.width).max() ?? 0
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(proposal: proposal, subviews: subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = Self.size(of: subviews[index], maxWidth: bounds.width)
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    /// A child's natural size, but never wider than the row: a long chip
    /// wraps its words instead of running off the edge and being cut off.
    private static func size(of subview: LayoutSubview, maxWidth: CGFloat) -> CGSize {
        let natural = subview.sizeThatFits(.unspecified)
        guard maxWidth.isFinite, natural.width > maxWidth else { return natural }
        return subview.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        let maxWidth = proposal.width ?? .infinity
        var rows: [Row] = [Row()]
        for index in subviews.indices {
            let size = Self.size(of: subviews[index], maxWidth: maxWidth)
            let needed = rows[rows.count - 1].indices.isEmpty ? size.width : rows[rows.count - 1].width + spacing + size.width
            if needed > maxWidth, !rows[rows.count - 1].indices.isEmpty {
                rows.append(Row())
            }
            var row = rows[rows.count - 1]
            row.width = row.indices.isEmpty ? size.width : row.width + spacing + size.width
            row.height = max(row.height, size.height)
            row.indices.append(index)
            rows[rows.count - 1] = row
        }
        return rows.filter { !$0.indices.isEmpty }
    }
}

// MARK: - Self-review cards

/// Question-and-answer cards, one under another. Nothing is scored or saved.
struct StudyCardDeck: View {
    let cards: [StudyCard]
    var tint: Color = AndemosColors.accent

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            ForEach(Array(cards.enumerated()), id: \.element.id) { offset, card in
                FlipStudyCard(card: card, position: offset + 1, total: cards.count, tint: tint)
            }

            Text("Tap a card to see the answer.")
                .andemosSupporting()
        }
    }
}

private struct FlipStudyCard: View {
    let card: StudyCard
    let position: Int
    let total: Int
    let tint: Color

    @State private var isRevealed = false
    @State private var angle: Double = 0
    @Environment(\.andemosReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            flip()
        } label: {
            face(isAnswer: isRevealed)
                .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isRevealed ? "\(card.answer). Source: \(card.citation)" : card.question)
        .accessibilityHint(isRevealed ? "Shows the question again" : "Reveals the answer")
    }

    /// Turns the card edge-on, swaps the face, then turns it back, so a
    /// mirrored face is never visible mid-flip.
    private func flip() {
        guard !reduceMotion else {
            isRevealed.toggle()
            return
        }
        withAnimation(.easeIn(duration: 0.16)) {
            angle = 90
        } completion: {
            isRevealed.toggle()
            angle = -90
            withAnimation(.easeOut(duration: 0.2)) { angle = 0 }
        }
    }

    private func face(isAnswer: Bool) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            HStack {
                Text(isAnswer ? "Answer" : "Question")
                    .font(.andemos(.caption).weight(.semibold))
                    .textCase(nil)
                Spacer()
                Text("\(position) / \(total)")
                    .font(.andemos(.caption).weight(.medium))
                    .monospacedDigit()
            }
            .foregroundStyle(isAnswer ? Color.white.opacity(0.85) : AndemosColors.mutedText)

            Text(isAnswer ? card.answer : card.question)
                .font(.andemosSerif(.title3))
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(isAnswer ? Color.white : Color.primary)

            Spacer(minLength: 0)

            if isAnswer {
                Label(card.citation, systemImage: "book.closed")
                    .font(.andemos(.footnote).weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
            } else {
                Label("Tap to reveal", systemImage: "hand.tap")
                    .font(.andemos(.footnote).weight(.medium))
                    .foregroundStyle(tint)
            }
        }
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, minHeight: 210, alignment: .topLeading)
        .background(
            isAnswer ? AnyShapeStyle(tint) : AnyShapeStyle(AndemosColors.surface),
            in: RoundedRectangle(cornerRadius: AndemosRadius.large, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.large, style: .continuous)
                .strokeBorder(isAnswer ? Color.clear : AndemosColors.hairline, lineWidth: 1)
        }
    }
}

// MARK: - Sources

/// The primary sources a page was drafted from, with links where reliable.
struct StudySourcesList: View {
    let sources: [StudySource]
    var tint: Color = AndemosColors.accent

    @Environment(\.liturgicalPalette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            list
            // Every other book and source, without going back through Learn.
            NavigationLink {
                LibraryView()
            } label: {
                Label("Every source, in the Library", systemImage: "books.vertical")
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(AndemosColors.accent)
            }
            .accessibilityIdentifier("sources.library")
        }
    }

    private var list: some View {
        VStack(spacing: 0) {
            ForEach(Array(sources.enumerated()), id: \.element.id) { offset, source in
                Group {
                    if let url = source.url {
                        Link(destination: url) { row(source, at: offset, isLink: true) }
                    } else {
                        row(source, at: offset, isLink: false)
                    }
                }
                if offset < sources.count - 1 {
                    Divider().padding(.leading, 52)
                }
            }
        }
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium)
                .strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
    }

    /// The spine of a bound book: the page's tint, then the season's
    /// companions in turn, with two gilt bands — a shelf, not a list.
    private func spine(at offset: Int) -> some View {
        let colors = [tint] + palette.colors
        let color = colors[offset % colors.count]
        return RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(LinearGradient(colors: [color, color.opacity(0.75)], startPoint: .leading, endPoint: .trailing))
            .overlay(alignment: .top) {
                VStack(spacing: 2) {
                    Rectangle().fill(LiturgicalTheme.haloGold).frame(height: 1.5)
                    Rectangle().fill(LiturgicalTheme.haloGold).frame(height: 1)
                }
                .padding(.top, 5)
            }
            .frame(width: 12, height: 36)
            .padding(.horizontal, 6)
            .accessibilityHidden(true)
    }

    private func row(_ source: StudySource, at offset: Int, isLink: Bool) -> some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            spine(at: offset)
            VStack(alignment: .leading, spacing: 2) {
                Text(source.title)
                    .font(.andemosSerif(.body).weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(source.detail)
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            if isLink {
                Image(systemName: "doc.text")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(AndemosSpacing.standard)
        .contentShape(Rectangle())
    }
}

/// Scripture passages with a short orientation for each, side by side. Each
/// card opens Lectio Divina, so a passage can be prayed and not only read.
struct ScripturePassageList: View {
    let passages: [ScripturePassage]
    var tint: Color = AndemosColors.accent

    var body: some View {
        HorizontalShelf {
            ForEach(passages) { passage in
                NavigationLink {
                    GuidedPrayerView(guide: .lectio, theme: .scripture)
                } label: {
                    ShelfCard(width: 220, tint: tint) {
                        Text(passage.reference)
                            .font(.andemos(.caption).weight(.bold))
                            .foregroundStyle(tint)
                        Text(passage.title)
                            .font(.andemosSerif(.headline))
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                        Text(passage.note)
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Label("Pray with it", systemImage: "text.book.closed")
                            .font(.andemos(.caption).weight(.semibold))
                            .foregroundStyle(tint)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens Lectio Divina")
            }
        }
    }
}

// MARK: - Rule of life

/// Practices a reader can add to their own rule of life from a study page.
///
/// Adding is always the reader's choice and is never suggested as a measure of
/// progress. Requires `AppEnvironment` in the SwiftUI environment; without it
/// the list is shown read-only.
struct SuggestedPracticeList: View {
    let practices: [SuggestedPractice]
    var tint: Color = AndemosColors.accent

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    @State private var added: Set<String> = []

    private var existingTitles: Set<String> {
        Set(((try? appEnvironment?.practiceEngine.habits()) ?? []).map(\.title))
    }

    var body: some View {
        let existing = existingTitles

        VStack(spacing: AndemosSpacing.small) {
            ForEach(practices, id: \.title) { practice in
                let isInRule = existing.contains(practice.title) || added.contains(practice.title)

                HStack(alignment: .center, spacing: AndemosSpacing.medium) {
                    Image(systemName: practice.category.symbolName)
                        .font(.andemos(.body))
                        .foregroundStyle(tint)
                        .frame(width: 36, height: 36)
                        .background(tint.opacity(0.1), in: Circle())
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(practice.title).font(.andemos(.subheadline).weight(.semibold))
                        Text(practice.detail)
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 0)

                    if appEnvironment != nil {
                        if isInRule {
                            Label("Added", systemImage: "checkmark")
                                .font(.andemos(.footnote).weight(.semibold))
                                .foregroundStyle(AndemosColors.success)
                        } else {
                            Button {
                                add(practice)
                            } label: {
                                Label("Add", systemImage: "plus")
                                    .font(.andemos(.footnote).weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(tint)
                            .accessibilityLabel("Add \(practice.title) to my rule of life")
                        }
                    }
                }
                .padding(AndemosSpacing.medium)
                .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                .overlay {
                    RoundedRectangle(cornerRadius: AndemosRadius.small)
                        .strokeBorder(AndemosColors.hairline, lineWidth: 1)
                }
            }

            Text("Added practices appear in the Practice tab. You can remove them at any time.")
                .andemosSupporting()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func add(_ practice: SuggestedPractice) {
        guard let appEnvironment else { return }
        appEnvironment.perform {
            try appEnvironment.practiceEngine.addHabit(
                title: practice.title,
                detail: practice.detail,
                category: practice.category
            )
            added.insert(practice.title)
        }
    }
}

// MARK: - Navigation rows

/// A tappable row with a tinted symbol, used for links within a theme.
struct FormationLinkRow: View {
    let title: LocalizedStringResource
    var detail: LocalizedStringResource?
    let symbol: String
    var tint: Color = AndemosColors.accent
    var trailing: LocalizedStringResource?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                // The icon, badge, and chevron on a line of their own, so the
                // title has the full width and never breaks mid-word.
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    HStack(spacing: AndemosSpacing.medium) {
                        icon
                        Spacer(minLength: 0)
                        accessories
                    }
                    labels
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: AndemosSpacing.medium) {
                    icon
                    labels
                    Spacer(minLength: 0)
                    accessories
                }
            }
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium)
                .strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var icon: some View {
        Image(systemName: symbol)
            .font(.andemos(.body).weight(.medium))
            .foregroundStyle(tint)
            .frame(width: 40, height: 40)
            .background(tint.opacity(0.1), in: RoundedRectangle(cornerRadius: AndemosRadius.small - 2))
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityHidden(true)
    }

    private var labels: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.andemos(.body).weight(.semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if let detail {
                Text(detail)
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var accessories: some View {
        if let trailing {
            Text(trailing)
                .font(.andemos(.caption).weight(.semibold))
                .foregroundStyle(tint)
                .fixedSize()
        }
        Image(systemName: "chevron.right")
            .font(.andemos(.footnote).weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
    }
}
