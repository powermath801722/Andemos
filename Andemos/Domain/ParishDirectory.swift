//
//  ParishDirectory.swift
//  Andemos
//
//  The rules behind worldwide parish search, kept free of MapKit so they can be
//  tested.
//
//  Andemos does not ship a hand-made list of parishes. A list typed into the app
//  would be incomplete, out of date the day it shipped, and — worst of all —
//  plausible-looking text that nobody checked. Search instead asks Apple Maps
//  for real places, in the local language, and shows exactly what came back,
//  labelled with where it came from.
//

import CryptoKit
import Foundation

/// The kind of place a reader is searching within.
///
/// The scope changes how the place is described and how widely the search
/// spreads around it, so that "Bavaria" and "a village near Cork" both work.
nonisolated enum ParishSearchScope: String, CaseIterable, Identifiable, Sendable {
    case area
    case village
    case town
    case city
    case state
    case region
    case country
    case continent

    var id: String { rawValue }

    var title: String {
        switch self {
        case .area: String(localized: "Area")
        case .village: String(localized: "Village")
        case .town: String(localized: "Town")
        case .city: String(localized: "City")
        case .state: String(localized: "State")
        case .region: String(localized: "Region")
        case .country: String(localized: "Country")
        case .continent: String(localized: "Continent")
        }
    }

    var symbolName: String {
        switch self {
        case .area: "mappin.and.ellipse"
        case .village: "house"
        case .town: "house.and.flag"
        case .city: "building.2"
        case .state: "map"
        case .region: "map.fill"
        case .country: "flag"
        case .continent: "globe.americas"
        }
    }

    var prompt: String {
        switch self {
        case .area: String(localized: "Neighborhood, postcode, or landmark")
        case .village: String(localized: "Village name, e.g. Knock, Ireland")
        case .town: String(localized: "Town name, e.g. Assisi")
        case .city: String(localized: "City, e.g. Manila or Chicago")
        case .state: String(localized: "State or province, e.g. Illinois or Ontario")
        case .region: String(localized: "Region, e.g. Bavaria or Tuscany")
        case .country: String(localized: "Country, e.g. Ireland")
        case .continent: String(localized: "Continent")
        }
    }

    /// Country and continent are chosen from menus instead of typed.
    var isChosenFromMenus: Bool {
        self == .country || self == .continent
    }

    /// States, regions, countries, and continents are too large for one
    /// Apple Maps search, which returns only the results nearest its center —
    /// "Illinois" found Springfield and never Chicago. They are searched at
    /// several points spread across the place instead.
    var spreadsAcrossPlace: Bool {
        switch self {
        case .area, .village, .town, .city: false
        case .state, .region, .country, .continent: true
        }
    }

    /// Search radius around the place, in meters, for single-point scopes.
    ///
    /// Apple Maps treats the region as a hint, so these are deliberately
    /// generous: a village search should still find the parish in the next one.
    var radiusMeters: Double {
        switch self {
        case .area: 4_000
        case .village: 12_000
        case .town: 15_000
        case .city: 25_000
        case .state: 250_000
        case .region: 400_000
        case .country: 800_000
        case .continent: 3_000_000
        }
    }
}

/// The six inhabited continents, as a reader thinks of them — the Americas
/// split into North (with Central America and the Caribbean) and South.
nonisolated enum ParishContinent: String, CaseIterable, Identifiable, Sendable {
    case africa
    case asia
    case europe
    case northAmerica
    case southAmerica
    case oceania

    var id: String { rawValue }

    var title: String {
        switch self {
        case .africa: String(localized: "Africa")
        case .asia: String(localized: "Asia")
        case .europe: String(localized: "Europe")
        case .northAmerica: String(localized: "North America")
        case .southAmerica: String(localized: "South America")
        case .oceania: String(localized: "Oceania")
        }
    }

    /// Cities searched when the reader asks for a whole continent: its
    /// largest Catholic centers, so the results reach every corner of it
    /// rather than clustering around one middle point.
    var anchorCities: [String] {
        switch self {
        case .africa: ["Kinshasa", "Lagos", "Nairobi", "Kampala", "Luanda", "Johannesburg", "Dakar", "Addis Ababa"]
        case .asia: ["Manila", "Seoul", "Ho Chi Minh City", "Mumbai", "Jakarta", "Tokyo", "Beirut", "Bangkok"]
        case .europe: ["Rome", "Madrid", "Paris", "Kraków", "Dublin", "Lisbon", "Vienna", "Munich"]
        case .northAmerica: ["Mexico City", "New York", "Chicago", "Los Angeles", "Miami", "Toronto", "Guatemala City", "Havana"]
        case .southAmerica: ["São Paulo", "Buenos Aires", "Bogotá", "Lima", "Santiago", "Quito", "Caracas", "La Paz"]
        case .oceania: ["Sydney", "Melbourne", "Auckland", "Brisbane", "Perth", "Port Moresby", "Suva", "Apia"]
        }
    }

    /// The continent a country belongs to, from the region data built into
    /// the system (UN M.49), so no hand-made country list can go stale.
    static func of(_ region: Locale.Region) -> ParishContinent? {
        switch region.continent?.identifier {
        case "002": .africa
        case "142": .asia
        case "150": .europe
        case "009": .oceania
        case "019": region.containingRegion?.identifier == "005" ? .southAmerica : .northAmerica
        default: nil
        }
    }

    /// Every country on the continent, alphabetized in the reader's language.
    var countries: [ParishCountry] {
        Locale.Region.isoRegions
            .filter { region in
                let code = region.identifier
                return code.count == 2 && code.allSatisfy(\.isLetter)
                    && region.subRegions.isEmpty
                    && Self.of(region) == self
            }
            .compactMap { region in
                Locale.current.localizedString(forRegionCode: region.identifier)
                    .map { ParishCountry(code: region.identifier, name: $0) }
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}

/// A country a reader can pick from a menu.
nonisolated struct ParishCountry: Identifiable, Hashable, Sendable {
    /// ISO 3166-1 alpha-2, e.g. "IE".
    let code: String
    let name: String

    var id: String { code }
}

/// Builds the search phrases sent to Apple Maps for a country.
///
/// Searching only in English misses most of the Catholic world, where a parish
/// is listed as an iglesia, église, chiesa, Kirche, igreja, or kościół.
nonisolated enum ParishQueryTerms {

    /// Catholic searches. A listing Apple Maps returns for one of these counts as
    /// found by a Catholic search.
    static let base = ["Catholic church", "Catholic parish", "Catholic cathedral", "basilica"]

    /// Plain searches that also catch Catholic churches whose listings never say
    /// "Catholic" — the Little Flower, Saint Patrick's. Their results are kept
    /// only when the name, website address, or website confirms them.
    static let general = ["church", "parish church"]

    /// Local-language phrases keyed by ISO 3166-1 alpha-2 country code.
    static let local: [String: [String]] = {
        let spanish = ["iglesia católica", "parroquia"]
        let french = ["église catholique", "paroisse"]
        let portuguese = ["igreja católica", "paróquia"]
        let german = ["katholische Kirche", "Pfarrei"]
        let italian = ["chiesa cattolica", "parrocchia"]

        var table: [String: [String]] = [:]
        for code in ["ES", "MX", "AR", "CO", "PE", "CL", "VE", "EC", "GT", "CU", "BO", "DO", "HN", "PY", "SV", "NI", "CR", "PA", "UY", "PR", "GQ"] {
            table[code] = spanish
        }
        for code in ["FR", "BE", "LU", "MC", "CI", "SN", "CM", "CD", "CG", "BJ", "TG", "BF", "ML", "NE", "GA", "MG", "HT", "BI", "RW"] {
            table[code] = french
        }
        for code in ["BR", "PT", "AO", "MZ", "CV", "GW", "ST", "TL"] {
            table[code] = portuguese
        }
        for code in ["DE", "AT", "LI"] {
            table[code] = german
        }
        table["CH"] = german + french + italian
        table["IT"] = italian
        table["SM"] = italian
        table["VA"] = italian
        table["PL"] = ["kościół katolicki", "parafia"]
        table["NL"] = ["katholieke kerk", "parochie"]
        table["HR"] = ["katolička crkva", "župa"]
        table["SI"] = ["katoliška cerkev", "župnija"]
        table["SK"] = ["katolícky kostol", "farnosť"]
        table["CZ"] = ["katolický kostel", "farnost"]
        table["HU"] = ["katolikus templom", "plébánia"]
        table["LT"] = ["katalikų bažnyčia", "parapija"]
        table["MT"] = ["knisja Kattolika", "parroċċa"]
        table["PH"] = ["simbahan", "parish"]
        table["KR"] = ["성당"]
        table["JP"] = ["カトリック教会"]
        table["VN"] = ["nhà thờ công giáo"]
        table["ID"] = ["gereja katolik"]
        table["CN"] = ["天主教堂"]
        table["TW"] = ["天主堂"]
        // "church" alone is a plain search everywhere; see `general`.
        table["IN"] = ["Catholic church"]
        return table
    }()

    /// The phrases to try for a country, base first, without duplicates.
    static func terms(forCountryCode code: String?) -> [String] {
        let extra = code.flatMap { local[$0.uppercased()] } ?? []
        var seen = Set<String>()
        return (base + extra).filter { seen.insert($0.lowercased()).inserted }
    }
}

/// Decides whether a map listing is a Catholic church, parish, or cathedral.
///
/// Apple Maps has no "Catholic" category, and many Catholic churches never say
/// "Catholic" in their name — Church of the Little Flower in Coral Gables,
/// Saint Patrick's, Our Lady of Lourdes. So Andemos weighs three kinds of evidence,
/// strongest first:
///
/// 1. The name: "Catholic", "parroquia", "basilica", "cathedral", and the like.
/// 2. The website's address: a diocese's or parish's domain.
/// 3. The website itself, which `ParishSearchService` opens for every listing
///    not settled by 1 or 2: "Catholic", a diocese or archdiocese, or Mass
///    times beside confession.
///
/// A Catholic dedication in the name — a saint, Our Lady, the Sacred Heart,
/// the Little Flower — also counts when Apple Maps returned the listing for a
/// Catholic search. Anything naming another denomination is excluded.
nonisolated enum CatholicListingFilter {

    /// Words that identify a listing as belonging to another denomination.
    static let otherDenominations: [String] = [
        "baptist", "methodist", "lutheran", "presbyterian", "episcopal",
        "anglican", "church of england", "mormon", "latter-day", "latter day",
        "kingdom hall", "jehovah", "adventist", "pentecostal", "assembly of god",
        "assemblies of god", "nazarene", "church of christ", "evangelical",
        "unitarian", "congregational", "mennonite", "reformed", "apostolic church",
        "non-denominational", "nondenominational", "bible church", "quaker",
        "salvation army", "christian science", "foursquare", "vineyard",
        "seventh-day", "brethren", "moravian", "calvary chapel", "uniting church",
        "evangelisch", "protestant", "iglesia evangélica", "église évangélique",
        "église protestante", "chiesa valdese", "orthodox", "coptic", "armenian apostolic",
        "synagogue", "mosque", "mandir", "temple of"
    ]

    /// Words in a name that mark a Catholic church outright.
    static let catholicMarkers: [String] = [
        "catholic", "católica", "catolica", "catholique", "cattolica", "katholisch",
        "katholische", "katolick", "katolik", "katholieke", "parroquia", "paroisse",
        "parrocchia", "paróquia", "pfarr", "basilica", "basílica", "cathedral",
        "catedral", "cathédrale", "duomo", "shrine", "santuario", "sanctuaire"
    ]

    /// Catholic dedications. On their own they cannot prove a listing Catholic —
    /// an Episcopal church may be "Saint Mark's" — but on a listing Apple Maps
    /// returned for a Catholic search, they do.
    static let dedications: [String] = [
        " st ", " st. ", " sts ", " sts. ", "saint ", "saints ", " san ", " santa ", " santo ", " são ",
        " sainte ", " sankt ", " santi ", "our lady", "notre-dame", "notre dame", "nuestra señora",
        "nossa senhora", "madonna", "little flower", "holy family", "sacred heart", "immaculate",
        "blessed sacrament", "blessed virgin", "christ the king", "corpus christi", "holy name",
        "holy cross", "holy spirit", "holy rosary", "holy redeemer", "most holy", "precious blood",
        "mother of god", "queen of", "mary help", "help of christians", "perpetual help",
        "assumption", "annunciation", "visitation", "nativity", "transfiguration", "epiphany",
        "guadalupe", "lourdes", "fatima", "fátima", "divine mercy", "infant jesus", "holy innocents",
        "holy angels", "guardian angel", "holy trinity", "good shepherd", "resurrection", "ascension",
        "sagrado corazón", "inmaculada", "sagrada familia", "sacré-cœur", "sacre-coeur", "oratory",
        "mission", "co-cathedral", "chapel of"
    ]

    /// Parts of a web address that belong to a Catholic diocese or parish.
    static let catholicHosts: [String] = [
        "catholic", "diocese", "archdiocese", "dioceseof", "archdiocesis", "arquidiocesis",
        "diocesis", "diocesi", "diocèse", "bistum", "erzbistum", "parroquia", "paroisse",
        "parrocchia", "paroquia", "pfarr", "parish", "vatican", "catolica", "katolick"
    ]

    /// Phrases in a website's text that show a Catholic church. Bare "catholic"
    /// is not enough — the Creed's "holy catholic and apostolic Church" appears
    /// on Anglican and Lutheran pages too.
    static let catholicPageMarkers: [String] = [
        "roman catholic", "catholic church", "catholic parish", "catholic community", "catholic cathedral",
        "archdiocese of", "diocese of", "iglesia católica", "parroquia católica", "arquidiócesis",
        "diócesis de", "église catholique", "diocèse de", "chiesa cattolica", "diocesi di",
        "katholische kirche", "bistum", "rzymskokatolick", "igreja católica", "arquidiocese", "diocese de"
    ]

    /// Phrases in a website's text that name another denomination.
    static let otherDenominationPageMarkers: [String] = [
        "episcopal", "anglican", "lutheran", "methodist", "baptist", "presbyterian",
        "orthodox church", "latter-day saints", "assemblies of god", "pentecostal", "evangelical church"
    ]

    /// A Mass schedule and confession together, as only a Catholic (or Eastern
    /// Catholic) parish would list them.
    static let massMarkers = ["mass times", "mass schedule", "daily mass", "sunday mass", "horario de misas", "misas", "horaires des messes"]
    static let confessionMarkers = ["confession", "reconciliation", "confesiones", "confessions"]

    enum Likelihood: String, Sendable {
        /// A Catholic church, parish, or cathedral.
        case catholic
        /// Could be Catholic; nothing yet confirms it.
        case unconfirmed
        /// Names another denomination or religion. Not shown.
        case excluded
    }

    /// What settled a listing as Catholic, shown beside the label.
    enum Evidence: String, Sendable {
        case name
        case dedication
        case websiteAddress
        case websiteText

        var note: String {
            switch self {
            case .name: String(localized: "Named Catholic")
            case .dedication: String(localized: "A Catholic dedication, found by a Catholic search")
            case .websiteAddress: String(localized: "A diocesan or parish website")
            case .websiteText: String(localized: "Confirmed on its website")
            }
        }
    }

    struct Classification: Equatable, Sendable {
        let likelihood: Likelihood
        let evidence: Evidence?

        static let unconfirmed = Classification(likelihood: .unconfirmed, evidence: nil)
        static let excluded = Classification(likelihood: .excluded, evidence: nil)
        static func catholic(_ evidence: Evidence) -> Classification {
            Classification(likelihood: .catholic, evidence: evidence)
        }
    }

    /// Classifies a listing from its name and website address.
    ///
    /// - Parameter foundByCatholicSearch: Whether Apple Maps returned it for a
    ///   Catholic search ("Catholic church", "parroquia", …) rather than only a
    ///   plain "church" search.
    static func classify(name: String, website: URL?, foundByCatholicSearch: Bool) -> Classification {
        let lowered = " " + name.lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: ",", with: " ") + " "
        let namesCatholic = ["catholic", "católica", "catholique", "cattolica", "katholisch"].contains { lowered.contains($0) }

        if otherDenominations.contains(where: { lowered.contains($0) }) {
            // "Ukrainian Catholic", "Coptic Catholic", "Syro-Malabar Catholic" are
            // Catholic churches whose names include an excluded word.
            return namesCatholic ? .catholic(.name) : .excluded
        }
        if catholicMarkers.contains(where: { lowered.contains($0) }) {
            return .catholic(.name)
        }
        if let host = website?.host()?.lowercased(), catholicHosts.contains(where: { host.contains($0) }) {
            return .catholic(.websiteAddress)
        }
        if foundByCatholicSearch, dedications.contains(where: { lowered.contains($0) }) {
            return .catholic(.dedication)
        }
        return .unconfirmed
    }

    /// Reads a listing's website text. Returns nil when the page says nothing
    /// either way, so the listing keeps whatever it already had.
    static func classify(pageText: String) -> Classification? {
        let text = pageText.lowercased()
        let saysRomanCatholic = ["roman catholic", "catholic church", "catholic parish"].contains { text.contains($0) }
        // Another denomination's page may still mention its own "Diocese of…".
        if !saysRomanCatholic, otherDenominationPageMarkers.contains(where: { text.contains($0) }) {
            return .excluded
        }
        if catholicPageMarkers.contains(where: { text.contains($0) }) {
            return .catholic(.websiteText)
        }
        if massMarkers.contains(where: { text.contains($0) }), confessionMarkers.contains(where: { text.contains($0) }) {
            return .catholic(.websiteText)
        }
        return nil
    }

    /// The name-only judgement, for listings with nothing else to go on.
    static func likelihood(name: String) -> Likelihood {
        classify(name: name, website: nil, foundByCatholicSearch: false).likelihood
    }
}

/// A stable identity for a map listing.
///
/// A parish found twice must get the same `UUID`, or caching it twice would
/// create two home-parish candidates for one building. The identifier is derived
/// from Apple Maps' own place identifier where there is one, and otherwise from
/// the name and a coordinate rounded to about eleven meters.
nonisolated enum ParishIdentity {

    static func uuid(mapsIdentifier: String?, name: String, latitude: Double, longitude: Double) -> UUID {
        let seed: String
        if let mapsIdentifier, !mapsIdentifier.isEmpty {
            seed = "maps:" + mapsIdentifier
        } else {
            let lat = (latitude * 10_000).rounded() / 10_000
            let lon = (longitude * 10_000).rounded() / 10_000
            seed = "place:\(name.lowercased())|\(lat)|\(lon)"
        }
        return uuid(from: seed)
    }

    /// A name-based UUID (version 5 layout) from SHA-256 of a seed.
    static func uuid(from seed: String) -> UUID {
        let digest = SHA256.hash(data: Data(("andemos.parish." + seed).utf8))
        var bytes = Array(digest.prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x50   // version 5
        bytes[8] = (bytes[8] & 0x3F) | 0x80   // RFC 4122 variant
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
}

/// One live search result.
nonisolated struct ParishSearchResult: Identifiable, Hashable, Sendable {
    let reference: ParishReference
    let likelihood: CatholicListingFilter.Likelihood
    /// What confirmed it as Catholic, when it is.
    var evidence: CatholicListingFilter.Evidence? = nil
    /// Distance from the searched place, where known.
    let distanceMeters: Double?

    var id: UUID { reference.id }

    /// The same listing, with what its website showed.
    func reclassified(_ classification: CatholicListingFilter.Classification) -> ParishSearchResult {
        ParishSearchResult(
            reference: reference,
            likelihood: classification.likelihood,
            evidence: classification.evidence ?? evidence,
            distanceMeters: distanceMeters
        )
    }
}

/// Official directories a reader can use alongside Andemos's search.
nonisolated enum ParishDirectoryLinks {

    struct Link: Identifiable, Hashable, Sendable {
        let title: String
        let detail: String
        let url: URL

        var id: String { url.absoluteString }
    }

    static let all: [Link] = [
        Link(
            title: "MassTimes.org",
            detail: "A long-running international directory of Mass and confession times.",
            url: URL(string: "https://masstimes.org") ?? URL(filePath: "/")
        ),
        Link(
            title: "GCatholic",
            detail: "Dioceses, churches, and clergy worldwide, organized by country.",
            url: URL(string: "https://gcatholic.org") ?? URL(filePath: "/")
        ),
        Link(
            title: "Catholic-Hierarchy",
            detail: "Every diocese in the world and its bishops.",
            url: URL(string: "https://www.catholic-hierarchy.org") ?? URL(filePath: "/")
        ),
        Link(
            title: "USCCB — Bishops and Dioceses",
            detail: "The United States Conference of Catholic Bishops.",
            url: URL(string: "https://www.usccb.org") ?? URL(filePath: "/")
        )
    ]

    /// Never reproduced in Andemos, always linked.
    static let announcementsNote = """
        Bulletins, announcements, and Mass times belong to each parish and change \
        every week. Andemos opens the parish’s own website rather than copying them, \
        so what you read is always the parish’s current word.
        """
}
