//
//  MassGuideTests.swift
//  AndemosTests
//
//  The Mass guide covers the whole Mass in order, every line has its Latin
//  and a translation, every part says what it means and where to read more,
//  and nothing is copied from the copyrighted official English.
//

import Foundation
import Testing
@testable import Andemos

@Suite struct MassGuideTests {

    @Test func everySectionHasItsParts() {
        for section in MassSection.allCases {
            #expect(!MassGuide.parts(in: section).isEmpty, "\(section)")
        }
        #expect(MassGuide.all.first?.id == "mass.entrance")
        #expect(MassGuide.all.last?.id == "mass.dismissal")
        #expect(Set(MassGuide.all.map(\.id)).count == MassGuide.all.count)
    }

    @Test func everyPartIsExplainedAndSourced() {
        for part in MassGuide.all {
            #expect(!part.meaning.isEmpty, "\(part.id)")
            #expect(part.catechism != nil || part.girm != nil, "\(part.id) cites neither the Catechism nor the GIRM")
            #expect(!part.scripture.isEmpty, "\(part.id) has no Scripture")
            #expect(!part.interpretations.isEmpty, "\(part.id) has no interpretation")
            #expect(!MassGuide.readings(for: part).isEmpty, "\(part.id) has nowhere to read further")
            for line in part.lines {
                #expect(!line.latin.isEmpty && !line.english.isEmpty, "\(part.id) has a line without its Latin or translation")
            }
        }
    }

    @Test func theFathersAreLinked() {
        for witness in MassGuide.all.flatMap(\.witnesses) {
            #expect(witness.url?.host() == "www.newadvent.org", "\(witness.author)")
        }
    }

    @Test func everyStudyLinkIsSecureAndFromATrustedPublisher() {
        let trusted = ["www.vatican.va", "www.usccb.org", "www.newadvent.org", "adoremus.org", "catholic-resources.org",
                       "universalis.com", "archive.org", "www.ordinariate.org.uk", "mci.archpitt.org", "ukrcatholic.org",
                       "www.liturgyoffice.org.uk"]
        let links = MassGuide.furtherStudy + MassGuide.generalStudy + MassGuide.all.flatMap(MassGuide.readings(for:))
            + MassGuide.celebrations.flatMap(\.links)
        for link in links {
            let url = link.url
            #expect(url?.scheme == "https", "\(link.id)")
            #expect(trusted.contains(url?.host() ?? ""), "\(link.id) links to \(url?.host() ?? "nothing")")
        }
    }

    /// Lines that appear in the 2010 English translation (ICEL), which Andemos
    /// may not reproduce. A translation that drifts into them is caught here.
    @Test func noOfficialEnglishIsReproduced() {
        let icel = [
            "And with your spirit",
            "bring eternal life to us who receive it",
            "humbled himself to share in our humanity",
            "graciously grant peace in our days, that, by the help of your mercy",
            "fruit of the earth and work of human hands, it will become for us the bread of life",
            "It is right and just",
            "We praise you, we bless you, we adore you, we glorify you",
            "I believe in one God, the Father almighty, maker of heaven and earth, of all things visible and invisible"
        ]
        let english = (MassGuide.all.flatMap(\.lines) + MassGuide.celebrations.flatMap(\.lines))
            .map(\.english).joined(separator: "\n")
        for phrase in icel {
            #expect(!english.localizedCaseInsensitiveContains(phrase), "“\(phrase)” is the official English")
        }
    }

    @Test func searchFindsLatinAndEnglish() {
        #expect(MassGuide.search("Kyrie").contains { $0.id == "mass.kyrie" })
        #expect(MassGuide.search("lift up your hearts").contains { $0.id == "mass.preface" })
        #expect(MassGuide.search("non sum dignus").contains { $0.id == "mass.ecce-agnus" })
    }

    @Test func itIsInTheLibraryForEveryone() {
        #expect(AndemosLibrary.sections.flatMap(\.items).contains { $0.id == "page.mass-guide" })
    }

    // MARK: Special Masses

    @Test func everyKindOfSpecialMassIsCovered() {
        for kind in MassCelebration.Kind.allCases {
            #expect(!MassGuide.celebrations(of: kind).isEmpty, "\(kind)")
        }
        let ids = Set(MassGuide.celebrations.map(\.id))
        #expect(ids.count == MassGuide.celebrations.count)
        for id in ["form.extraordinary", "form.low-mass", "form.high-mass", "form.ordinary-latin", "day.christmas",
                   "day.palm-sunday", "day.holy-thursday", "day.good-friday", "day.easter-vigil", "day.pentecost"] {
            #expect(ids.contains(id), "\(id)")
        }
    }

    @Test func everySpecialMassSaysHowItDiffersAndWhereToRead() {
        for celebration in MassGuide.celebrations {
            #expect(!celebration.differences.isEmpty, "\(celebration.id)")
            #expect(!celebration.meaning.isEmpty, "\(celebration.id)")
            #expect(!celebration.links.isEmpty, "\(celebration.id) has nowhere to read further")
        }
    }

    @Test func theTriduumHasItsLiturgies() {
        let triduum = MassGuide.celebrations(in: .paschalTriduum).map(\.id)
        #expect(triduum == ["day.holy-thursday", "day.good-friday", "day.easter-vigil"])
    }

    @Test func optionsBelongToRealParts() {
        for id in MassGuide.options.keys {
            #expect(MassGuide.part(id: id) != nil, "\(id)")
        }
        #expect(MassGuide.searchCelebrations("Exsultet").contains { $0.id == "day.easter-vigil" })
    }
}
