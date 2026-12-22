//
//  MassGuideViews.swift
//  Andemos
//
//  The Mass, part by part: every word in Latin with a translation beside it,
//  where the words come from in Scripture, what the Church teaches they mean,
//  what the Fathers said, and the other readings of tradition, each labelled.
//  For study before and after Mass — Mass Mode stays quiet during it.
//

import SwiftUI

struct MassGuideView: View {
    @State private var query = ""

    private let theme = FormationTheme.sacramentalLife

    private var isSearching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        FormationPage(title: "The Mass, part by part") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: theme.title,
                title: "The Mass, part by part",
                subtitle: "What is said, in Latin and in English; where it comes from; and what it means",
                symbol: "book.pages"
            )

            TextField("Search the Mass — a word, in Latin or English", text: $query)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .accessibilityIdentifier("massGuide.search")

            if isSearching {
                let results = MassGuide.search(query)
                let special = MassGuide.searchCelebrations(query)
                StudyBlock(eyebrow: "Search", title: "\(results.count + special.count) results", tint: theme.tint) {
                    if results.isEmpty && special.isEmpty {
                        Text("Nothing in the Mass matches that. Try “Kyrie”, “peace”, “Exsultet”, or “Low Mass”.").andemosSupporting()
                    }
                    ForEach(results) { part in partRow(part) }
                    ForEach(special) { celebration in MassCelebrationRow(celebration: celebration, tint: theme.tint) }
                }
            } else {
                Text(MassGuide.translationNote).andemosSupporting()

                ForEach(MassSection.allCases) { section in
                    StudyBlock(eyebrow: "Part \(section.number) of 5", title: .verbatim(section.title), tint: theme.tint) {
                        Text(section.summary).andemosSupporting()
                        ForEach(MassGuide.parts(in: section)) { part in partRow(part) }
                    }
                }

                ForEach(MassCelebration.Kind.allCases, id: \.self) { kind in
                    StudyBlock(eyebrow: "Beyond Sunday", title: .verbatim(kind.title), tint: theme.tint) {
                        ForEach(MassGuide.celebrations(of: kind)) { celebration in
                            MassCelebrationRow(celebration: celebration, tint: theme.tint)
                        }
                    }
                }

                StudyBlock(eyebrow: "Further study", title: "The whole Mass", tint: theme.tint) {
                    ForEach(MassGuide.furtherStudy + MassGuide.generalStudy) { link in
                        MassStudyLinkRow(link: link, tint: theme.tint)
                    }
                }

                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Text("Sources").andemosEyebrow()
                    ForEach(MassGuide.sources, id: \.self) { source in
                        Label(source, systemImage: "text.book.closed")
                            .font(.andemos(.caption))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Text("Teaching notes are Andemos's summaries of the Catechism and the General Instruction, and await theological review. Symbolic readings are marked: they are the devotion of tradition, not doctrine.")
                    .andemosDisclosure()
            }
        }
        .inAppBrowsing()
    }

    private func partRow(_ part: MassPart) -> some View {
        NavigationLink {
            MassPartView(part: part)
        } label: {
            FormationLinkRow(title: .verbatim(part.title), detail: .verbatim(part.latinTitle), symbol: part.section.symbolName, tint: theme.tint)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("massGuide.\(part.id)")
    }
}

/// One part of the Mass, in full.
struct MassPartView: View {
    let part: MassPart

    @State private var showsLatin = true
    private let theme = FormationTheme.sacramentalLife

    private var neighbours: (previous: MassPart?, next: MassPart?) {
        guard let index = MassGuide.all.firstIndex(of: part) else { return (nil, nil) }
        let previous = index > 0 ? MassGuide.all[index - 1] : nil
        let next = index + 1 < MassGuide.all.count ? MassGuide.all[index + 1] : nil
        return (previous, next)
    }

    var body: some View {
        FormationPage(title: part.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: part.section.title,
                title: part.title,
                subtitle: part.latinTitle,
                symbol: part.section.symbolName
            )

            Text(part.summary)
                .font(.andemosSerif(.body))
                .fixedSize(horizontal: false, vertical: true)
            if let posture = part.posture {
                Label(posture, systemImage: "figure.stand")
                    .font(.andemos(.subheadline))
                    .foregroundStyle(.secondary)
            }

            if !part.lines.isEmpty {
                StudyBlock(eyebrow: "The words", title: "What is said", tint: theme.tint) {
                    Toggle("Show the Latin", isOn: $showsLatin)
                        .font(.andemos(.subheadline))
                        .tint(theme.tint)
                    ForEach(Array(part.lines.enumerated()), id: \.offset) { _, line in
                        MassLineView(line: line, showsLatin: showsLatin, tint: theme.tint)
                    }
                    Text(MassGuide.translationNote)
                        .font(.andemos(.caption))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let note = part.note {
                        Label(note, systemImage: "info.circle")
                            .font(.andemos(.caption))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let url = MassGuide.officialEnglish {
                        Link(destination: url) {
                            Label("The official English, from the bishops", systemImage: "arrow.up.right.square")
                                .font(.andemos(.subheadline).weight(.semibold))
                                .foregroundStyle(theme.tint)
                        }
                    }
                }
            }

            StudyBlock(eyebrow: "Meaning", title: "What it means", tint: theme.tint) {
                Text(part.meaning)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: AndemosSpacing.medium) {
                    if let catechism = part.catechism, let url = MassGuide.catechism {
                        Link(destination: url) { Label(catechism, systemImage: "book.closed") }
                    }
                    if let girm = part.girm, let url = MassGuide.girm {
                        Link(destination: url) { Label(girm, systemImage: "doc.text") }
                    }
                }
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(theme.tint)
            }

            if let options = MassGuide.options[part.id] {
                StudyBlock(eyebrow: "Alternatives", title: "What the Missal allows here", tint: theme.tint) {
                    MassBulletList(items: options, tint: theme.tint)
                    if let choices = MassGuide.celebration(id: "options.within-the-mass") {
                        MassCelebrationRow(celebration: choices, tint: theme.tint)
                    }
                }
            }

            if !part.scripture.isEmpty {
                StudyBlock(eyebrow: "Scripture", title: "Where the words come from", tint: theme.tint) {
                    ForEach(part.scripture, id: \.reference) { passage in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(passage.reference).andemosEyebrow(tracking: 1)
                            Text(passage.text)
                                .font(.andemosSerif(.body))
                                .italic()
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Text("Douay-Rheims Bible, Challoner revision").font(.andemos(.caption)).foregroundStyle(.secondary)
                }
            }

            if !part.witnesses.isEmpty {
                StudyBlock(eyebrow: "The Fathers", title: "What the early Church said", tint: theme.tint) {
                    ForEach(part.witnesses, id: \.quotation) { witness in
                        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                            Text("“\(witness.quotation)”")
                                .font(.andemosSerif(.body))
                                .fixedSize(horizontal: false, vertical: true)
                            if let url = witness.url {
                                Link(destination: url) {
                                    Label("\(witness.author), \(witness.work)", systemImage: "arrow.up.right.square")
                                        .font(.andemos(.caption).weight(.semibold))
                                        .foregroundStyle(theme.tint)
                                        .multilineTextAlignment(.leading)
                                }
                            } else {
                                Text("\(witness.author), \(witness.work)").font(.andemos(.caption)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            if !part.interpretations.isEmpty {
                StudyBlock(eyebrow: "Interpretations", title: "How the Church has read it", tint: theme.tint) {
                    ForEach(part.interpretations, id: \.text) { reading in
                        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                            Label(reading.kind.title, systemImage: reading.kind.symbolName)
                                .font(.andemos(.caption).weight(.semibold))
                                .foregroundStyle(reading.kind == .symbolic ? Color.secondary : theme.tint)
                            Text(reading.text)
                                .fixedSize(horizontal: false, vertical: true)
                            if let attribution = reading.attribution {
                                Text("— \(attribution)").font(.andemos(.caption)).foregroundStyle(.secondary)
                            }
                        }
                        .padding(AndemosSpacing.medium)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                        .overlay {
                            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
                        }
                    }
                }
            }

            let readings = MassGuide.readings(for: part)
            if !readings.isEmpty {
                StudyBlock(eyebrow: "Further study", title: "Read more", tint: theme.tint) {
                    ForEach(readings) { link in MassStudyLinkRow(link: link, tint: theme.tint) }
                }
            }

            // Walk through the Mass in order.
            HStack {
                if let previous = neighbours.previous {
                    NavigationLink { MassPartView(part: previous) } label: {
                        Label(previous.title, systemImage: "chevron.left").lineLimit(2)
                    }
                }
                Spacer(minLength: AndemosSpacing.medium)
                if let next = neighbours.next {
                    NavigationLink { MassPartView(part: next) } label: {
                        HStack(spacing: AndemosSpacing.xSmall) {
                            Text(next.title).lineLimit(2).multilineTextAlignment(.trailing)
                            Image(systemName: "chevron.right")
                        }
                    }
                }
            }
            .font(.andemos(.subheadline).weight(.semibold))
            .foregroundStyle(theme.tint)
        }
        .inAppBrowsing()
    }
}

/// One line of the Mass: who says it, the Latin, and the translation.
private struct MassLineView: View {
    let line: MassLine
    let showsLatin: Bool
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
            Text(line.speaker.title).andemosEyebrow(tracking: 1)
            if showsLatin, !line.latin.isEmpty {
                Text(line.latin)
                    .font(.andemosSerif(.body).weight(.semibold))
                    .foregroundStyle(tint)
                    .fixedSize(horizontal: false, vertical: true)
                    .environment(\.locale, Locale(identifier: "la"))
            }
            Text(line.english)
                .font(.andemosSerif(.body))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Special Masses

/// A row that opens one of the special forms or celebrations of the Mass.
struct MassCelebrationRow: View {
    let celebration: MassCelebration
    var tint: Color = FormationTheme.sacramentalLife.tint

    var body: some View {
        NavigationLink {
            MassCelebrationView(celebration: celebration)
        } label: {
            FormationLinkRow(title: .verbatim(celebration.title), detail: .verbatim(celebration.when), symbol: "book.pages", tint: tint)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("massGuide.\(celebration.id)")
    }
}

/// A special form or celebration of the Mass: how it differs, its words,
/// its Scripture, its meaning, and where to read more.
struct MassCelebrationView: View {
    let celebration: MassCelebration

    @State private var showsLatin = true
    private let theme = FormationTheme.sacramentalLife

    var body: some View {
        FormationPage(title: celebration.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: celebration.kind.title,
                title: celebration.title,
                subtitle: celebration.latinTitle,
                symbol: "book.pages"
            )

            Text(celebration.summary)
                .font(.andemosSerif(.body))
                .fixedSize(horizontal: false, vertical: true)
            Label(celebration.when, systemImage: "calendar")
                .font(.andemos(.subheadline))
                .foregroundStyle(.secondary)

            StudyBlock(eyebrow: "Step by step", title: "How it differs from Sunday Mass", tint: theme.tint) {
                MassBulletList(items: celebration.differences, tint: theme.tint)
            }

            if !celebration.lines.isEmpty {
                StudyBlock(eyebrow: "The words", title: "What is said", tint: theme.tint) {
                    Toggle("Show the Latin", isOn: $showsLatin)
                        .font(.andemos(.subheadline))
                        .tint(theme.tint)
                    ForEach(Array(celebration.lines.enumerated()), id: \.offset) { _, line in
                        MassLineView(line: line, showsLatin: showsLatin, tint: theme.tint)
                    }
                    Text(MassGuide.translationNote)
                        .font(.andemos(.caption))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            StudyBlock(eyebrow: "Meaning", title: "What it means", tint: theme.tint) {
                Text(celebration.meaning).fixedSize(horizontal: false, vertical: true)
                if let citation = celebration.citation {
                    Label(citation, systemImage: "building.columns")
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(theme.tint)
                }
            }

            if !celebration.scripture.isEmpty {
                StudyBlock(eyebrow: "Scripture", title: "In the Bible", tint: theme.tint) {
                    ForEach(celebration.scripture, id: \.reference) { passage in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(passage.reference).andemosEyebrow(tracking: 1)
                            Text(passage.text)
                                .font(.andemosSerif(.body))
                                .italic()
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

            if !celebration.interpretations.isEmpty {
                StudyBlock(eyebrow: "Interpretations", title: "History, custom, and symbol", tint: theme.tint) {
                    ForEach(celebration.interpretations, id: \.text) { reading in
                        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                            Label(reading.kind.title, systemImage: reading.kind.symbolName)
                                .font(.andemos(.caption).weight(.semibold))
                                .foregroundStyle(reading.kind == .symbolic ? Color.secondary : theme.tint)
                            Text(reading.text).fixedSize(horizontal: false, vertical: true)
                            if let attribution = reading.attribution {
                                Text("— \(attribution)").font(.andemos(.caption)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            if !celebration.links.isEmpty {
                StudyBlock(eyebrow: "Further study", title: "Read more", tint: theme.tint) {
                    ForEach(celebration.links) { link in MassStudyLinkRow(link: link, tint: theme.tint) }
                }
            }

            Text("Andemos's summary of the Church's books, awaiting theological review. Local customs and a bishop's decisions may differ.")
                .andemosDisclosure()
        }
        .inAppBrowsing()
    }
}

private struct MassBulletList: View {
    let items: [String]
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                Label {
                    Text(item).fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "circle.fill").font(.system(size: 6)).foregroundStyle(tint)
                }
                .font(.andemos(.subheadline))
            }
        }
    }
}

private struct MassStudyLinkRow: View {
    let link: MassStudyLink
    let tint: Color

    var body: some View {
        if let url = link.url {
            Link(destination: url) {
                FormationLinkRow(title: .verbatim(link.title), detail: .verbatim(link.detail), symbol: "arrow.up.right.square", tint: tint)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    NavigationStack { MassGuideView() }
}
