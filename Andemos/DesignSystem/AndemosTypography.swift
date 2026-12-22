//
//  AndemosTypography.swift
//  Andemos
//
//  Editorial voice built on semantic text styles, so every label scales with
//  Dynamic Type. Fixed point sizes are not used for anything a reader needs.
//
//  Andemos speaks in two typefaces of its own, bundled in `Fonts/` under the
//  SIL Open Font License:
//  - EB Garamond, a Garamond revived from a 1592 specimen, for titles,
//    headings, and the words of prayers and Scripture — the voice of a
//    printed missal;
//  - Source Sans 3 for reading text, buttons, and controls, chosen for how
//    clearly it reads at small sizes.
//  Both are set a little larger than the system's sizes for the same style,
//  because their lowercase letters are smaller, so text reads at the same
//  comfortable size. Every style is tied to a Dynamic Type text style, so it
//  grows and shrinks with the reader's setting.
//

import SwiftUI
import UIKit

/// The two typefaces and their sizes at the default text size.
enum AndemosTypeface {
    static let serifFamily = "EB Garamond"
    static let sansFamily = "Source Sans 3"

    /// Source Sans 3 at the default text size, per text style.
    static func sansSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: 35
        case .title: 29
        case .title2: 23
        case .title3: 21
        case .headline: 18
        case .body: 18
        case .callout: 17
        case .subheadline: 16
        case .footnote: 14
        case .caption: 13
        case .caption2: 12
        default: 18
        }
    }

    /// EB Garamond at the default text size, per text style. Its lowercase
    /// is smaller still, so it is set larger again.
    static func serifSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: 39
        case .title: 33
        case .title2: 27
        case .title3: 24
        case .headline: 21
        case .body: 21
        case .callout: 20
        case .subheadline: 18
        case .footnote: 16
        case .caption: 15
        case .caption2: 14
        default: 21
        }
    }

    /// Gives navigation bar titles the missal's voice. Called once at launch;
    /// the titles still scale with Dynamic Type.
    @MainActor
    static func applyToNavigationBars() {
        let appearance = UINavigationBar.appearance()
        if let title = scaledUIFont(family: serifFamily, size: 20, weight: .semibold, style: .headline) {
            appearance.titleTextAttributes = [.font: title]
        }
        if let large = scaledUIFont(family: serifFamily, size: 36, weight: .medium, style: .largeTitle) {
            appearance.largeTitleTextAttributes = [.font: large]
        }
        // Search fields are drawn by UIKit, so they take the reading face here.
        if let search = scaledUIFont(family: sansFamily, size: 18, weight: .regular, style: .body) {
            UISearchTextField.appearance().font = search
        }
    }

    private static func scaledUIFont(family: String, size: CGFloat, weight: UIFont.Weight, style: UIFont.TextStyle) -> UIFont? {
        let descriptor = UIFontDescriptor(fontAttributes: [
            .family: family,
            .traits: [UIFontDescriptor.TraitKey.weight: weight]
        ])
        let font = UIFont(descriptor: descriptor, size: size)
        // A missing font falls back to the system's; keep the system's own
        // title then, rather than a fallback at the wrong size.
        guard font.familyName == family else { return nil }
        return UIFontMetrics(forTextStyle: style).scaledFont(for: font)
    }
}

extension Font {
    /// Source Sans 3 for a text style: reading text, buttons, and controls.
    /// The headline style is semibold, as the system's is.
    static func andemos(_ style: Font.TextStyle) -> Font {
        let font = Font.custom(AndemosTypeface.sansFamily, size: AndemosTypeface.sansSize(style), relativeTo: style)
        return style == .headline ? font.weight(.semibold) : font
    }

    /// EB Garamond for a text style: titles, headings, prayers, Scripture.
    static func andemosSerif(_ style: Font.TextStyle) -> Font {
        let font = Font.custom(AndemosTypeface.serifFamily, size: AndemosTypeface.serifSize(style), relativeTo: style)
        return style == .headline ? font.weight(.semibold) : font
    }
}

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
            .font(.andemosSerif(.largeTitle))
            .fontWeight(.medium)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Section headline inside a card.
    func andemosHeadline() -> some View {
        self
            .font(.andemosSerif(.title2))
            .fontWeight(.medium)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// The words of a prayer or of Scripture: serif, at a reading size, with
    /// room between the lines as on a missal's page. Only how they look is
    /// set here; the words themselves are never changed.
    func andemosSacredText() -> some View {
        self
            .font(.andemosSerif(.title3))
            .lineSpacing(6)
            .fixedSize(horizontal: false, vertical: true)
            .textSelection(.enabled)
    }

    /// Body copy that is allowed to wrap to as many lines as it needs.
    func andemosBody() -> some View {
        self
            .font(.andemos(.body))
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Supporting copy. The floor for any disclosure a reader must act on is
    /// `.footnote` — never `.caption2`.
    func andemosSupporting() -> some View {
        self
            .font(.andemos(.footnote))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// A legal, financial, or doctrinal disclosure. Must stay readable, so it does
    /// not get the smallest style and does not get a low-contrast grey.
    func andemosDisclosure() -> some View {
        self
            .font(.andemos(.footnote))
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
            .font(.andemos(.subheadline).weight(.semibold))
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
