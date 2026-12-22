//
//  AroundTheWorldList.swift
//  Andemos
//
//  What other countries keep on the chosen day — their own saints, and the
//  feasts they raise — so a reader can celebrate with the Church elsewhere.
//  The first few show; the rest wait behind Show all.
//

import SwiftUI

struct AroundTheWorldList: View {
    let day: LiturgicalDay
    let nation: NationalCalendar

    @State private var showsAll = false

    private static let firstFew = 3

    /// Other countries' days, less any this calendar already keeps today
    /// and any a Sunday or a greater feast here would outrank.
    private var entries: [NationalCalendar.Elsewhere] {
        let parts = Calendar.liturgical.dateComponents([.month, .day], from: day.date)
        guard let month = parts.month, let dayOfMonth = parts.day else { return [] }
        let keptHere = Set((day.celebrations + day.optionalMemorials).map(\.id))
        return nation.elsewhere(month: month, day: dayOfMonth).filter { entry in
            !keptHere.contains(entry.celebrationID) && (day.rank < .sunday || entry.rank > day.rank)
        }
    }

    var body: some View {
        let entries = entries
        if !entries.isEmpty {
            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                Text("Around the world").andemosEyebrow()
                ForEach(showsAll ? entries : Array(entries.prefix(Self.firstFew))) { entry in
                    row(entry)
                }
                if entries.count > Self.firstFew {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { showsAll.toggle() }
                    } label: {
                        Label(showsAll ? "Show fewer" : "Show all \(entries.count)",
                              systemImage: showsAll ? "chevron.up" : "chevron.down")
                            .font(.andemos(.subheadline).weight(.semibold))
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(AndemosColors.accent)
                }
            }
            .padding(.top, AndemosSpacing.xSmall)
            // A new day starts folded again.
            .onChange(of: day.date) { showsAll = false }
        }
    }

    @ViewBuilder
    private func row(_ entry: NationalCalendar.Elsewhere) -> some View {
        let label = HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.small) {
            Image(systemName: "globe")
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text("\(entry.calendar.name) · \(entry.title) · \(NationalWitness.plainTitle(for: entry.rank, title: entry.title))")
                .font(.andemos(.footnote))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        if let witness = NationalWitness.witness(forCelebrationID: entry.celebrationID) {
            NavigationLink {
                NationalWitnessView(witness: witness)
            } label: {
                HStack(alignment: .firstTextBaseline) {
                    label
                    Image(systemName: "chevron.right")
                        .font(.andemos(.caption).weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } else {
            label.accessibilityElement(children: .combine)
        }
    }
}
