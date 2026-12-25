//
//  InAppBrowser.swift
//  Andemos
//
//  A built-in browser, so a source — the Catechism, the Summa Theologiae, the
//  Bible, a USCCB PDF, a parish's website — opens inside Andemos instead of
//  sending the reader out to Safari.
//
//  `inAppBrowsing()` replaces the `openURL` action for everything beneath it,
//  so every `Link` in the app opens web pages here without each screen doing
//  anything. Telephone numbers, Maps directions, and other non-web links still
//  go to the app that handles them.
//

import SwiftUI
import WebKit

/// One web page or PDF, with back, forward, reload, and share.
struct InAppBrowser: View {
    let url: URL

    @State private var page = InAppBrowser.makePage()

    /// A page with a non-persistent data store: cookies, cache, and site
    /// storage live in memory and are gone when the browser closes, so a
    /// website visited from Andemos leaves nothing on the device.
    static func makePage() -> WebPage {
        var configuration = WebPage.Configuration()
        configuration.websiteDataStore = .nonPersistent()
        return WebPage(configuration: configuration)
    }
    @Environment(\.dismiss) private var dismiss

    private var title: String {
        page.title.isEmpty ? (url.host() ?? url.absoluteString) : page.title
    }

    var body: some View {
        NavigationStack {
            WebView(page)
                .webViewBackForwardNavigationGestures(.enabled)
                .webViewMagnificationGestures(.enabled)
                .webViewLinkPreviews(.enabled)
                .webViewTextSelection(.enabled)
                .overlay(alignment: .top) {
                    if page.isLoading {
                        ProgressView(value: page.estimatedProgress)
                            .progressViewStyle(.linear)
                            .tint(AndemosColors.accent)
                    }
                }
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done") { dismiss() }
                    }
                    ToolbarItemGroup(placement: .bottomBar) {
                        Button("Back", systemImage: "chevron.backward") {
                            if let item = page.backForwardList.backList.last { page.load(item) }
                        }
                        .disabled(page.backForwardList.backList.isEmpty)

                        Button("Forward", systemImage: "chevron.forward") {
                            if let item = page.backForwardList.forwardList.first { page.load(item) }
                        }
                        .disabled(page.backForwardList.forwardList.isEmpty)

                        Spacer()

                        ShareLink(item: page.url ?? url)

                        Button("Reload", systemImage: "arrow.clockwise") {
                            page.reload()
                        }
                    }
                }
        }
        .task {
            page.load(URLRequest(url: url))
        }
    }
}

/// A URL presented in the browser sheet.
private struct BrowsedPage: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

/// Opens web links beneath it in `InAppBrowser`.
private struct InAppBrowsing: ViewModifier {
    @State private var browsing: BrowsedPage?

    func body(content: Content) -> some View {
        content
            .environment(\.openURL, OpenURLAction { url in
                guard let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http" else {
                    return .systemAction
                }
                // The browser upgrades to HTTPS, which App Transport Security requires.
                var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
                components?.scheme = "https"
                browsing = BrowsedPage(url: components?.url ?? url)
                return .handled
            })
            .sheet(item: $browsing) { page in
                InAppBrowser(url: page.url)
                    .andemosDisplayPreferences()
            }
    }
}

extension View {
    /// Opens every web link beneath this view in Andemos's built-in browser.
    func inAppBrowsing() -> some View {
        modifier(InAppBrowsing())
    }
}
