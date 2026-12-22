//
//  HomeShortcuts.swift
//  Andemos
//
//  Home's shortcuts: ten small glass tiles that sort the rest of Andemos into
//  the places people go most, each one tap from Home. A page opens over Home,
//  with the back button to it; Learn and Give switch tabs, whose first
//  screens have their own button back to Home. Confession times opens the
//  Parish tab at its Mass and confession times.
//

import SwiftUI

/// A place a Home shortcut goes.
enum HomeShortcut: String, CaseIterable, Identifiable {
    case pray, massReadings, calendar, saints, library
    case findParish, confession, reminders, give, learn

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .pray: "Pray"
        case .massReadings: "Mass readings"
        case .calendar: "Calendar"
        case .saints: "Saints"
        case .library: "Library"
        case .findParish: "Find a parish"
        case .confession: "Confession times"
        case .reminders: "Reminders"
        case .give: "Give"
        case .learn: "Learn"
        }
    }

    /// What VoiceOver adds after the title.
    var hint: LocalizedStringResource {
        switch self {
        case .pray: "Prayers, the Rosary, and guided prayer"
        case .massReadings: "Opens today’s readings, from the USCCB"
        case .calendar: "The liturgical calendar"
        case .saints: "Every saint, with their stories"
        case .library: "Every book and source in Andemos"
        case .findParish: "Search for a parish anywhere"
        case .confession: "Opens the Parish tab at its Mass and confession times"
        case .reminders: "Your prayer reminders"
        case .give: "Opens the Give tab"
        case .learn: "Opens the Learn tab"
        }
    }

    var symbol: String {
        switch self {
        case .pray: "hands.and.sparkles"
        case .massReadings: "book.pages"
        case .calendar: "calendar"
        case .saints: "person.3.sequence"
        case .library: "books.vertical"
        case .findParish: "mappin.and.ellipse"
        case .confession: "arrow.uturn.backward.circle"
        case .reminders: "bell"
        case .give: "heart"
        case .learn: "book.closed"
        }
    }
}

struct HomeShortcutGrid: View {
    let environment: AppEnvironment

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.andemosTabIsSelected) private var tabIsSelected

    /// Four to a row at the usual sizes, then three, then two; at the largest
    /// sizes one to a row, laid out sideways, so "Confession" is never
    /// broken across two lines.
    private var columnCount: Int {
        switch dynamicTypeSize {
        case ...DynamicTypeSize.large: 4
        case ...DynamicTypeSize.xxLarge: 3
        case ...DynamicTypeSize.accessibility2: 2
        default: 1
        }
    }

    var body: some View {
        // While another tab is on screen the tiles keep their place but are
        // not drawn, so neither VoiceOver nor a test finds a hidden
        // "Calendar" behind the More tab's: the tab's own opacity and
        // accessibilityHidden don't reach the glass.
        if tabIsSelected {
            grid
        } else {
            grid.hidden()
        }
    }

    @ViewBuilder
    private var grid: some View {
        let count = columnCount
        let rows = stride(from: 0, to: HomeShortcut.allCases.count, by: count).map {
            Array(HomeShortcut.allCases[$0..<min($0 + count, HomeShortcut.allCases.count)])
        }
        GlassEffectContainer(spacing: AndemosSpacing.small) {
            // A grid rather than a lazy one, so every tile in a row is as
            // tall as the tallest.
            Grid(horizontalSpacing: AndemosSpacing.small, verticalSpacing: AndemosSpacing.small) {
                ForEach(rows, id: \.first) { row in
                    GridRow {
                        ForEach(row) { shortcut in
                            tile(for: shortcut)
                        }
                        // An empty cell keeps a short last row's tiles the
                        // width of the rest.
                        ForEach(row.count..<count, id: \.self) { _ in
                            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                        }
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Shortcuts")
    }

    @ViewBuilder
    private func tile(for shortcut: HomeShortcut) -> some View {
        let label = HomeShortcutTile(shortcut: shortcut, isWide: columnCount == 1)
        Group {
            switch shortcut {
            case .massReadings:
                if let url = HomeView.massReadingsURL(for: AndemosClock.now) {
                    Link(destination: url) { label }
                }
            case .give:
                Button { environment.requestedTab = .give } label: { label }
            case .learn:
                Button { environment.requestedTab = .learn } label: { label }
            case .confession:
                Button {
                    environment.requestedParishSection = "times"
                    environment.requestedTab = .parish
                } label: { label }
            default:
                NavigationLink { page(for: shortcut) } label: { label }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(shortcut.title))
        .accessibilityHint(Text(shortcut.hint))
        // Kept from the readings row this tile replaced.
        .accessibilityIdentifier(shortcut == .massReadings ? "home.massReadings" : "home.shortcut.\(shortcut.rawValue)")
    }

    /// The pages that open over Home, with the back button to it.
    @ViewBuilder
    private func page(for shortcut: HomeShortcut) -> some View {
        switch shortcut {
        case .pray: FormationThemeDestination(theme: .prayer)
        case .calendar: LiturgicalCalendarView(environment: environment)
        case .saints: CloudOfWitnessesView()
        case .library: LibraryView()
        case .findParish: ParishSearchView(environment: environment)
        case .reminders: PrayerTimesView()
        case .massReadings, .confession, .give, .learn: EmptyView()
        }
    }
}

/// One shortcut: a symbol in the season's color over its name, on glass.
private struct HomeShortcutTile: View {
    let shortcut: HomeShortcut
    /// One to a row: the symbol beside the name rather than above it.
    var isWide = false

    var body: some View {
        let layout = isWide
            ? AnyLayout(HStackLayout(spacing: AndemosSpacing.medium))
            : AnyLayout(VStackLayout(spacing: AndemosSpacing.xSmall))
        layout {
            Image(systemName: shortcut.symbol)
                .font(.andemos(.title3).weight(.medium))
                .foregroundStyle(AndemosColors.accent)
                // Side by side, one width for every symbol, so the names
                // line up.
                .frame(width: isWide ? 56 : nil, height: 28)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .accessibilityHidden(true)
            Text(shortcut.title)
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(isWide ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
            if isWide { Spacer(minLength: 0) }
        }
        .padding(.horizontal, isWide ? AndemosSpacing.small : 0)
        // Every tile in a row as tall as the tallest.
        .frame(maxWidth: .infinity, minHeight: 60, maxHeight: .infinity)
        .padding(.horizontal, AndemosSpacing.xSmall)
        .padding(.vertical, AndemosSpacing.small)
        .contentShape(RoundedRectangle(cornerRadius: AndemosRadius.medium, style: .continuous))
        .glassEffect(.regular.tint(AndemosColors.accent.opacity(0.08)).interactive(),
                     in: RoundedRectangle(cornerRadius: AndemosRadius.medium, style: .continuous))
    }
}
