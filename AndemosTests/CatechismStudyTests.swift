//
//  CatechismStudyTests.swift
//  AndemosTests
//
//  The Catechism, topic by topic, and The generous life: every topic sends
//  the reader to real paragraphs and a real passage, sits in the right part
//  of the Catechism, links only to pages Andemos has, and is never gated.
//

import Foundation
import Testing
@testable import Andemos

@Suite("The Catechism and The generous life")
struct CatechismStudyTests {

    /// The first and last paragraph of each part (CCC 26–2865).
    private static let partRanges: [CatechismPart: ClosedRange<Int>] = [
        .profession: 26...1065, .celebration: 1066...1690, .life: 1691...2557, .prayer: 2558...2865
    ]

    /// Every paragraph number in a citation like "CCC 2012–2016, 825".
    private static func paragraphs(in citation: String) -> [Int] {
        citation.dropFirst(4)
            .split(whereSeparator: { !$0.isNumber })
            .compactMap { Int($0) }
    }

    @Test func everyTopicHasAValidCatechismRangeAndScripture() {
        for topic in CatechismStudy.all {
            #expect(topic.catechism.hasPrefix("CCC "), "\(topic.id)")
            #expect(CitationLabel.url(for: topic.catechism) != nil, "\(topic.id): \(topic.catechism)")
            #expect(CitationLabel.url(for: topic.scripture) != nil, "\(topic.id): \(topic.scripture) does not open")
            for citation in topic.alsoCited {
                #expect(CitationLabel.url(for: citation) != nil, "\(topic.id): \(citation) does not open")
            }
            let numbers = Self.paragraphs(in: topic.catechism)
            #expect(!numbers.isEmpty, "\(topic.id)")
            for number in numbers {
                #expect((1...2865).contains(number), "\(topic.id): \(number)")
            }
            // A range runs forward: "CCC 1716–1729", never "CCC 1729–1716".
            for range in topic.catechism.dropFirst(4).split(separator: ",") {
                let ends = range.split(separator: "–").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
                if ends.count == 2 { #expect(ends[0] < ends[1], "\(topic.id): \(range)") }
            }
        }
    }

    @Test func everyTopicSitsInItsPart() throws {
        for part in CatechismPart.allCases {
            let range = try #require(Self.partRanges[part])
            #expect(CatechismStudy.topics(in: part).count >= 8, "\(part) is thin")
            for topic in CatechismStudy.topics(in: part) {
                for number in Self.paragraphs(in: topic.catechism) {
                    #expect(range.contains(number), "\(topic.id): CCC \(number) is outside \(part.paragraphs)")
                }
            }
        }
    }

    @Test func theCreedIsCoveredArticleByArticle() {
        let profession = CatechismStudy.topics(in: .profession).map(\.catechism)
        // God, creation, Christ, the Spirit, the Church, the saints, the last things.
        for start in ["CCC 199", "CCC 268", "CCC 422", "CCC 683", "CCC 748", "CCC 946", "CCC 1020"] {
            #expect(profession.contains { $0.hasPrefix(start) }, "\(start)")
        }
        // All ten commandments, one by one.
        #expect(CatechismStudy.topics(in: .life).count { $0.id.hasSuffix("-commandment") } == 10)
    }

    @Test func idsAreUniqueAndStable() {
        let ids = CatechismStudy.all.map(\.id)
        #expect(Set(ids).count == ids.count)
        #expect(ids.filter { !$0.hasPrefix("ccc.") }.isEmpty)
        for id in ids { #expect(CatechismStudy.topic(id: id)?.id == id) }
    }

    @Test func everyTopicIsComplete() {
        for topic in CatechismStudy.all {
            #expect(!topic.title.isEmpty && !topic.summary.isEmpty && !topic.question.isEmpty, "\(topic.id)")
            #expect(!topic.practice.title.isEmpty && !topic.practice.detail.isEmpty, "\(topic.id)")
        }
    }

    @Test func theGenerousLifeIsPracticalAndFree() {
        let generous = CatechismStudy.generousLife
        #expect(generous.count >= 12)
        #expect(generous.filter { !$0.isGenerousLife }.isEmpty)
        for topic in generous {
            #expect(topic.waysFurther.count >= 3, "\(topic.id) needs ways to go further")
        }
        // The note on every page: a gift, and grace first.
        #expect(CatechismStudy.generousLifeNote.contains("never an obligation"))
        #expect(CatechismStudy.generousLifeNote.contains("CCC 2001–2011"))
        // The owner's list, each present.
        for id in ["call-to-holiness", "beatitudes-way", "counsels-in-lay-life", "minimum-and-more",
                   "counsels-and-commandments", "heroic-virtue", "gifts-and-fruits", "voluntary-penance",
                   "almsgiving", "consecration-to-mary", "little-way", "daily-mass-and-adoration",
                   "spiritual-direction", "rule-of-life", "grace-first"] {
            #expect(CatechismStudy.topic(id: "ccc.\(id)") != nil, "\(id)")
        }
        let counsels = CatechismStudy.topic(id: "ccc.counsels-and-commandments")
        #expect(counsels?.alsoCited.contains("ST I-II q.108 a.4") == true)
        #expect(counsels?.scripture == "Matthew 19:16–22")
    }

    @Test func everyLinkedPageExists() {
        for topic in CatechismStudy.all {
            for page in topic.related {
                #expect(AndemosStudyPageLink.title(for: page) != nil, "\(topic.id) links to a page Andemos doesn't have")
            }
        }
    }

    @Test func everySourceLinkIsSecureOrAbsent() {
        for source in CatechismStudy.sources {
            if let url = source.url {
                #expect(url.scheme == "https", "\(source.id)")
                #expect(["www.vatican.va", "www.newadvent.org", "bible.usccb.org"].contains(url.host() ?? ""), "\(source.id)")
            }
        }
    }

    /// The Catechism topics are study notes, shown with their review status.
    @Test func studyNotesAreNotPresentedAsTeaching() {
        #expect(!StudyNotes.mayBePresentedAsTeaching)
    }
}
