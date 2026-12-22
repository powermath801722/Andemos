//
//  AndemosTypography.swift
//  Andemos
//
//  Editorial voice built on semantic text styles, so every label scales with
//  Dynamic Type. Fixed point sizes are not used for anything a reader needs.
//

import SwiftUI

extension View {

    /// The small tracked label of an architectural field journal.
    ///
    /// Uses `.caption` rather than a fixed 9–11pt size so it scales. Tracking is
    /// reduced at accessibility sizes, where wide letter-spacing hurts legibility.
    func andemosEyebrow(tracking: CGFloat = 1.4) -> some View {
        modifier(AndemosEyebrow(tracking: tracking))
    }

    /// Page-level editorial headline.
    func andemosDisplay() -> some View {
        self
            .font(.system(.largeTitle, design: .serif))
            .fontWeight(.regular)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Section headline inside a card.
    func andemosHeadline() -> some View {
        self
            .font(.system(.title2, design: .serif))
            .fontWeight(.regular)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// The words of a prayer or of Scripture: serif, at a reading size, with
    /// room between the lines as on a missal's page. Only how they look is
    /// set here; the words themselves are never changed.
    func andemosSacredText() -> some View {
        self
            .font(.system(.title3, design: .serif))
            .lineSpacing(6)
            .fixedSize(horizontal: false, vertical: true)
            .textSelection(.enabled)
    }

    /// Body copy that is allowed to wrap to as many lines as it needs.
    func andemosBody() -> some View {
        self
            .font(.body)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Supporting copy. The floor for any disclosure a reader must act on is
    /// `.footnote` — never `.caption2`.
    func andemosSupporting() -> some View {
        self
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// A legal, financial, or doctrinal disclosure. Must stay readable, so it does
    /// not get the smallest style and does not get a low-contrast grey.
    func andemosDisclosure() -> some View {
        self
            .font(.footnote)
            .foregroundStyle(AndemosColors.mutedText)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private struct AndemosEyebrow: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let tracking: CGFloat

    // Sentence case at reading weight: a quiet label over a section, the way
    // a missal marks its parts, rather than shouting small capitals. The
    // `tracking` parameter is kept so existing call sites read the same.
    func body(content: Content) -> some View {
        content
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AndemosColors.mutedText)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Runs a change with the house animation, honoring Reduce Motion.
///
/// A critical action is never delayed by an animation: the state change happens
/// either way, only the transition is dropped.
@MainActor
func andemosAnimated(
    reduceMotion: Bool,
    duration: Double = AndemosMotion.practiceCompletion,
    _ change: () -> Void
) {
    if reduceMotion {
        change()
    } else {
        withAnimation(.easeInOut(duration: duration), change)
    }
}
