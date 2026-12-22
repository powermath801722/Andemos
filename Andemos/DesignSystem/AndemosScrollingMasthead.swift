//
//  AndemosScrollingMasthead.swift
//  Andemos
//
//  The navigation bar slides away once the reader scrolls down past the top
//  of a page, and stays away — even on a scroll back up — until they are back
//  at the top. A bar that came back on every small upward scroll, mid-page,
//  was more confusing than helpful. It always shows at the top of a page, on
//  pages too short to scroll, while searching, and whenever a page appears.
//
//  The way back is never lost: while the bar is away, a small Liquid Glass
//  back button floats at the top leading edge, doing what the bar's would —
//  going back a page, or to Home from a tab's first screen — and a swipe
//  from the leading edge still goes back a page.
//
//  Applied once, through the page containers — `andemosScreenBackground()`, which
//  every scrolling page and `FormationPage` put on their scroll view, and
//  `andemosListBackground()` for lists and forms — so every page behaves alike.
//

import SwiftUI
import UIKit

extension EnvironmentValues {
    /// True on every tab but Home, whose first screen has a back button to
    /// Home; the floating back button does the same there.
    @Entry var andemosTabOffersHome: Bool = false
    /// Whether the page's tab is the one on screen. Tabs stay alive when
    /// another is chosen, so a page never "appears" again on switching back.
    @Entry var andemosTabIsSelected: Bool = true
}

extension View {
    /// Hides the navigation bar once the reader scrolls down this view's
    /// scroll view, and shows it again only back at the top. Apply it to the
    /// scroll view, list, or form itself.
    func andemosHidesNavigationBarOnScroll() -> some View {
        modifier(HidesNavigationBarOnScroll())
    }
}

private struct HidesNavigationBarOnScroll: ViewModifier {
    /// How far down the page the reader must be before the bar can hide: a
    /// nudge at the top never takes it away.
    private static let threshold: CGFloat = 32
    /// Within this of the top counts as the top, where the bar comes back.
    private static let topTolerance: CGFloat = 6
    /// Where a swipe back must start while the bar is hidden, and how far
    /// it must carry.
    private static let edgeWidth: CGFloat = 18
    private static let backDistance: CGFloat = 70
    /// Movement smaller than this is jitter, not a scroll down.
    private static let jitter: CGFloat = 2
    /// Pages with less room to scroll than this keep their bar: hiding it
    /// would give a short page its whole length back and bounce it straight
    /// back to the top.
    private static let minimumScrollRange: CGFloat = 160

    @State private var isHidden = false
    /// A programmatic scroll — a jump to a section — never hides the bar.
    /// Lists don't report their phase, so the rest counts as the reader's.
    @State private var isProgrammaticScroll = false

    /// The stack the page sits in, found once it is on screen.
    @State private var stack = StackReference()

    @Environment(\.andemosReduceMotion) private var reduceMotion
    /// True while a search field on the page is in use: the field lives in
    /// the bar, so the bar stays.
    @Environment(\.isSearching) private var isSearching
    @Environment(\.andemosTabOffersHome) private var offersHome
    @Environment(\.andemosTabIsSelected) private var tabIsSelected
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .onScrollPhaseChange { _, phase in
                isProgrammaticScroll = phase == .animating
            }
            .onScrollGeometryChange(for: Position.self) { geometry in
                // Clamped to the scrollable range, so rubber-banding at either
                // end never reads as a scroll.
                let offset = geometry.contentOffset.y + geometry.contentInsets.top
                let maximum = max(geometry.contentSize.height + geometry.contentInsets.top + geometry.contentInsets.bottom - geometry.containerSize.height, 0)
                return Position(offset: min(max(offset, 0), maximum), topInset: geometry.contentInsets.top, range: maximum)
            } action: { old, new in
                // The bar itself coming or going moves the top inset; that is
                // not the reader scrolling.
                guard old.topInset == new.topInset else { return }
                if new.offset <= Self.topTolerance || new.range < Self.minimumScrollRange {
                    // Back at the top, or nothing to scroll: the bar returns.
                    setHidden(false)
                } else if !isProgrammaticScroll, !isSearching,
                          new.offset > Self.threshold, new.offset - old.offset > Self.jitter {
                    // Scrolling down, past the top. A scroll back up leaves
                    // the bar away until the top.
                    setHidden(true)
                }
            }
            .onChange(of: isSearching) { _, searching in
                if searching { setHidden(false) }
            }
            // A page the reader returns to, or a tab they switch back to,
            // opens with its bar and back button showing.
            .onAppear { isHidden = false }
            .onChange(of: tabIsSelected) { _, selected in
                if selected { isHidden = false }
            }
            .toolbarVisibility(isHidden ? .hidden : .visible, for: .navigationBar)
            // With the bar away, a strip of glass stays behind the status bar,
            // as in Safari, so the clock never sits on the page's words.
            .overlay(alignment: .top) {
                if isHidden {
                    Color.clear
                        .frame(height: 0)
                        .background(.bar, ignoresSafeAreaEdges: .top)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                        .transition(.opacity)
                }
            }
            // The bar's back button, floating while the bar is away.
            .overlay(alignment: .topLeading) {
                // Only on the tab on screen: glass escapes a hidden tab's
                // accessibilityHidden, and VoiceOver must not find it there.
                if isHidden, tabIsSelected, let back = backAction {
                    FloatingBackButton(label: back.label, action: back.perform)
                        .padding(.leading, AndemosSpacing.standard)
                        .padding(.top, AndemosSpacing.xSmall)
                        .transition(.opacity)
                }
            }
            // A sheet's way out, floating while its bar is away.
            .overlay(alignment: .topTrailing) {
                if isHidden, let close = closeAction {
                    FloatingBackButton(label: "Close", systemImage: "xmark", identifier: "floating.close", action: close)
                        .padding(.trailing, AndemosSpacing.standard)
                        .padding(.top, AndemosSpacing.xSmall)
                        .transition(.opacity)
                }
            }
            // The system's swipe back takes no touches while its bar is
            // hidden, so a drag that starts at the leading edge stands in for
            // it until the bar returns — alongside the page's own scrolling,
            // never instead of it. The way back is always a swipe away.
            .simultaneousGesture(edgeSwipeBack, including: isHidden ? .all : .subviews)
            .background { StackFinder(stack: stack).frame(width: 0, height: 0) }
    }

    /// What the hidden bar's back button would do here: go back a page on a
    /// pushed page, or to Home on a tab's first screen. Nothing on Home's
    /// first screen or a sheet's, which have no back button either.
    private var backAction: (label: LocalizedStringResource, perform: () -> Void)? {
        if stack.isPushed {
            return ("Back", { stack.popIfPushed() })
        }
        if offersHome, !stack.isPresented, let appEnvironment {
            return ("Back to Home", { appEnvironment.requestedTab = .home })
        }
        return nil
    }

    /// On a sheet's first screen the bar's Done or Cancel is away with it, so
    /// a floating close button stands in — unless the sheet refuses to be
    /// swiped away, where closing could lose the reader's work.
    private var closeAction: (() -> Void)? {
        guard stack.isPresented, !stack.isPushed, !stack.isModalInPresentation else { return nil }
        return { dismiss() }
    }

    /// A swipe from the leading edge, mostly sideways and far enough to mean
    /// it, goes back a page.
    private var edgeSwipeBack: some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .global)
            .onEnded { drag in
                let travel = max(drag.translation.width, drag.predictedEndTranslation.width)
                if drag.startLocation.x <= Self.edgeWidth,
                   travel > Self.backDistance,
                   abs(drag.translation.height) < drag.translation.width {
                    stack.popIfPushed()
                }
            }
    }

    private func setHidden(_ hidden: Bool) {
        guard hidden != isHidden else { return }
        if reduceMotion {
            isHidden = hidden
        } else {
            withAnimation(.easeInOut(duration: AndemosMotion.mastheadSlide)) { isHidden = hidden }
        }
    }

    private struct Position: Equatable {
        var offset: CGFloat
        var topInset: CGFloat
        /// How far the page can scroll in all.
        var range: CGFloat
    }
}

// MARK: - Floating back button

/// A small round Liquid Glass back button, just below the status bar.
private struct FloatingBackButton: View {
    let label: LocalizedStringResource
    var systemImage = "chevron.backward"
    var identifier = "floating.back"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.andemos(.body).weight(.semibold))
                .foregroundStyle(AndemosColors.accent)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
        // One size, as the bar's own chevron is; the label carries the
        // meaning for VoiceOver and Voice Control.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityLabel(Text(label))
        .accessibilityIdentifier(identifier)
    }
}

// MARK: - Edge swipe back

/// The navigation controller a page sits in.
@MainActor
private final class StackReference {
    weak var navigation: UINavigationController?

    /// Whether the page was pushed onto its stack, so it has a back button.
    var isPushed: Bool { (navigation?.viewControllers.count ?? 1) > 1 }

    /// Whether the stack is in a sheet or cover rather than a tab.
    var isPresented: Bool { navigation?.presentingViewController != nil }

    /// Whether the sheet refuses an interactive dismissal
    /// (`interactiveDismissDisabled`), checked up the chain of containers.
    var isModalInPresentation: Bool {
        var controller: UIViewController? = navigation
        while let current = controller {
            if current.isModalInPresentation { return true }
            controller = current.parent
        }
        return navigation?.presentingViewController?.presentedViewController?.isModalInPresentation ?? false
    }

    /// Goes back one page, if the page was pushed; a tab's first screen or a
    /// sheet's stays where it is.
    func popIfPushed() {
        guard let navigation, navigation.viewControllers.count > 1,
              navigation.transitionCoordinator == nil else { return }
        navigation.popViewController(animated: true)
    }
}

/// Finds the navigation controller around the page once it is on screen.
private struct StackFinder: UIViewRepresentable {
    let stack: StackReference

    func makeUIView(context: Context) -> FinderView { FinderView(stack: stack) }
    func updateUIView(_ uiView: FinderView, context: Context) {}

    final class FinderView: UIView {
        let stack: StackReference

        init(stack: StackReference) {
            self.stack = stack
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            // After the stack has finished placing the page.
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.stack.navigation = self.navigationController
            }
        }

        private var navigationController: UINavigationController? {
            var responder: UIResponder? = self
            while let next = responder?.next {
                if let controller = next as? UIViewController, let navigation = controller.navigationController {
                    return navigation
                }
                responder = next
            }
            return nil
        }
    }
}
