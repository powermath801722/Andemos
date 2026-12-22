//
//  AndemosTabBar.swift
//  Andemos
//
//  A floating Liquid Glass tab bar. It collapses to a small pill while the
//  reader scrolls down, stays a pill while they scroll back up through the
//  page, and returns in full at the top — or whenever the pill is tapped — so
//  the page gets the whole screen. With large text the tabs scroll sideways
//  rather than shrinking.
//

import SwiftUI

struct AndemosTabBar: View {
    /// The height every tab reserves at its bottom edge so the last row of
    /// content can scroll clear of the bar. Constant whether or not the bar is
    /// minimized, so minimizing never shifts the content under the reader.
    static let reservedHeight: CGFloat = 64

    @Binding var selection: AndemosTab
    @Binding var isMinimized: Bool
    /// Called when the reader taps the tab already selected.
    var onReselect: (AndemosTab) -> Void = { _ in }

    @Environment(\.andemosReduceMotion) private var reduceMotion
    @Environment(\.liturgicalPalette) private var palette
    @Environment(\.colorSchemeContrast) private var contrast

    /// The glass, faintly stained with the season's companion color, like
    /// light through a church window. Plain glass under Increase Contrast.
    private var stainedGlass: Glass {
        contrast == .increased ? .regular.interactive() : .regular.tint(palette.primary.opacity(0.12)).interactive()
    }
    @Namespace private var glassNamespace

    var body: some View {
        GlassEffectContainer {
            Group {
                if isMinimized {
                    minimizedPill
                } else {
                    expandedBar
                }
            }
        }
        // Capped like the system tab bar, which keeps its labels legible at
        // the largest text sizes by showing them in the Large Content
        // Viewer (touch and hold) instead of crowding them together.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.horizontal, AndemosSpacing.standard)
        .padding(.bottom, AndemosSpacing.xSmall)
        .frame(height: Self.reservedHeight, alignment: .bottom)
        .animation(reduceMotion ? nil : .spring(duration: 0.35, bounce: 0.2), value: isMinimized)
    }

    // MARK: - Expanded

    private var expandedBar: some View {
        // The tabs share the width evenly; when large text makes them too wide
        // to fit, the same row scrolls instead.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 2) {
                ForEach(AndemosTab.allCases) { tab in
                    tabButton(tab, fillsWidth: true)
                }
            }
            .padding(.horizontal, 6)
            .frame(height: 56)

            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 2) {
                        ForEach(AndemosTab.allCases) { tab in
                            tabButton(tab, fillsWidth: false)
                                .id(tab)
                        }
                    }
                    .padding(.horizontal, 6)
                }
                .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
                .frame(height: 56)
                .onAppear { proxy.scrollTo(selection, anchor: .center) }
                .onChange(of: selection) { _, tab in
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                        proxy.scrollTo(tab, anchor: .center)
                    }
                }
            }
        }
        .clipShape(.capsule)
        .glassEffect(stainedGlass, in: .capsule)
        .glassEffectID("tabBar", in: glassNamespace)
    }

    private func tabButton(_ tab: AndemosTab, fillsWidth: Bool) -> some View {
        let isSelected = tab == selection
        return Button {
            if tab == selection { onReselect(tab) }
            selection = tab
        } label: {
            VStack(spacing: 2) {
                Image(systemName: tab.symbol)
                    .symbolVariant(isSelected ? .fill : .none)
                    .font(.system(size: 18, weight: .medium))
                    .frame(height: 22)
                    // Decorative: Practice's checkmark would otherwise read
                    // as a selection mark on every tab. Named for its tab and
                    // stripped of the symbol's own Selected trait, so not even
                    // the automation layer beneath the tab calls it "Selected".
                    .accessibilityLabel(tab.title)
                    .accessibilityRemoveTraits(.isSelected)
                    .accessibilityHidden(true)
                Text(tab.title)
                    .font(.andemos(.caption2).weight(isSelected ? .semibold : .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(isSelected ? AndemosColors.accent : Color.primary)
            // Narrow enough that all six tabs fit an iPhone's width at default
            // text sizes, so the bar sits still instead of scrolling sideways.
            .frame(minWidth: 46, maxWidth: fillsWidth ? .infinity : nil)
            .padding(.horizontal, 2)
            .frame(height: 46)
            .background {
                if isSelected {
                    // The season's color running into its companion, edged
                    // in the companion, so the chosen tab is plainly lit.
                    Capsule()
                        .fill(LinearGradient(
                            colors: [AndemosColors.accent.opacity(0.16), palette.secondary.opacity(0.18)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .overlay {
                            Capsule().strokeBorder(palette.secondary.opacity(0.45), lineWidth: 0.75)
                        }
                }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        // The default large content view, from the tab's own label. A custom
        // `Label` with the tab's symbol was itself exposed to VoiceOver, each
        // symbol under its own name — Practice's checkmark as "Selected",
        // Give's heart as "Love" — inside every tab.
        .accessibilityShowsLargeContentViewer()
        // One element per tab, read as its name alone, Selected only when it is.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tab.title)
        .accessibilityIdentifier("tab.\(tab.rawValue)")
        .accessibilityRemoveTraits(isSelected ? [] : .isSelected)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: - Minimized

    /// The current destination only. Tapping it brings the full bar back.
    private var minimizedPill: some View {
        HStack {
            Button {
                isMinimized = false
            } label: {
                HStack(spacing: AndemosSpacing.small) {
                    Image(systemName: selection.symbol)
                        .symbolVariant(.fill)
                        .font(.system(size: 16, weight: .semibold))
                    Text(selection.title)
                        .font(.andemos(.footnote).weight(.semibold))
                    Image(systemName: "chevron.up")
                        .font(.andemos(.caption2).weight(.bold))
                        .foregroundStyle(.secondary)
                }
                .foregroundStyle(AndemosColors.accent)
                .padding(.horizontal, AndemosSpacing.standard)
                .frame(height: 44)
                .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .glassEffect(stainedGlass, in: .capsule)
            .glassEffectID("tabBar", in: glassNamespace)
            .accessibilityLabel("\(selection.title). Show all destinations")

            Spacer(minLength: 0)
        }
    }
}

// MARK: - Scroll tracking

/// Minimizes the tab bar after the reader scrolls a little way down, and
/// restores it only when they return to the top of the page — scrolling back
/// up through the middle leaves the screen to the content. The pill restores
/// it on demand.
struct MinimizesTabBarOnScroll: ViewModifier {
    @Binding var isMinimized: Bool

    /// How far down the page the reader must be before the bar minimizes, and
    /// how close to the top before it returns.
    private let threshold: CGFloat = 28

    func body(content: Content) -> some View {
        content.onScrollGeometryChange(for: CGFloat.self) { geometry in
            // Clamped to the scrollable range, so rubber-banding at either end
            // doesn't read as movement.
            let offset = geometry.contentOffset.y + geometry.contentInsets.top
            let maximum = max(geometry.contentSize.height + geometry.contentInsets.top + geometry.contentInsets.bottom - geometry.containerSize.height, 0)
            return min(max(offset, 0), maximum)
        } action: { old, new in
            if new < threshold {
                if isMinimized { isMinimized = false }
            } else if new > old, !isMinimized {
                isMinimized = true
            }
        }
    }
}

extension View {
    func minimizesTabBarOnScroll(_ isMinimized: Binding<Bool>) -> some View {
        modifier(MinimizesTabBarOnScroll(isMinimized: isMinimized))
    }
}
