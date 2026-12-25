//
//  ParishSacraments.swift
//  Andemos
//
//  How to ask the parish for a sacrament: what it is, who to ask, what to
//  bring, how long it usually takes, and how to reach the office. Plus the
//  parish office's own details — sample data for the sample parishes.
//
//  Charter Principle 2: this is a path to the parish, not a record. Nothing
//  here tracks, verifies, or rewards the reception of a sacrament. Requests
//  go to the parish by phone, email, or in person; Andemos sends nothing.
//
//  The documents and timelines are what U.S. dioceses commonly publish
//  (Archdioceses of Denver, Washington, and Seattle; the USCCB) and the Code
//  of Canon Law. Each parish and diocese sets its own details, so every
//  page says to confirm with the parish.
//

import Foundation

/// One path into the parish for a sacrament.
nonisolated struct SacramentRequest: Identifiable, Hashable, Sendable {
    enum Kind: String, CaseIterable, Identifiable, Sendable {
        case infantBaptism
        case firstCommunion
        case confirmation
        case marriage
        case anointing
        case ocia

        var id: String { rawValue }
    }

    let kind: Kind
    let title: String
    let symbolName: String
    /// What the sacrament is, in one line.
    let summary: String
    /// Where the Catechism teaches it, e.g. "CCC 1213".
    let citation: String
    let whoToAsk: String
    let whatToBring: [String]
    let timeline: String
    /// Anything else worth knowing before calling: sponsors, special cases.
    let goodToKnow: [String]
    /// Shown first, in the warning color, when the need may be urgent.
    let urgentNote: String?
    /// The study guide in Learn, where there is one.
    let sacrament: Sacrament?
    let sources: [ParishSourceLink]

    var id: String { kind.rawValue }
    var isUrgentCapable: Bool { urgentNote != nil }
}

nonisolated enum SacramentRequests {

    static let all: [SacramentRequest] = [baptism, firstCommunion, confirmation, marriage, anointing, ocia]

    static func request(_ kind: SacramentRequest.Kind) -> SacramentRequest {
        all.first { $0.kind == kind } ?? baptism
    }

    private static let catechism = ParishSourceLink(
        title: "Catechism of the Catholic Church",
        url: ParishSourceLink.url("https://www.vatican.va/archive/ENG0015/_INDEX.HTM")
    )

    static let baptism = SacramentRequest(
        kind: .infantBaptism,
        title: "Baptism for a child",
        symbolName: "drop",
        summary: "Baptism frees from sin and gives new life in Christ, making the child a member of his Church.",
        citation: "CCC 1213",
        whoToAsk: "Call the parish office. A priest or deacon will meet with you and set the date.",
        whatToBring: [
            "The child’s birth certificate",
            "The names of the godparent or godparents",
            "A sponsor certificate for each godparent, from the godparent’s own parish",
            "Proof of a baptism preparation class, if your parish asks for one"
        ],
        timeline: "Call during pregnancy or soon after the birth. Most parishes ask parents, and often godparents, to attend a short preparation class; the date is set once the paperwork is in.",
        goodToKnow: [
            "A godparent must be at least 16, a confirmed Catholic who has received the Eucharist and lives the faith, and not the child’s parent. One Catholic godparent is enough (canon 874).",
            "Parents promise to raise the child in the faith (canon 868)."
        ],
        urgentNote: "If a baby is in danger of death, call the parish or the hospital chaplain now. In an emergency anyone may baptize, pouring water on the head and saying, “I baptize you in the name of the Father, and of the Son, and of the Holy Spirit” (CCC 1256).",
        sacrament: .baptism,
        sources: [
            ParishSourceLink(title: "Archdiocese of Denver — Baptism", url: ParishSourceLink.url("https://archden.org/sacraments/baptism/")),
            ParishSourceLink(title: "Code of Canon Law, canons 834–878", url: ParishSourceLink.url("https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann834-878_en.html")),
            catechism
        ]
    )

    static let firstCommunion = SacramentRequest(
        kind: .firstCommunion,
        title: "First Communion",
        symbolName: "circle.circle",
        summary: "In Holy Communion we receive Christ himself, who gives himself to us as our food.",
        citation: "CCC 1322",
        whoToAsk: "The parish’s faith formation office (religious education), or your child’s Catholic school.",
        whatToBring: [
            "The child’s baptismal certificate, if baptized at another parish",
            "Registration for the parish’s faith formation, or enrollment in a Catholic school"
        ],
        timeline: "Usually two years of preparation, with First Communion around age 7, often in the Easter season. First Confession comes before First Communion (canon 914).",
        goodToKnow: [
            "A child who is not yet baptized by age 7 is usually prepared through the children’s path of OCIA.",
            "Parents are a child’s first teachers; most programs include something for parents too."
        ],
        urgentNote: nil,
        sacrament: .eucharist,
        sources: [
            ParishSourceLink(title: "Code of Canon Law, canons 879–958", url: ParishSourceLink.url("https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann879-958_en.html")),
            catechism
        ]
    )

    static let confirmation = SacramentRequest(
        kind: .confirmation,
        title: "Confirmation",
        symbolName: "flame",
        summary: "Confirmation completes the grace of Baptism, sealing the confirmed with the gift of the Holy Spirit.",
        citation: "CCC 1285",
        whoToAsk: "The parish’s faith formation office for young people. Adults ask about OCIA or adult Confirmation.",
        whatToBring: [
            "A baptismal certificate",
            "Your sponsor’s name, and a sponsor certificate from their parish",
            "A Confirmation name, if your diocese asks for one"
        ],
        timeline: "The age varies by diocese — often middle school or high school, after one or two years of preparation. The bishop usually confirms, on a date the diocese sets.",
        goodToKnow: [
            "A sponsor must be at least 16, a confirmed Catholic who has received the Eucharist and lives the faith, and not a parent (canons 874, 893).",
            "Your baptismal godparent is a fitting choice (canon 893)."
        ],
        urgentNote: nil,
        sacrament: .confirmation,
        sources: [
            ParishSourceLink(title: "Archdiocese of Denver — Confirmation", url: ParishSourceLink.url("https://archden.org/sacraments/confirmation/")),
            ParishSourceLink(title: "Code of Canon Law, canons 879–958", url: ParishSourceLink.url("https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann879-958_en.html")),
            catechism
        ]
    )

    static let marriage = SacramentRequest(
        kind: .marriage,
        title: "Marriage preparation",
        symbolName: "heart.circle",
        summary: "Marriage is a lifelong covenant of a man and a woman, raised by Christ to a sacrament.",
        citation: "CCC 1601",
        whoToAsk: "The priest or deacon at the parish where you hope to marry — before you book a reception hall.",
        whatToBring: [
            "A newly issued baptismal certificate for each Catholic, dated within six months of the wedding",
            "If either of you was married before, say so at the first meeting",
            "Your civil marriage license, closer to the date"
        ],
        timeline: "Contact the parish at least six months before the wedding, often more. Preparation includes meetings with the priest or deacon, a premarital inventory, and a course such as Pre-Cana.",
        goodToKnow: [
            "Ask for the certificate from the parish where you were baptized; it will carry any notes added since.",
            "A Catholic marrying someone of another faith can marry in the Church; the priest will explain what is needed."
        ],
        urgentNote: nil,
        sacrament: .matrimony,
        sources: [
            ParishSourceLink(title: "Archdiocese of Washington — Marriage preparation", url: ParishSourceLink.url("https://adw.org/living-the-faith/marriage-family/marriage-preparation/")),
            ParishSourceLink(title: "Archdiocese of Seattle — Preparing for marriage", url: ParishSourceLink.url("https://archseattle.org/living-catholic/marriage/preparing-for-marriage/")),
            ParishSourceLink(title: "USCCB — For Your Marriage", url: ParishSourceLink.url("https://www.foryourmarriage.org")),
            ParishSourceLink(title: "Code of Canon Law, canons 998–1165", url: ParishSourceLink.url("https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann998-1165_en.html"))
        ]
    )

    static let anointing = SacramentRequest(
        kind: .anointing,
        title: "Anointing of the Sick",
        symbolName: "cross.vial",
        summary: "Anointing gives Christ’s strength, peace, and courage to the seriously ill and the frail elderly.",
        citation: "CCC 1514–1520",
        whoToAsk: "Any priest. Call your parish, or ask a hospital or care home for the Catholic chaplain.",
        whatToBring: [
            "Nothing is needed",
            "If you can, tell the priest the person’s name, where they are, and whether they are able to confess and receive Communion"
        ],
        timeline: "Call early — at the start of a serious illness, before a serious operation, or as age makes someone frail. Don’t wait for the last moments. It can be received again if the illness grows worse (canon 1004).",
        goodToKnow: [
            "When death is near, ask for Confession, the Anointing, and Communion as Viaticum, the food for the journey.",
            "Only a priest can anoint. A deacon or lay minister can pray with the sick and bring Communion."
        ],
        urgentNote: "If someone is dying or gravely ill, call the parish now — most parishes have a priest on call at any hour. In a hospital, ask the staff to call the Catholic chaplain. In a medical emergency, call your local emergency number first.",
        sacrament: .anointingOfTheSick,
        sources: [
            ParishSourceLink(title: "Code of Canon Law, canons 998–1165", url: ParishSourceLink.url("https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann998-1165_en.html")),
            catechism
        ]
    )

    static let ocia = SacramentRequest(
        kind: .ocia,
        title: "Becoming Catholic (OCIA)",
        symbolName: "figure.walk.arrival",
        summary: "The Order of Christian Initiation of Adults welcomes adults to Baptism, Confirmation, and the Eucharist.",
        citation: "CCC 1232",
        whoToAsk: "The parish office — ask for the OCIA coordinator. You can come just to ask questions; there’s no commitment.",
        whatToBring: [
            "Nothing, to begin",
            "If you were baptized in another Christian church, its name and the date, or the certificate",
            "If you or your spouse were married before, mention it early; it may need some time"
        ],
        timeline: "You can begin asking at any time. Many are received at the Easter Vigil after a period of formation; those already baptized may be received sooner, when they are ready.",
        goodToKnow: [
            "Catholics baptized as infants who never received First Communion or Confirmation are prepared through OCIA too.",
            "A Catholic who has been away and wants to return needs no program: go to Confession."
        ],
        urgentNote: nil,
        sacrament: nil,
        sources: [
            ParishSourceLink(title: "USCCB — OCIA", url: ParishSourceLink.url("https://www.usccb.org/committees/evangelization-catechesis/ocia")),
            catechism
        ]
    )
}

// MARK: - The parish office

/// How to reach a parish, and what it publishes for holy days and its
/// pantry. For the sample parishes every value is invented and the views
/// say so; for a parish from Apple Maps it is the listing's own phone,
/// address, and website, with nothing invented.
nonisolated struct ParishOffice: Sendable {
    let phone: String?
    let email: String?
    let address: String?
    let website: URL?
    let latitude: Double?
    let longitude: Double?
    let officeHours: String?
    /// A number for a priest in an emergency, where the parish publishes one.
    let emergencyPhone: String?
    /// Mass times on a holy day of obligation.
    let holyDayMasses: [String]
    /// What the parish pantry is short of.
    let pantryNeeds: [String]
    /// Invented for a sample parish.
    let isSample: Bool

    /// "tel:" for a phone number, keeping only its digits and a leading +.
    static func telURL(_ phone: String?) -> URL? {
        guard let phone else { return nil }
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        guard !digits.isEmpty else { return nil }
        return URL(string: "tel:" + digits)
    }

    var callURL: URL? { Self.telURL(phone) }
    var emergencyCallURL: URL? { Self.telURL(emergencyPhone ?? phone) }

    /// Whether "Someone gravely ill? Call the parish" may be offered: only
    /// for a real parish with a number to call. A sample parish's numbers
    /// reach no one, and in an emergency that would cost time.
    var offersUrgentCall: Bool { !isSample && emergencyCallURL != nil }

    var emailURL: URL? {
        guard let email, !email.isEmpty else { return nil }
        return URL(string: "mailto:" + email)
    }

    /// Directions in Apple Maps, by coordinate where known.
    func directionsURL(name: String) -> URL? {
        var components = URLComponents(string: "https://maps.apple.com/")
        if let latitude, let longitude {
            components?.queryItems = [
                URLQueryItem(name: "daddr", value: "\(latitude),\(longitude)"),
                URLQueryItem(name: "q", value: name)
            ]
        } else if let address, !address.isEmpty {
            components?.queryItems = [URLQueryItem(name: "daddr", value: address)]
        } else {
            return nil
        }
        return components?.url
    }

    /// The office for a parish: invented details for a sample parish, the
    /// listing's own for any other.
    static func office(for parish: ParishReference) -> ParishOffice {
        if let sample = samples[parish.id] { return sample }
        return ParishOffice(
            phone: parish.phoneNumber,
            email: nil,
            address: parish.address,
            website: parish.website,
            latitude: parish.latitude,
            longitude: parish.longitude,
            officeHours: nil,
            emergencyPhone: nil,
            holyDayMasses: [],
            pantryNeeds: [],
            isSample: false
        )
    }

    /// Sample offices. Phone numbers use the 555-01xx range set aside for
    /// fiction, and emails the reserved .example domain, so nothing reaches
    /// a real person.
    static let samples: [UUID: ParishOffice] = [
        SampleContent.saintBrigidID: ParishOffice(
            phone: "(555) 010-0142",
            email: "office@stbrigid.example",
            address: "100 Kildare Way, Riverbend, FL",
            website: nil, latitude: nil, longitude: nil,
            officeHours: "Monday – Friday, 9 AM – 4 PM",
            // No emergency line, even a made-up one: the urgent call is never
            // offered for a sample parish (`offersUrgentCall`).
            emergencyPhone: nil,
            holyDayMasses: ["Vigil the evening before, 5:30 PM", "On the day, 7:30 AM, 12:10 PM, and 7:00 PM"],
            pantryNeeds: [
                "Canned tuna or chicken",
                "Peanut butter",
                "Rice, in 2 lb bags",
                "Diapers, sizes 4 to 6",
                "Toothpaste, soap, and shampoo"
            ],
            isSample: true
        ),
        SampleContent.holyRedeemerID: ParishOffice(
            phone: "(555) 010-0237",
            email: "office@holyredeemer.example",
            address: "12 Chapel Road, Marchfield, FL",
            website: nil, latitude: nil, longitude: nil,
            officeHours: "Tuesday – Friday, 10 AM – 3 PM",
            emergencyPhone: nil,
            holyDayMasses: ["On the day, 8:00 AM and 6:30 PM"],
            pantryNeeds: ["Cereal", "Canned vegetables"],
            isSample: true
        ),
        SampleContent.saintMonicaID: ParishOffice(
            phone: "(555) 010-0318",
            email: nil,
            address: "45 Harbor Street, Eastport, FL",
            website: nil, latitude: nil, longitude: nil,
            officeHours: nil,
            emergencyPhone: nil,
            holyDayMasses: [],
            pantryNeeds: [],
            isSample: true
        )
    ]
}
