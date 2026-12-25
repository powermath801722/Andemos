//
//  WitnessSourcesTests.swift
//  AndemosTests
//
//  The Cloud of Witnesses in the sources' own words: every passage belongs to
//  a real day of the calendar, comes from the Catholic Encyclopedia on New
//  Advent or the Holy See, carries its citation, and none of New Advent's
//  editorial notes slipped in. And the feast leaves the app correctly.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Cloud of Witnesses sources")
struct WitnessSourcesTests {

    /// The saints and feasts on fixed dates of the General Roman Calendar and
    /// the calendar for the United States. Read straight from the table, not by
    /// resolving every day of several years: each resolved day builds two
    /// liturgical years, and doing that over a thousand times stalled the run.
    /// The days the bishops' conferences add are read the same way, from each
    /// national calendar's own list.
    private static let keptIDs = Set(SanctoralCalendar.fixedCelebrations.map(\.celebration.id))
        .union(NationalCalendar.all.flatMap(\.added).map(\.id))

    @Test func thePassagesLoad() {
        #expect(WitnessSources.celebrationIDs.count >= 200)
        #expect(WitnessSources.passages(for: "sanctoral.agnes").first?.text.isEmpty == false)
    }

    @Test func everyPassageBelongsToARealDay() {
        let days = WitnessSources.celebrationIDs.filter { $0.hasPrefix("sanctoral.") || $0.hasPrefix("national.") }
        let unknown = days.subtracting(Self.keptIDs)
        #expect(unknown.isEmpty, "Not in the calendar: \(unknown.sorted())")
    }

    /// Every other passage belongs to a saint of the A-to-Z index.
    @Test func everyOtherPassageBelongsToAnIndexEntry() {
        let others = WitnessSources.celebrationIDs.filter { !$0.hasPrefix("sanctoral.") && !$0.hasPrefix("national.") }
        let unknown = others.filter { SaintIndex.entry(id: $0) == nil }
        #expect(unknown.isEmpty, "Not in the index: \(unknown.sorted().prefix(10))")
    }

    /// The saints only the Encyclopedia has an article on: each is quoted
    /// from that article, says nothing the article doesn't, and never calls a
    /// blessed of 1907–1914 "Blessed" as if it were today's title.
    @Test func encyclopediaSaintsAreQuotedFromTheirArticle() throws {
        let entries = SaintIndex.fromTheEncyclopedia
        #expect(entries.count >= 250)
        for entry in entries {
            let passage = try #require(WitnessSources.passages(for: entry.id).first, "\(entry.id)")
            guard case .catholicEncyclopedia(let file) = entry.sources.first else {
                Issue.record("\(entry.id) is not sourced to its article"); continue
            }
            #expect(passage.urlString == "https://www.newadvent.org/cathen/\(file).htm", "\(entry.id)")
            #expect(entry.canonized == nil && entry.profileID == nil && entry.witnessID == nil, "\(entry.id)")
            #expect(!entry.name.hasPrefix("Blessed ") && !entry.name.hasPrefix("Saint "), "\(entry.id)")
            #expect(entry.sources.allSatisfy { [.romanMartyrology, .catholicEncyclopedia(file)].contains($0) }, "\(entry.id)")
            // A feast from the Martyrology is cited to it.
            if entry.feastIsFromMartyrology { #expect(entry.sources.contains(.romanMartyrology)) }
        }
        let ids = SaintIndex.entries.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    /// An Encyclopedia saint is added only when no entry already cites their
    /// article (St. Agricius was once in twice: once citing Trier).
    @Test func noSaintIsInTheIndexTwiceForOneArticle() {
        let citedByTheIndex = Set(SaintIndex.generated.flatMap(\.sources).compactMap { source -> String? in
            if case .catholicEncyclopedia(let file) = source { file } else { nil }
        })
        let twice = SaintIndex.fromTheEncyclopedia.filter { entry in
            entry.sources.contains { if case .catholicEncyclopedia(let file) = $0 { citedByTheIndex.contains(file) } else { false } }
        }
        #expect(twice.isEmpty, "\(twice.map(\.id))")
    }

    /// Names the rules left out, read by hand: another saint of the name is
    /// told apart, and the same saint gets the article.
    @Test func handReadArticlesAreSettled() throws {
        let lampsacus = try #require(SaintIndex.entry(id: "encyclopedia.andrewOfLampsacus"))
        #expect(lampsacus.name == "Andrew of Lampsacus")
        #expect(WitnessSources.passages(for: "index.assicus").first?.urlString == "https://www.newadvent.org/cathen/01800a.htm")
        #expect(WitnessSources.passages(for: "national.gb-sct.johnDunsScotus").count == 1)
        // An article on several saints is divided by its sections.
        let ernans = SaintIndex.fromTheEncyclopedia.filter { $0.name.hasPrefix("Ernan of ") }
        #expect(ernans.count == 4)
        #expect(Set(ernans.compactMap { WitnessSources.passages(for: $0.id).first?.text }).count == 4)
    }

    /// Sources are about the saint: no school or tomb that shares the name,
    /// no list of names (Tools/saints/audit.py).
    @Test func sourcesAreAboutTheSaint() throws {
        let urls = SaintIndex.entries.flatMap(\.sources).compactMap { source -> String? in
            if case .web(_, let url) = source { url } else { nil }
        }
        #expect(urls.count > 400)
        #expect(!urls.contains { $0.contains("index_saints_") || $0.contains("index_canoniz-beat") || $0.contains("/parishes/") })
        #expect(!urls.contains { $0.contains("high-school") || $0.contains("basiliche/san_paolo") })
        let peter = try #require(SaintIndex.entry(id: "index.peter"))
        #expect(peter.sources == [.catholicEncyclopedia("11744a")])
    }

    /// A country's own saint is read on their page under Saints of the
    /// nations, so every national passage must be reachable from one.
    @Test func everyNationalPassageHasAPage() {
        let national = WitnessSources.celebrationIDs.filter { $0.hasPrefix("national.") }
        #expect(national.count >= 200)
        let onAPage = Set(NationalCalendar.witnesses.flatMap(\.celebrationIDs))
        #expect(national.subtracting(onAPage).isEmpty)
        // Saint Gall, kept in six countries, is quoted once.
        let gall = NationalCalendar.witnesses.first { $0.celebrationIDs.contains("national.ie.gall") }
        #expect(gall.map { WitnessSources.passages(for: $0.celebrationIDs).count } == 1)
    }

    @Test func everyPassageIsCitedFromAVettedSource() {
        for id in WitnessSources.celebrationIDs {
            for passage in WitnessSources.passages(for: id) {
                #expect(passage.text.split(whereSeparator: \.isWhitespace).count >= 20, "\(id)")
                let url = passage.url
                #expect(url?.scheme == "https", "\(id)")
                switch url?.host() {
                case "www.newadvent.org":
                    #expect(passage.citation.hasPrefix("The Catholic Encyclopedia, vol. "), "\(id)")
                    #expect(url?.path().hasPrefix("/cathen/") == true, "\(id)")
                case "www.vatican.va":
                    #expect(passage.citation.hasPrefix("The Holy See, "), "\(id)")
                default:
                    Issue.record("\(id) cites an unvetted host: \(passage.urlString ?? "none")")
                }
            }
        }
    }

    /// New Advent's own notes and the article's reading lists are not the
    /// Encyclopedia's account of the saint, so none may be quoted.
    @Test func noEditorialNotesOrBibliographies() {
        for id in WitnessSources.celebrationIDs {
            for passage in WitnessSources.passages(for: id) {
                for remnant in ["[Note", "--Ed.", "[Ed.", "Sources.", "BIBLIOGRAPHY", "<", "&amp;", "&nbsp;"] {
                    #expect(!passage.text.contains(remnant), "\(id) contains \(remnant)")
                }
            }
        }
    }

    @Test func aSaintKeptTwiceIsNotQuotedTwice() {
        let once = WitnessSources.passages(for: "sanctoral.agnes")
        #expect(WitnessSources.passages(for: ["sanctoral.agnes", "sanctoral.agnes"]) == once)
        #expect(WitnessSources.passages(for: "no.such.day").isEmpty)
    }

    @Test func theInvitationCarriesTheDayAndItsSource() throws {
        let passage = try #require(WitnessSources.passages(for: "sanctoral.agnes").first)
        let invitation = FeastDayInvitation(title: "Saint Agnes", monthDay: MonthDay(month: 1, day: 21), passage: passage)
        #expect(invitation.shareText.contains(passage.citation))
        #expect(invitation.shareText.contains("https://www.newadvent.org/"))

        let opening = FeastDayInvitation.opening(of: passage.text)
        #expect(passage.text.hasPrefix(opening))
        #expect(opening.split(whereSeparator: \.isWhitespace).count >= 10)

        // On the day itself, the next date is that day; the day after, next year.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York") ?? .current
        let onTheDay = try #require(calendar.date(from: DateComponents(year: 2027, month: 1, day: 21, hour: 15)))
        let after = try #require(calendar.date(from: DateComponents(year: 2027, month: 1, day: 22)))
        let next = try #require(invitation.nextDate(after: onTheDay, calendar: calendar))
        #expect(calendar.dateComponents([.year, .month, .day], from: next) == DateComponents(year: 2027, month: 1, day: 21))
        let following = try #require(invitation.nextDate(after: after, calendar: calendar))
        #expect(calendar.component(.year, from: following) == 2028)
    }
}
