//
//  CharityStudy.swift
//  Andemos
//
//  Study notes for Formation 05 (Charity): the works of mercy, the themes and
//  principles of Catholic social teaching, and the shared directory of Catholic
//  organizations a reader can search.
//
//  The directory lists real organizations with their own published web
//  addresses. Andemos has no partnership with any of them and has not verified their
//  programs, so each entry says so. Andemos does not invent "projects": a reader is
//  sent to the organization's own site for its current work, and the nearby
//  search uses live Apple Maps results rather than fixtures.
//
//  Mission study notes and mission organizations live in `MissionStudy.swift`.
//

import Foundation

// MARK: - Catholic social teaching

/// A theme of Catholic social teaching.
nonisolated struct SocialTeachingTheme: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let explanation: [String]
    let inPractice: [String]
    let citations: [String]
    let symbolName: String
}

/// A work of mercy (CCC 2447).
nonisolated struct WorkOfMercy: Identifiable, Hashable, Sendable {
    enum Kind: String, Sendable { case corporal, spiritual }

    let kind: Kind
    let title: String
    let example: String
    let scripture: String?

    var id: String { kind.rawValue + title }
}

nonisolated enum CharityStudy {

    static let introduction = [
        "Charity is the theological virtue by which we love God above all things and our neighbor as ourselves for the love of God. It is not first a program but a Person: “God is love, and whoever remains in love remains in God and God in him.”",
        "For the Church, charity is not a kind of welfare activity which could equally well be left to others, but is a part of her nature, an indispensable expression of her very being. Benedict XVI names three inseparable responsibilities of the Church: proclaiming the Word of God, celebrating the sacraments, and exercising the ministry of charity.",
        "The Church’s love for the poor is part of her constant tradition. It extends not only to material poverty but also to the many forms of cultural and religious poverty. Christian charity is personal — it looks the other in the face — and it is also social, seeking to change the conditions that cause suffering."
    ]

    static let introductionCitation = "CCC 1822, 2443–2449 · 1 John 4:16 · Deus Caritas Est 22, 25"

    static let worksOfMercy: [WorkOfMercy] = [
        WorkOfMercy(kind: .corporal, title: "Feed the hungry", example: "Volunteer at a parish pantry or bring a meal to a family in need.", scripture: "Matthew 25:35"),
        WorkOfMercy(kind: .corporal, title: "Give drink to the thirsty", example: "Support clean-water work; offer water to workers on a hot day.", scripture: "Matthew 25:35"),
        WorkOfMercy(kind: .corporal, title: "Clothe the naked", example: "Donate good-quality clothing, not only what you no longer want.", scripture: "Matthew 25:36"),
        WorkOfMercy(kind: .corporal, title: "Shelter the homeless", example: "Serve at a shelter; support housing ministries and refugee resettlement.", scripture: "Matthew 25:35"),
        WorkOfMercy(kind: .corporal, title: "Visit the sick", example: "Visit a homebound parishioner; call a friend in the hospital.", scripture: "Matthew 25:36"),
        WorkOfMercy(kind: .corporal, title: "Visit the imprisoned", example: "Pray for prisoners and their families; support prison ministry.", scripture: "Matthew 25:36"),
        WorkOfMercy(kind: .corporal, title: "Bury the dead", example: "Attend funerals; support grieving families in the weeks after.", scripture: "Tobit 1:17"),
        WorkOfMercy(kind: .spiritual, title: "Instruct the ignorant", example: "Teach religious education; share what you have learned, humbly.", scripture: nil),
        WorkOfMercy(kind: .spiritual, title: "Counsel the doubtful", example: "Listen patiently to someone struggling with faith.", scripture: nil),
        WorkOfMercy(kind: .spiritual, title: "Admonish sinners", example: "Speak a hard truth privately, gently, and only out of love.", scripture: "Matthew 18:15"),
        WorkOfMercy(kind: .spiritual, title: "Bear wrongs patiently", example: "Let a slight pass without retaliation.", scripture: "Colossians 3:13"),
        WorkOfMercy(kind: .spiritual, title: "Forgive offenses willingly", example: "Forgive before the other person asks.", scripture: "Matthew 6:14"),
        WorkOfMercy(kind: .spiritual, title: "Comfort the afflicted", example: "Sit with someone who is grieving; send a note.", scripture: "2 Corinthians 1:3–4"),
        WorkOfMercy(kind: .spiritual, title: "Pray for the living and the dead", example: "Keep a list of intentions; offer a Mass for someone who has died.", scripture: "2 Maccabees 12:46")
    ]

    static let worksCitation = "CCC 2447"

    static let themes: [SocialTeachingTheme] = [
        SocialTeachingTheme(
            id: "cst.dignity",
            title: "Life and dignity of the human person",
            summary: "Every human life is sacred, from conception to natural death.",
            explanation: [
                "The dignity of the human person is rooted in his creation in the image and likeness of God. Every other principle of social teaching rests on this one.",
                "Human life must be respected and protected absolutely from the moment of conception. The Church’s concern for life embraces the unborn, the sick, the elderly, the disabled, and every person whose dignity is threatened."
            ],
            inPractice: ["Support pregnancy help and parenting resources", "Accompany the dying and their families", "Refuse speech that dehumanizes anyone"],
            citations: ["CCC 1700–1715", "CCC 2258–2283", "Compendium 105–114"],
            symbolName: "person"
        ),
        SocialTeachingTheme(
            id: "cst.community",
            title: "Call to family, community, and participation",
            summary: "The person is social; the family is the first cell of society.",
            explanation: [
                "The human person needs life in society. The family is the original cell of social life, and it deserves the support of the whole community.",
                "People have a right and a duty to participate in society, seeking together the common good — the sum of social conditions which allow people to reach their fulfillment more fully and more easily."
            ],
            inPractice: ["Protect family time", "Take part in parish and civic life", "Vote and engage public questions conscientiously"],
            citations: ["CCC 1878–1885", "CCC 1905–1912", "CCC 2207–2213"],
            symbolName: "person.3"
        ),
        SocialTeachingTheme(
            id: "cst.rights",
            title: "Rights and responsibilities",
            summary: "Every person has rights that flow from dignity — and duties to others.",
            explanation: [
                "Respect for the human person entails respect for the rights that flow from his dignity as a creature. These rights are prior to society and must be recognized by it.",
                "Rights carry corresponding duties: to one another, to families, and to the larger society."
            ],
            inPractice: ["Defend religious freedom for all", "Advocate for basic needs: food, shelter, health care", "Meet your own obligations faithfully"],
            citations: ["CCC 1929–1933", "CCC 2104–2109", "Compendium 152–159"],
            symbolName: "scale.3d"
        ),
        SocialTeachingTheme(
            id: "cst.poor",
            title: "Option for the poor and vulnerable",
            summary: "The needs of the poor come first in how we judge a society.",
            explanation: [
                "Those who are oppressed by poverty are the object of a preferential love on the part of the Church, which since her origin has never ceased to work for their relief, defense, and liberation.",
                "Love for the poor is incompatible with immoderate love of riches or their selfish use. Giving to the poor is a witness to fraternal charity and also a work of justice pleasing to God."
            ],
            inPractice: ["Serve directly, not only from a distance", "Ask how a decision affects the poorest", "Give regularly and privately"],
            citations: ["CCC 2443–2449", "Compendium 182–184", "Evangelii Gaudium 198"],
            symbolName: "hand.raised"
        ),
        SocialTeachingTheme(
            id: "cst.work",
            title: "Dignity of work and rights of workers",
            summary: "Work is for the person, not the person for work.",
            explanation: [
                "Human work proceeds directly from persons created in the image of God and called to prolong the work of creation. Work is for man, not man for work.",
                "A just wage is the legitimate fruit of work. Refusing or withholding it can be a grave injustice. Workers have the right to safe conditions and to form associations."
            ],
            inPractice: ["Pay employees and contractors justly and on time", "Treat service workers with respect", "Offer your own work to God"],
            citations: ["CCC 2427–2436", "Compendium 255–322"],
            symbolName: "hammer"
        ),
        SocialTeachingTheme(
            id: "cst.solidarity",
            title: "Solidarity",
            summary: "We are one human family, whatever our differences.",
            explanation: [
                "Solidarity is a firm and persevering determination to commit oneself to the common good, because we are all really responsible for all.",
                "It is expressed in the just distribution of goods and in efforts for peace among nations."
            ],
            inPractice: ["Pray for places of conflict by name", "Support international relief", "Welcome migrants and refugees"],
            citations: ["CCC 1939–1942", "Compendium 192–196"],
            symbolName: "globe"
        ),
        SocialTeachingTheme(
            id: "cst.creation",
            title: "Care for God’s creation",
            summary: "The goods of the earth are a gift held in trust for every generation.",
            explanation: [
                "The seventh commandment enjoins respect for the integrity of creation. Dominion over creation is not absolute; it is limited by concern for the quality of life of one’s neighbor, including generations to come.",
                "Pope Francis calls for an integral ecology in which care for the earth and care for the poor are inseparable."
            ],
            inPractice: ["Waste less, especially food", "Choose simplicity in consumption", "Support communities harmed by environmental damage"],
            citations: ["CCC 2415–2418", "Laudato Si’ 137–162"],
            symbolName: "leaf"
        )
    ]

    static let principles: [StudySection] = [
        StudySection(
            title: "The common good",
            paragraphs: ["The sum total of social conditions which allow people, either as groups or as individuals, to reach their fulfillment more fully and more easily. It consists of respect for the person, social well-being and development, and peace."],
            citation: "CCC 1905–1912"
        ),
        StudySection(
            title: "Subsidiarity",
            paragraphs: ["A community of a higher order should not interfere in the internal life of a community of a lower order, depriving the latter of its functions, but rather support it in case of need. What families and local communities can do well, they should be helped to do."],
            citation: "CCC 1883–1885"
        ),
        StudySection(
            title: "Universal destination of goods",
            paragraphs: ["The goods of creation are destined for the whole human race. The right to private property does not abolish this; the owner is a steward who should make them fruitful and share their benefits."],
            citation: "CCC 2402–2406"
        )
    ]

    static let cards: [StudyCard] = [
        StudyCard(question: "What are the three inseparable responsibilities of the Church, according to Deus Caritas Est?", answer: "Proclaiming the Word of God, celebrating the sacraments, and exercising the ministry of charity.", citation: "Deus Caritas Est 25"),
        StudyCard(question: "How many works of mercy are there?", answer: "Fourteen: seven corporal and seven spiritual.", citation: "CCC 2447"),
        StudyCard(question: "What is subsidiarity?", answer: "Higher communities should support, not absorb, the functions of lower ones such as families and local groups.", citation: "CCC 1883"),
        StudyCard(question: "What is the common good?", answer: "The social conditions that allow people to reach their fulfillment more fully and more easily.", citation: "CCC 1906"),
        StudyCard(question: "What is solidarity?", answer: "A firm and persevering determination to commit oneself to the common good, because we are all really responsible for all.", citation: "CCC 1939 · Sollicitudo Rei Socialis 38"),
        StudyCard(question: "Who founded the Society of St. Vincent de Paul?", answer: "Blessed Frédéric Ozanam and companions, in Paris in 1833.", citation: "Society of St. Vincent de Paul"),
        StudyCard(question: "Which parable answers the question “Who is my neighbor?”", answer: "The Good Samaritan: the neighbor is the one who shows mercy.", citation: "Luke 10:25–37")
    ]

    /// Passages at the heart of the Church’s teaching on charity.
    static let keyPassages: [ScripturePassage] = [
        ScripturePassage(reference: "Matthew 25:31–46", title: "The judgment of the nations", note: "“Whatever you did for one of the least of these brothers of mine, you did for me.”"),
        ScripturePassage(reference: "Luke 10:25–37", title: "The Good Samaritan", note: "The neighbor is the one who showed mercy."),
        ScripturePassage(reference: "Luke 16:19–31", title: "The rich man and Lazarus", note: "A warning against indifference to the poor at one’s own gate."),
        ScripturePassage(reference: "James 2:14–17", title: "Faith and works", note: "Faith, if it does not have works, is dead."),
        ScripturePassage(reference: "1 John 3:17–18", title: "Love in deed and truth", note: "Let us love not in word or speech but in deed and truth."),
        ScripturePassage(reference: "Acts 4:32–35", title: "The first community", note: "There was no needy person among them."),
        ScripturePassage(reference: "1 Corinthians 13", title: "The hymn to love", note: "If I have not love, I am nothing.")
    ]

    static let practices: [SuggestedPractice] = [
        SuggestedPractice(title: "One work of mercy", detail: "Choose one of the fourteen today", category: .charity),
        SuggestedPractice(title: "Give privately", detail: "A gift no one will know about", category: .charity),
        SuggestedPractice(title: "Call someone alone", detail: "A homebound or grieving person", category: .service)
    ]

    static let sources: [StudySource] = [.catechism, .deusCaritasEst, .socialCompendium, .caritasInVeritate, .laudatoSi, .fratelliTutti]
}

// MARK: - Organization directory

/// What an organization works on.
nonisolated enum OutreachFocus: String, CaseIterable, Identifiable, Sendable {
    case hunger
    case relief
    case refugees
    case health
    case education
    case persecutedChurch
    case life
    case elderly
    case homeVisits
    case evangelization
    case missionService
    case parishSupport

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hunger: String(localized: "Hunger")
        case .relief: String(localized: "Disaster relief")
        case .refugees: String(localized: "Refugees & migrants")
        case .health: String(localized: "Health care")
        case .education: String(localized: "Education")
        case .persecutedChurch: String(localized: "Persecuted Church")
        case .life: String(localized: "Life & pregnancy")
        case .elderly: String(localized: "Elderly care")
        case .homeVisits: String(localized: "Home visits")
        case .evangelization: String(localized: "Evangelization")
        case .missionService: String(localized: "Lay mission service")
        case .parishSupport: String(localized: "Mission dioceses")
        }
    }

    var symbolName: String {
        switch self {
        case .hunger: "fork.knife"
        case .relief: "house.lodge"
        case .refugees: "figure.walk.motion"
        case .health: "cross.case"
        case .education: "graduationcap"
        case .persecutedChurch: "shield"
        case .life: "heart.circle"
        case .elderly: "figure.and.child.holdinghands"
        case .homeVisits: "door.left.hand.open"
        case .evangelization: "megaphone"
        case .missionService: "airplane.departure"
        case .parishSupport: "building.columns"
        }
    }
}

/// Where an organization works.
nonisolated enum OutreachRegion: String, CaseIterable, Identifiable, Sendable {
    case worldwide
    case africa
    case americas
    case asia
    case europe
    case middleEast
    case oceania
    case unitedStates

    var id: String { rawValue }

    var title: String {
        switch self {
        case .worldwide: String(localized: "Worldwide")
        case .africa: String(localized: "Africa")
        case .americas: String(localized: "The Americas")
        case .asia: String(localized: "Asia")
        case .europe: String(localized: "Europe")
        case .middleEast: String(localized: "Middle East")
        case .oceania: String(localized: "Oceania")
        case .unitedStates: String(localized: "United States")
        }
    }
}

/// How a reader can take part.
nonisolated enum Engagement: String, CaseIterable, Identifiable, Sendable {
    case give
    case volunteer
    case pray
    case serveAbroad

    var id: String { rawValue }

    var title: String {
        switch self {
        case .give: String(localized: "Give")
        case .volunteer: String(localized: "Volunteer")
        case .pray: String(localized: "Pray")
        case .serveAbroad: String(localized: "Serve long-term")
        }
    }

    var symbolName: String {
        switch self {
        case .give: "gift"
        case .volunteer: "hands.sparkles"
        case .pray: "hands.and.sparkles"
        case .serveAbroad: "globe.americas"
        }
    }
}

/// A real Catholic organization, described from its own public self-description.
nonisolated struct CatholicOrganization: Identifiable, Hashable, Sendable {
    enum Area: String, Sendable { case charity, mission }

    let id: String
    let name: String
    let area: Area
    let founded: String
    let basedIn: String
    let summary: String
    let focus: [OutreachFocus]
    let regions: [OutreachRegion]
    let engagement: [Engagement]
    let website: URL

    var host: String { website.host() ?? website.absoluteString }
}

/// A query against the organization directory.
nonisolated struct OrganizationQuery: Equatable, Sendable {
    var text: String = ""
    var focus: OutreachFocus?
    var region: OutreachRegion?
    var engagement: Engagement?

    var isEmpty: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && focus == nil && region == nil && engagement == nil
    }
}

nonisolated enum OrganizationDirectory {

    static let disclosure = """
        Listed so you can find them. Andemos has no partnership with these \
        organizations, receives nothing from them, and has not verified their \
        programs. Read each organization’s own site before giving or volunteering.
        """

    static func organizations(in area: CatholicOrganization.Area) -> [CatholicOrganization] {
        all.filter { $0.area == area }
    }

    /// Filters a set of organizations. Worldwide organizations match any region,
    /// because they work there too.
    static func search(
        _ query: OrganizationQuery,
        in organizations: [CatholicOrganization]
    ) -> [CatholicOrganization] {
        let needle = query.text.trimmingCharacters(in: .whitespacesAndNewlines)

        return organizations.filter { organization in
            if let focus = query.focus, !organization.focus.contains(focus) { return false }
            if let engagement = query.engagement, !organization.engagement.contains(engagement) { return false }
            if let region = query.region,
               !organization.regions.contains(region),
               !organization.regions.contains(.worldwide) {
                return false
            }
            guard !needle.isEmpty else { return true }

            let haystack = ([organization.name, organization.summary, organization.basedIn]
                + organization.focus.map(\.title)
                + organization.regions.map(\.title)).joined(separator: " ")
            return haystack.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    static let all: [CatholicOrganization] = charityOrganizations + missionOrganizations

    /// Builds a directory URL. Shared with `MissionStudy.swift`.
    static func url(_ string: String) -> URL {
        // Every literal is a well-formed absolute URL; a malformed one is a
        // programming error that the directory tests catch.
        URL(string: string) ?? URL(filePath: "/")
    }
}

// MARK: - Charity organizations

nonisolated extension OrganizationDirectory {

    static let charityOrganizations: [CatholicOrganization] = [
        CatholicOrganization(
            id: "org.crs", name: "Catholic Relief Services", area: .charity,
            founded: "1943", basedIn: "Baltimore, United States",
            summary: "The official international humanitarian agency of the Catholic community in the United States, working on emergency response, agriculture, health, water, and peacebuilding. Its Lenten program, CRS Rice Bowl, is used in many parishes.",
            focus: [.relief, .hunger, .health, .refugees, .education], regions: [.worldwide],
            engagement: [.give, .pray, .volunteer], website: url("https://www.crs.org")
        ),
        CatholicOrganization(
            id: "org.caritas", name: "Caritas Internationalis", area: .charity,
            founded: "1951", basedIn: "Vatican City",
            summary: "A confederation of more than 160 Catholic relief, development, and social service organizations working in nearly every country, coordinating responses to disasters and poverty.",
            focus: [.relief, .hunger, .refugees, .health], regions: [.worldwide],
            engagement: [.give, .pray], website: url("https://www.caritas.org")
        ),
        CatholicOrganization(
            id: "org.ccusa", name: "Catholic Charities USA", area: .charity,
            founded: "1910", basedIn: "Alexandria, Virginia, United States",
            summary: "The national office for a network of local Catholic Charities agencies providing food, housing, disaster recovery, immigration services, and family support across the United States.",
            focus: [.hunger, .relief, .refugees, .elderly], regions: [.unitedStates],
            engagement: [.give, .volunteer], website: url("https://www.catholiccharitiesusa.org")
        ),
        CatholicOrganization(
            id: "org.ssvp", name: "Society of St. Vincent de Paul", area: .charity,
            founded: "1833", basedIn: "Paris, France (international council)",
            summary: "A lay Catholic society founded by Blessed Frédéric Ozanam and companions, whose members serve the poor person to person — above all through home visits — in parish conferences around the world.",
            focus: [.homeVisits, .hunger, .elderly], regions: [.worldwide],
            engagement: [.volunteer, .give, .pray], website: url("https://www.ssvpglobal.org")
        ),
        CatholicOrganization(
            id: "org.svdpusa", name: "St. Vincent de Paul — United States", area: .charity,
            founded: "1845", basedIn: "St. Louis, United States",
            summary: "The national council of the Society in the United States, supporting parish conferences that offer home visits, food, rent and utility help, and thrift stores.",
            focus: [.homeVisits, .hunger], regions: [.unitedStates],
            engagement: [.volunteer, .give], website: url("https://www.svdpusa.org")
        ),
        CatholicOrganization(
            id: "org.acn", name: "Aid to the Church in Need", area: .charity,
            founded: "1947", basedIn: "Königstein, Germany",
            summary: "A pontifical foundation supporting Christians where they are persecuted, oppressed, or in pastoral need — funding the formation of priests and religious, chapels, Bibles, and emergency aid.",
            focus: [.persecutedChurch, .parishSupport], regions: [.worldwide, .middleEast, .africa, .asia],
            engagement: [.give, .pray], website: url("https://www.acninternational.org")
        ),
        CatholicOrganization(
            id: "org.cnewa", name: "Catholic Near East Welfare Association", area: .charity,
            founded: "1926", basedIn: "New York, United States",
            summary: "A papal agency supporting the Eastern Catholic Churches and the peoples of the Middle East, Northeast Africa, India, and Eastern Europe through pastoral and humanitarian work.",
            focus: [.persecutedChurch, .health, .education, .refugees], regions: [.middleEast, .africa, .asia, .europe],
            engagement: [.give, .pray], website: url("https://cnewa.org")
        ),
        CatholicOrganization(
            id: "org.jrs", name: "Jesuit Refugee Service", area: .charity,
            founded: "1980", basedIn: "Rome, Italy",
            summary: "Founded by Fr. Pedro Arrupe, SJ, to accompany, serve, and advocate for refugees and other forcibly displaced people, with a strong emphasis on education.",
            focus: [.refugees, .education], regions: [.worldwide],
            engagement: [.give, .volunteer, .pray], website: url("https://jrs.net")
        ),
        CatholicOrganization(
            id: "org.cmmb", name: "CMMB — Catholic Medical Mission Board", area: .charity,
            founded: "1912", basedIn: "New York, United States",
            summary: "A Catholic global health organization working on maternal and child health and community health programs, and placing medical volunteers.",
            focus: [.health], regions: [.africa, .americas],
            engagement: [.give, .serveAbroad], website: url("https://cmmb.org")
        ),
        CatholicOrganization(
            id: "org.malta", name: "Sovereign Order of Malta", area: .charity,
            founded: "c. 1048", basedIn: "Rome, Italy",
            summary: "One of the oldest institutions of Western civilization, a lay religious order devoted to the defense of the faith and assistance to the poor and the sick, with medical and humanitarian work in many countries.",
            focus: [.health, .relief, .elderly, .refugees], regions: [.worldwide],
            engagement: [.volunteer, .give], website: url("https://www.orderofmalta.int")
        ),
        CatholicOrganization(
            id: "org.santegidio", name: "Community of Sant’Egidio", area: .charity,
            founded: "1968", basedIn: "Rome, Italy",
            summary: "A lay Catholic community devoted to prayer, the poor, and peace, with friendship-based service to the elderly, homeless, migrants, and prisoners, and work for dialogue and conflict resolution.",
            focus: [.elderly, .refugees, .homeVisits], regions: [.worldwide],
            engagement: [.volunteer, .pray], website: url("https://www.santegidio.org")
        ),
        CatholicOrganization(
            id: "org.kofc", name: "Knights of Columbus", area: .charity,
            founded: "1882", basedIn: "New Haven, United States",
            summary: "A Catholic fraternal organization founded by Blessed Michael McGivney, organized in parish councils that run local charity, support families, and serve the Church.",
            focus: [.hunger, .life, .parishSupport], regions: [.americas, .europe, .asia],
            engagement: [.volunteer, .give, .pray], website: url("https://www.kofc.org")
        ),
        CatholicOrganization(
            id: "org.littlesisters", name: "Little Sisters of the Poor", area: .charity,
            founded: "1839", basedIn: "Saint-Pern, France",
            summary: "An international congregation of women religious founded by St. Jeanne Jugan, caring for the elderly poor in homes around the world.",
            focus: [.elderly], regions: [.worldwide],
            engagement: [.volunteer, .give, .pray], website: url("https://littlesistersofthepoor.org")
        ),
        CatholicOrganization(
            id: "org.sistersoflife", name: "Sisters of Life", area: .charity,
            founded: "1991", basedIn: "New York, United States",
            summary: "A religious community dedicated to the protection and enhancement of the sacredness of every human life, accompanying pregnant women in need and those suffering after abortion.",
            focus: [.life], regions: [.americas],
            engagement: [.pray, .give, .volunteer], website: url("https://sistersoflife.org")
        ),
        CatholicOrganization(
            id: "org.cafod", name: "CAFOD", area: .charity,
            founded: "1962", basedIn: "London, United Kingdom",
            summary: "The Catholic Agency for Overseas Development, the official aid agency of the Catholic Church in England and Wales, and a member of Caritas Internationalis.",
            focus: [.relief, .hunger, .health], regions: [.worldwide, .europe],
            engagement: [.give, .volunteer, .pray], website: url("https://cafod.org.uk")
        ),
        CatholicOrganization(
            id: "org.trocaire", name: "Trócaire", area: .charity,
            founded: "1973", basedIn: "Maynooth, Ireland",
            summary: "The official overseas development agency of the Catholic Church in Ireland, working on emergency response, livelihoods, and human rights.",
            focus: [.relief, .hunger], regions: [.africa, .americas, .middleEast, .asia, .europe],
            engagement: [.give, .pray], website: url("https://www.trocaire.org")
        ),
        CatholicOrganization(
            id: "org.caritasaustralia", name: "Caritas Australia", area: .charity,
            founded: "1964", basedIn: "Sydney, Australia",
            summary: "The international aid and development organization of the Catholic Church in Australia, with programs in the Pacific, Asia, and Africa.",
            focus: [.relief, .hunger, .education], regions: [.oceania, .asia, .africa],
            engagement: [.give, .pray], website: url("https://www.caritas.org.au")
        ),
        CatholicOrganization(
            id: "org.devp", name: "Development and Peace — Caritas Canada", area: .charity,
            founded: "1967", basedIn: "Montréal, Canada",
            summary: "The official international development organization of the Catholic Church in Canada, supporting partners working for justice in the Global South.",
            focus: [.relief, .hunger], regions: [.americas, .africa, .asia],
            engagement: [.give, .pray], website: url("https://www.devp.org")
        ),
        CatholicOrganization(
            id: "org.misereor", name: "Misereor", area: .charity,
            founded: "1958", basedIn: "Aachen, Germany",
            summary: "The German Catholic bishops’ organization for development cooperation, supporting projects against hunger, disease, and poverty.",
            focus: [.hunger, .health, .education], regions: [.africa, .asia, .americas],
            engagement: [.give, .pray], website: url("https://www.misereor.org")
        ),
        CatholicOrganization(
            id: "org.unbound", name: "Unbound", area: .charity,
            founded: "1981", basedIn: "Kansas City, United States",
            summary: "An international nonprofit founded by Catholic lay people, connecting sponsors with children, youth, and elders living in poverty.",
            focus: [.education, .elderly, .hunger], regions: [.africa, .americas, .asia],
            engagement: [.give, .pray], website: url("https://www.unbound.org")
        ),
        CatholicOrganization(
            id: "org.catholicworker", name: "Catholic Worker Movement", area: .charity,
            founded: "1933", basedIn: "New York, United States",
            summary: "Founded by Dorothy Day and Peter Maurin, a movement of independent houses of hospitality that live the works of mercy with the poor, the hungry, and the homeless.",
            focus: [.hunger, .homeVisits], regions: [.unitedStates, .europe, .oceania],
            engagement: [.volunteer, .give, .pray], website: url("https://catholicworker.org")
        ),
        CatholicOrganization(
            id: "org.crosscatholic", name: "Cross Catholic Outreach", area: .charity,
            founded: "2001", basedIn: "Boca Raton, Florida, United States",
            summary: "A Catholic relief ministry that funds the work of priests, sisters, and dioceses serving the poor — food, clean water, housing, and schools in the developing world.",
            focus: [.hunger, .relief, .education, .health], regions: [.americas, .africa, .asia],
            engagement: [.give, .pray], website: url("https://crosscatholic.org")
        ),
        CatholicOrganization(
            id: "org.cchd", name: "Catholic Campaign for Human Development", area: .charity,
            founded: "1969", basedIn: "Washington, D.C., United States",
            summary: "The domestic anti-poverty program of the U.S. Catholic bishops, funding community groups that help low-income people break the cycle of poverty.",
            focus: [.hunger, .education], regions: [.unitedStates],
            engagement: [.give, .pray], website: url("https://www.usccb.org/committees/catholic-campaign-human-development")
        ),
        CatholicOrganization(
            id: "org.clinic", name: "Catholic Legal Immigration Network (CLINIC)", area: .charity,
            founded: "1988", basedIn: "Silver Spring, Maryland, United States",
            summary: "Supports a national network of Catholic and community legal immigration programs that serve immigrants and their families.",
            focus: [.refugees], regions: [.unitedStates],
            engagement: [.give, .volunteer], website: url("https://www.cliniclegal.org")
        ),
        CatholicOrganization(
            id: "org.cha", name: "Catholic Health Association of the United States", area: .charity,
            founded: "1915", basedIn: "St. Louis, United States",
            summary: "The national association of Catholic hospitals, health systems, and long-term care facilities — the largest group of nonprofit health care providers in the country.",
            focus: [.health, .elderly], regions: [.unitedStates],
            engagement: [.pray, .volunteer], website: url("https://www.chausa.org")
        ),
        CatholicOrganization(
            id: "org.catholicrurallife", name: "Catholic Rural Life", area: .charity,
            founded: "1923", basedIn: "St. Paul, Minnesota, United States",
            summary: "Serves the Church in rural America — farm families, rural parishes, and care for the land — drawing on Catholic social teaching.",
            focus: [.hunger, .parishSupport], regions: [.unitedStates],
            engagement: [.give, .pray, .volunteer], website: url("https://catholicrurallife.org")
        ),
        CatholicOrganization(
            id: "org.cda", name: "Catholic Daughters of the Americas", area: .charity,
            founded: "1903", basedIn: "New York, United States",
            summary: "One of the oldest and largest organizations of Catholic women in the Americas, organized in local courts that serve their parishes and communities.",
            focus: [.parishSupport, .life, .hunger], regions: [.americas],
            engagement: [.volunteer, .give, .pray], website: url("https://www.catholicdaughters.org")
        ),
        CatholicOrganization(
            id: "org.cfr", name: "Franciscan Friars of the Renewal", area: .charity,
            founded: "1987", basedIn: "Bronx, New York, United States",
            summary: "A Franciscan community living in poor neighborhoods, running shelters, food programs, and outreach to the homeless alongside preaching and prayer.",
            focus: [.hunger, .homeVisits, .evangelization], regions: [.americas, .europe],
            engagement: [.give, .pray, .volunteer], website: url("https://franciscanfriars.com")
        ),
        CatholicOrganization(
            id: "org.nph", name: "Nuestros Pequeños Hermanos (NPH)", area: .charity,
            founded: "1954", basedIn: "Cuernavaca, Mexico",
            summary: "Founded by Fr. William Wasson, a family of homes caring for orphaned and vulnerable children in Latin America and the Caribbean, with schools and clinics.",
            focus: [.education, .health], regions: [.americas],
            engagement: [.give, .volunteer, .serveAbroad], website: url("https://nph.org")
        ),
        CatholicOrganization(
            id: "org.aic", name: "AIC — International Association of Charities", area: .charity,
            founded: "1617", basedIn: "Founded in Châtillon-les-Dombes, France",
            summary: "The first lay association founded by St. Vincent de Paul, known in many places as the Ladies of Charity: women serving people in poverty in more than fifty countries.",
            focus: [.homeVisits, .hunger, .elderly], regions: [.worldwide],
            engagement: [.volunteer, .give, .pray], website: url("https://www.aic-international.org")
        ),
        CatholicOrganization(
            id: "org.kolping", name: "Kolping International", area: .charity,
            founded: "1850", basedIn: "Cologne, Germany",
            summary: "A Catholic social association begun by Bl. Adolph Kolping for young workers, now active in some sixty countries with job training, family support, and development projects.",
            focus: [.education, .parishSupport], regions: [.worldwide],
            engagement: [.volunteer, .give], website: url("https://www.kolping.net")
        ),
        CatholicOrganization(
            id: "org.caritaseuropa", name: "Caritas Europa", area: .charity,
            founded: "1971", basedIn: "Brussels, Belgium",
            summary: "The European network of Caritas organizations, working against poverty and social exclusion and for migrants across the continent.",
            focus: [.refugees, .hunger, .relief], regions: [.europe],
            engagement: [.give, .pray], website: url("https://www.caritas.eu")
        ),
        CatholicOrganization(
            id: "org.secourscatholique", name: "Secours Catholique — Caritas France", area: .charity,
            founded: "1946", basedIn: "Paris, France",
            summary: "Founded by Mgr Jean Rodhain after the Second World War, the Catholic Church’s main charity in France, with volunteers in nearly every town.",
            focus: [.hunger, .refugees, .homeVisits], regions: [.europe, .africa],
            engagement: [.volunteer, .give, .pray], website: url("https://www.secours-catholique.org")
        ),
        CatholicOrganization(
            id: "org.caritasgermany", name: "Caritas Germany (Deutscher Caritasverband)", area: .charity,
            founded: "1897", basedIn: "Freiburg, Germany",
            summary: "The social welfare organization of the Catholic Church in Germany, one of the largest in Europe, running hospitals, care homes, counseling, and international disaster aid.",
            focus: [.health, .elderly, .relief, .refugees], regions: [.europe, .worldwide],
            engagement: [.volunteer, .give], website: url("https://www.caritas.de")
        ),
        CatholicOrganization(
            id: "org.sciaf", name: "SCIAF", area: .charity,
            founded: "1965", basedIn: "Glasgow, United Kingdom",
            summary: "The Scottish Catholic International Aid Fund, the official aid agency of the Catholic Church in Scotland and a member of Caritas Internationalis.",
            focus: [.relief, .hunger], regions: [.africa, .americas, .asia],
            engagement: [.give, .pray], website: url("https://www.sciaf.org.uk")
        )
    ]
}

// MARK: - The works of mercy this week

nonisolated extension CharityStudy {
    /// One small, concrete way to live each work of mercy this week, keyed by
    /// the work's title. Most need no money at all (CCC 2447).
    static let mercyThisWeek: [String: String] = [
        "Feed the hungry": "Bring two items from your parish pantry list to Mass on Sunday.",
        "Give drink to the thirsty": "Leave cold water out for a delivery driver or the mail carrier.",
        "Clothe the naked": "Choose one good coat or pair of shoes to give away, not only what is worn out.",
        "Shelter the homeless": "Learn the name of a shelter near you, and ask what it needs.",
        "Visit the sick": "Call or visit someone who is ill or homebound.",
        "Visit the imprisoned": "Pray for someone in prison by name, or write to a prison ministry about how to help.",
        "Bury the dead": "Go to a funeral at your parish, or send a note to someone grieving.",
        "Instruct the ignorant": "Share one thing you learned about the faith this week, gently.",
        "Counsel the doubtful": "Make time to listen to a friend who is unsure, without hurrying to answer.",
        "Admonish sinners": "Before correcting anyone, pray for them, and speak privately and kindly.",
        "Bear wrongs patiently": "Let one slight pass this week without a reply.",
        "Forgive offenses willingly": "Name one person to forgive in your prayer tonight.",
        "Comfort the afflicted": "Send a message to someone who is having a hard time.",
        "Pray for the living and the dead": "Pray for someone who has died, and for someone who has no one to pray for them."
    ]

    /// This week's way to live a work of mercy, or its usual example.
    static func thisWeek(_ work: WorkOfMercy) -> String {
        mercyThisWeek[work.title] ?? work.example
    }
}
