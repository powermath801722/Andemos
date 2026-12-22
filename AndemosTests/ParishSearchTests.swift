//
//  ParishSearchTests.swift
//  AndemosTests
//
//  Which Apple Maps listings Andemos labels a Catholic church, and why.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Catholic church listings")
struct ParishSearchTests {

    private func classify(_ name: String, website: String? = nil, catholicSearch: Bool = true) -> CatholicListingFilter.Classification {
        CatholicListingFilter.classify(name: name, website: website.flatMap(URL.init(string:)), foundByCatholicSearch: catholicSearch)
    }

    @Test("A Catholic church that never says Catholic is still labeled one", arguments: [
        "Church of the Little Flower",
        "St. Patrick Church",
        "Our Lady of Lourdes",
        "Sts. Peter and Paul",
        "Holy Family",
        "Iglesia de San Juan Bosco",
        "Notre-Dame de Paris"
    ])
    func dedications(name: String) {
        #expect(classify(name).likelihood == .catholic, "\(name)")
    }

    @Test("Named Catholic churches, parishes, basilicas, and cathedrals", arguments: [
        "St. Mary Catholic Church", "Cathedral of Saint Mary", "Basilica of the National Shrine",
        "Parroquia San José", "Ukrainian Catholic Church of St. Nicholas"
    ])
    func namedCatholic(name: String) {
        #expect(classify(name, catholicSearch: false) == .catholic(.name))
    }

    @Test("A diocesan or parish web address confirms a listing")
    func websiteAddress() {
        #expect(classify("Church of the Little Flower", website: "https://www.littleflowerparish.org", catholicSearch: false)
                == .catholic(.websiteAddress))
        #expect(classify("Corpus Christi", website: "https://www.miamiarch.org", catholicSearch: false).likelihood != .excluded)
    }

    @Test("Other denominations are never labeled Catholic", arguments: [
        "St. Mark's Episcopal Church", "First Baptist Church", "Coral Gables Congregational Church",
        "Holy Trinity Lutheran Church", "St. George Greek Orthodox Church"
    ])
    func otherDenominations(name: String) {
        #expect(classify(name).likelihood == .excluded, "\(name)")
    }

    @Test("A plain church search needs real evidence")
    func plainSearchNeedsEvidence() {
        #expect(classify("Coral Gables Church", catholicSearch: false).likelihood == .unconfirmed)
        // A dedication alone, from a plain "church" search, could be Episcopal.
        #expect(classify("St. Mark Church", catholicSearch: false).likelihood == .unconfirmed)
    }

    @Test("A website's own words settle the rest")
    func websiteText() {
        let catholic = "Welcome to the Church of the Little Flower, a Roman Catholic parish of the Archdiocese of Miami. Mass times"
        #expect(CatholicListingFilter.classify(pageText: catholic) == .catholic(.websiteText))

        let massAndConfession = "Sunday Mass schedule 8:00 and 10:30. Confession Saturdays at 4:00."
        #expect(CatholicListingFilter.classify(pageText: massAndConfession) == .catholic(.websiteText))

        // The Creed's "holy catholic Church" and an Episcopal diocese are not Catholic.
        let episcopal = "We believe in one holy catholic and apostolic Church. An Episcopal parish in the Diocese of Southeast Florida."
        #expect(CatholicListingFilter.classify(pageText: episcopal) == .excluded)

        #expect(CatholicListingFilter.classify(pageText: "Welcome! Join us this weekend.") == nil)
    }

    @Test("Visible text keeps words and drops scripts and tags")
    func visibleText() {
        let html = "<html><head><title>St. Therese</title><meta name=\"description\" content=\"A Catholic parish\"><script>var catholic = 1</script></head><body><p>Mass&nbsp;times</p></body></html>"
        let text = ParishWebsiteReader.visibleText(of: html)
        #expect(text.contains("A Catholic parish"))
        #expect(text.contains("Mass times"))
        #expect(!text.contains("var catholic"))
    }
}
