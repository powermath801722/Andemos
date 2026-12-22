//
//  AndemosLists.swift
//  Andemos
//
//  Lists and forms on the season's parchment instead of the system's white.
//
//  SwiftUI gives each row of a List its own background and offers no way to
//  change it from outside the List, so every list and form in Andemos is an
//  `AndemosList` or `AndemosForm`: the system's own control, with its rows'
//  background set once, from the inside, to the season-tinted surface. A row
//  that sets its own background (a card drawn edge to edge) still wins.
//

import SwiftUI

/// A `List` whose rows sit on the season's parchment.
struct AndemosList<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        List {
            Group { content }
                .andemosRowSurface()
        }
    }
}

/// A `Form` whose rows sit on the season's parchment.
struct AndemosForm<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        Form {
            Group { content }
                .andemosRowSurface()
        }
    }
}

extension View {
    /// The season's parchment behind list rows, with separators in the same
    /// hairline as the cards' edges.
    func andemosRowSurface() -> some View {
        listRowBackground(AndemosColors.surface)
            .listRowSeparatorTint(AndemosColors.hairline)
    }
}
