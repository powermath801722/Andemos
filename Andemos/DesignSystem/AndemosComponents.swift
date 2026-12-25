//
//  AndemosComponents.swift
//  Andemos
//

import SwiftUI

/// A raised editorial surface.
struct AndemosCard<Content: View>: View {
    var padding: CGFloat = AndemosSpacing.large
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            content
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.large)
                .strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
    }
}

/// The filled action button.
struct AndemosPrimaryButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AndemosSpacing.small) {
                Text(title)
                if let systemImage {
                    Image(systemName: systemImage)
                }
            }
            .font(.andemos(.body).weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, AndemosSpacing.xSmall)
            .foregroundStyle(AndemosColors.onAccent)
        }
        // The system's prominent glass capsule, so it presses and highlights
        // like every other iOS button, in today's color.
        .buttonStyle(.glassProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .tint(AndemosColors.accent)
    }
}

/// A tracked eyebrow label above a section.
struct AndemosSectionLabel: View {
    let text: LocalizedStringResource

    var body: some View {
        Text(text).andemosEyebrow()
    }
}

/// Renders a verification level honestly: the label the level is entitled to, plus
/// what it actually means (Charter, "Money").
struct VerificationBadge: View {
    let level: VerificationLevel
    var showsExplanation: Bool = false
    /// Sample content: no one has confirmed anything about it, so it says
    /// "Example" instead of whatever level its fixture carries.
    var isExample: Bool = false

    var body: some View {
        if isExample {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                ExampleTag()
                if showsExplanation {
                    Text("Made up for trying Andemos out. Nothing here has been confirmed by a parish, a diocese, or Andemos.")
                        .andemosDisclosure()
                }
            }
            .accessibilityElement(children: .combine)
        } else {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Label(level.displayLabel, systemImage: level.symbolName)
                    .font(.andemos(.footnote).weight(.medium))
                    .foregroundStyle(tint)

                if showsExplanation {
                    Text(level.explanation).andemosDisclosure()
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private var tint: Color {
        switch level {
        case .unverified: AndemosColors.warning
        case .platformReviewed: AndemosColors.mutedText
        case .parishConfirmed, .dioceseConfirmed: AndemosColors.success
        }
    }
}

/// Marks sample content — a sample parish, its times and events, a sample
/// appeal — in plain view, never only behind an info button.
struct ExampleTag: View {
    let text: LocalizedStringResource

    init(_ text: LocalizedStringResource = "Example") {
        self.text = text
    }

    var body: some View {
        Label {
            Text(text).fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "testtube.2")
        }
        .font(.andemos(.caption).weight(.semibold))
        .foregroundStyle(AndemosColors.warning)
        .accessibilityIdentifier("sample.exampleTag")
    }
}

/// One line of the user's rule of life.
///
/// The completed state is carried by a filled symbol, a text label, and a color —
/// never by color alone.
struct PracticeRow: View {
    let practice: DailyPractice
    let onToggle: () -> Void

    @Environment(\.andemosReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                Image(
                    systemName: practice.isCompleted
                        ? "checkmark.circle.fill"
                        : "circle"
                )
                .font(.andemos(.title3))
                .foregroundStyle(
                    practice.isCompleted ? AndemosColors.success : AndemosColors.mutedInk
                )
                // One small acknowledgment when a practice is recorded — a
                // gentle bounce, none at all with Reduce Motion — and nothing
                // celebratory: recording is not an achievement (Charter 1).
                .contentTransition(reduceMotion ? .identity : .symbolEffect(.replace))
                .symbolEffect(.bounce, options: .nonRepeating, value: reduceMotion ? false : practice.isCompleted)
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Text(practice.habit.title)
                        .font(.andemos(.body).weight(.medium))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(practice.habit.detail)
                        .font(.andemos(.subheadline))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                if practice.isCompleted {
                    Text("Recorded")
                        .font(.andemos(.caption).weight(.medium))
                        .foregroundStyle(AndemosColors.success)
                }
            }
            .padding(.vertical, AndemosSpacing.xSmall)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .andemosHaptic(.recorded, trigger: practice.isCompleted) { _, isCompleted in isCompleted }
        .accessibilityLabel(practice.habit.title)
        .accessibilityValue(practice.isCompleted ? "Recorded" : "Not recorded")
        .accessibilityHint(
            practice.isCompleted
                ? "Removes today's record for this practice"
                : "Records this practice for today"
        )
    }
}

extension View {
    /// Record or undo a practice by swiping its row from the leading edge, or
    /// from its context menu — the same as tapping it, for readers who reach
    /// for a swipe as they do in Reminders.
    func andemosPracticeActions(_ practice: DailyPractice, toggle: @escaping () -> Void) -> some View {
        let title: LocalizedStringResource = practice.isCompleted
            ? LocalizedStringResource("Undo", comment: "Swipe or menu action on a practice recorded today: removes today's record.")
            : LocalizedStringResource("Record", comment: "Swipe or menu action on a practice: records it for today.")
        let action = Button(action: toggle) {
            Label {
                Text(title)
            } icon: {
                Image(systemName: practice.isCompleted ? "arrow.uturn.backward" : "checkmark")
            }
        }
        return swipeActions(edge: .leading, allowsFullSwipe: true) {
            action.tint(practice.isCompleted ? .gray : AndemosColors.success)
        }
        .contextMenu { action }
    }
}

/// A funding request summary.
struct FundingCard: View {
    let request: FundingRequest
    var onOpenDetails: (() -> Void)?

    var body: some View {
        AndemosCard {
            HStack(alignment: .firstTextBaseline) {
                Label(request.scope.title, systemImage: request.scope.symbolName)
                    .font(.andemos(.caption).weight(.semibold))
                    .textCase(nil)
                    .foregroundStyle(AndemosColors.mutedText)
                Spacer()
                Text(request.status.title)
                    .font(.andemos(.caption).weight(.medium))
                    .foregroundStyle(request.status == .funded ? AndemosColors.success : .secondary)
            }

            if SampleContent.isSample(request) {
                ExampleTag("Example appeal — not a real request")
            }

            Text(request.title).andemosHeadline()

            Label(request.organizationName, systemImage: "building.2")
                .font(.andemos(.footnote).weight(.medium))
                .foregroundStyle(.secondary)

            // The card is a glance; the fee, beneficiaries, and what happens
            // when it is funded are on the details page.
            Text(request.summary)
                .font(.andemos(.subheadline))
                .foregroundStyle(.secondary)
                .lineLimit(3)

            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.small) {
                    Text(
                        MoneyFormatter.string(
                            cents: request.raisedCents,
                            currencyCode: request.currencyCode
                        )
                    )
                    .font(.andemos(.title2).weight(.semibold))

                    Text(
                        "of \(MoneyFormatter.string(cents: request.goalCents, currencyCode: request.currencyCode))"
                    )
                    .font(.andemos(.subheadline))
                    .foregroundStyle(.secondary)
                }

                ProgressView(value: request.progress)
                    .tint(AndemosColors.accent)

                Text(
                    "\(MoneyFormatter.string(cents: request.remainingCents, currencyCode: request.currencyCode)) remaining"
                )
                .font(.andemos(.subheadline).weight(.medium))
            }
            .accessibilityElement(children: .combine)

            Label(deadlineText, systemImage: "calendar")
                .font(.andemos(.footnote))
                .foregroundStyle(.secondary)

            if let onOpenDetails {
                Button("See details", action: onOpenDetails)
                    .font(.andemos(.body).weight(.semibold))
                    .tint(AndemosColors.accent)
            }
        }
    }
}

private extension FundingCard {
    var deadlineText: String {
        guard request.status.acceptsDonations else { return "Closed" }
        guard let expiresAt = request.expiresAt else { return "No deadline set" }
        let days = request.daysRemaining(at: Date()) ?? 0
        let date = expiresAt.formatted(date: .abbreviated, time: .omitted)
        return days <= 1 ? "Closes \(date)" : "Closes \(date) · \(days) days left"
    }
}

/// A row that names a destination without pretending to be a finished feature.
struct AndemosPlaceholderRow: View {
    let title: String
    let systemImage: String
    var detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
            Label(title, systemImage: systemImage)
            if let detail {
                Text(detail)
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Applies the reading-width cap used by every scrolling screen.
///
/// The content itself is transparent; the screen's `andemosScreenBackground()` sits
/// behind the scroll view, so the seasonal wash runs unbroken under the
/// navigation bar.
struct AndemosPageBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: AndemosLayout.readingWidth, alignment: .top)
            .frame(maxWidth: .infinity, alignment: .top)
            // Exactly as wide as the scroll view: a card a fraction too wide
            // can no longer make the page scrollable sideways. Pinned to the
            // top: centered, any height the frame measured beyond the content
            // (hundreds of points at large text sizes) became an empty band
            // above the page's first line.
            .containerRelativeFrame(.horizontal, alignment: .top)
    }
}

/// The full-bleed screen background: the season's color across the whole page,
/// a little deeper at the top, and — on the day of a saint or a feast — a gold
/// halo in the celebration's color, the secondary background that honors them.
///
/// By default it honors *today's* celebration from the environment. A screen
/// about one particular celebration passes it instead.
struct AndemosScreenBackground: View {
    var honoring: Celebration?
    var usesToday = true
    /// The color of what the page is about — a theme of Learn, a chosen
    /// day's vestments — washed over the season's own background.
    var accent: Color? = nil
    /// False behind text that scrolls over the page's lower half, such as an
    /// info sheet, where the seasonal drawing would sit under the words.
    var drawsArtwork = true
    /// How much of the drawing shows, from 1 at the top of a page to 0 once
    /// the reader has scrolled into the text (`andemosScreenBackground()` sets it).
    var artworkVisibility: Double = 1

    @Environment(\.liturgicalDay) private var today
    @Environment(\.liturgicalOccasionOverride) private var previewedOccasion
    @AppStorage(SeasonalArtwork.settingKey) private var showsArtwork = true

    /// The occasion the artwork draws: a season preview, or today's.
    private var occasion: LiturgicalOccasion? {
        previewedOccasion ?? today?.occasion
    }

    /// Candles lit on the Advent wreath: the week of Advent, or three on
    /// Gaudete Sunday when previewed.
    private var adventWeek: Int {
        if previewedOccasion == .gaudeteSunday { return 3 }
        if previewedOccasion == nil, today?.season == .advent { return today?.weekOfSeason ?? 1 }
        return 1
    }

    private var celebration: Celebration? {
        honoring ?? (usesToday ? today?.honoredCelebration : nil)
    }

    var body: some View {
        ZStack(alignment: .top) {
            AndemosColors.seasonalBackground
            // The season's glow and its faint pattern, under everything else.
            SeasonalBackdrop(occasion: showsArtwork ? occasion : nil, honoring: honoring)
            LinearGradient(
                colors: [AndemosColors.seasonalWash, AndemosColors.seasonalWash.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 420)
            if let accent {
                // Across the whole page, deepest at the top, so the page
                // plainly wears the color of what it presents.
                LinearGradient(
                    colors: [accent.opacity(0.22), accent.opacity(0.14), accent.opacity(0.11)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            if let celebration {
                FeastHalo(color: celebration.color)
            }
            if drawsArtwork, showsArtwork, let occasion, artworkVisibility > 0 {
                SeasonalArtwork(occasion: occasion, adventWeek: adventWeek)
                    .frame(maxWidth: .infinity, alignment: .topTrailing)
                    .padding(.top, 40)
                    // Half its old strength even at the top, where a page's
                    // title sits over it, and gone as the page scrolls, so the
                    // words passing over it never compete with the drawing.
                    .opacity(0.5 * artworkVisibility)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// The secondary background for a saint's day or a feast: concentric gold rings
/// rising from the top corner, over a glow in the celebration's own color —
/// red for a martyr, white for a confessor or a feast of the Lord.
///
/// Drawn behind the content and kept faint enough that body text keeps its
/// contrast; it is felt more than read.
struct FeastHalo: View {
    let color: LiturgicalColor

    var body: some View {
        let theme = LiturgicalTheme.resolve(color)
        GeometryReader { proxy in
            let size = min(proxy.size.width, 520)
            ZStack(alignment: .topTrailing) {
                RadialGradient(
                    colors: [theme.accent.opacity(0.22), theme.accent.opacity(0.06), .clear],
                    center: .topTrailing,
                    startRadius: 0,
                    endRadius: size * 0.95
                )
                ForEach(0..<4) { ring in
                    let diameter = size * (0.42 + CGFloat(ring) * 0.26)
                    Circle()
                        .strokeBorder(LiturgicalTheme.haloGold.opacity(0.34 - Double(ring) * 0.07), lineWidth: ring == 0 ? 2 : 1)
                        .frame(width: diameter, height: diameter)
                        .offset(x: diameter * 0.32, y: -diameter * 0.32)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topTrailing)
        }
        .clipped()
    }
}

extension View {

    func andemosPage() -> some View {
        modifier(AndemosPageBackground())
    }

    /// Puts `AndemosScreenBackground` behind a whole screen. Apply it to the scroll
    /// view, not to its content: it also lets the navigation bar slide away
    /// as the reader scrolls down and return as they scroll up.
    ///
    /// - Parameter celebration: A celebration the screen is about, honored with
    ///   the feast halo instead of today's.
    func andemosScreenBackground(honoring celebration: Celebration? = nil, accent: Color? = nil) -> some View {
        modifier(AndemosScrollingScreen(honoring: celebration, accent: accent))
    }

    /// The seasonal background behind a `List` or `Form`, in place of the
    /// system's grouped gray, with the navigation bar that slides away on
    /// scrolling down. Apply it before `searchable`, so the bar stays while
    /// the reader is searching.
    func andemosListBackground() -> some View {
        scrollContentBackground(.hidden)
            .modifier(AndemosScrollingScreen(honoring: nil, accent: nil))
    }
}

/// A scrolling page on the season's background: the navigation bar slides
/// away on scrolling down, and the seasonal drawing shows at the top of the
/// page and fades out of the way as the text scrolls over it.
private struct AndemosScrollingScreen: ViewModifier {
    let honoring: Celebration?
    let accent: Color?

    /// The distance over which the drawing fades out.
    private static let artworkFadeDistance: CGFloat = 140

    @State private var artworkVisibility: Double = 1

    func body(content: Content) -> some View {
        content
            .andemosHidesNavigationBarOnScroll()
            // Clamped to the fade's own range, so once the drawing is gone
            // further scrolling changes nothing and redraws nothing.
            .onScrollGeometryChange(for: Double.self) { geometry in
                let offset = geometry.contentOffset.y + geometry.contentInsets.top
                let faded = min(max(offset, 0), Self.artworkFadeDistance) / Self.artworkFadeDistance
                return (1 - faded).rounded(toPlaces: 2)
            } action: { _, visibility in
                artworkVisibility = visibility
            }
            .background {
                AndemosScreenBackground(honoring: honoring, accent: accent, artworkVisibility: artworkVisibility)
            }
    }
}

private extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let scale = pow(10, Double(places))
        return (self * scale).rounded() / scale
    }
}

extension LocalizedStringResource {
    /// Text that is already in the reader's language — a value computed from
    /// the calendar or a localized title — passed where an interface string is
    /// expected. It is shown as is, never looked up again.
    static func verbatim(_ text: String) -> LocalizedStringResource {
        LocalizedStringResource(String.LocalizationValue(stringLiteral: text), table: "Verbatim")
    }
}

/// The rounded, filled icon at the start of a settings row, as in the
/// Settings app. Every settings-style list in Andemos uses it, so rows line up.
struct SettingsIcon: View {
    let symbol: String
    var tint: Color = AndemosColors.accent

    @ScaledMetric(relativeTo: .body) private var scaledSide: CGFloat = 30

    /// Grows a little with the text, then stops, as in Settings: at the
    /// largest sizes the row's words need the width more than the icon does.
    private var side: CGFloat { min(scaledSide, 40) }

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: side * 0.55, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: side, height: side)
            .background {
                // The tint's deep, light-appearance value in either mode, as
                // in Settings, so the white symbol always reads.
                RoundedRectangle(cornerRadius: side * 0.24, style: .continuous)
                    .fill(tint.gradient)
                    .environment(\.colorScheme, .light)
            }
            .accessibilityHidden(true)
    }
}

/// A settings row's label: the icon tile, then the title, and an optional
/// line beneath it that starts exactly where the title does.
struct SettingsRowLabel: View {
    let title: LocalizedStringResource
    let symbol: String
    var tint: Color = AndemosColors.accent
    var subtitle: LocalizedStringResource? = nil

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            // The icon above the title, so a word like "Language" keeps the
            // row's whole width instead of breaking mid-word beside it.
            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                SettingsIcon(symbol: symbol, tint: tint)
                titles
            }
        } else {
            Label {
                titles
            } icon: {
                SettingsIcon(symbol: symbol, tint: tint)
            }
        }
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle {
                Text(subtitle)
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        // One leading edge for both lines, whatever their lengths.
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
