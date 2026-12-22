//
//  Devotions.swift
//  Andemos
//
//  The Church's grouped prayers — chaplets, novenas, and the Way of the Cross —
//  written out in full, step by step, and the calendar that says which of them
//  belong to today: the novena under way, the O Antiphon of the evening, the
//  week of the Advent wreath, the Marian antiphon of the season, and the
//  month's devotion.
//
//  Novenas start on their own from the date of their feast, computed from the
//  same liturgical calendar as the rest of Andemos, so the Novena to the Holy
//  Spirit always ends on the eve of Pentecost and the Divine Mercy Novena
//  always begins on Good Friday. A missed day is never a failure: the novena
//  simply continues, and any day may be prayed at any time.
//

import Foundation

// MARK: - Model

/// One step of a guided devotion: a heading, the words to pray, and — for a
/// prayer said on several beads — how many times to say it.
nonisolated struct DevotionStep: Hashable, Sendable {
    let title: String
    let paragraphs: [String]
    /// The number of beads to count while praying this step; 1 for none.
    var count: Int = 1
}

nonisolated enum DevotionKind: String, CaseIterable, Sendable {
    case chaplet, novena, way

    var title: String {
        switch self {
        case .chaplet: String(localized: "Chaplets")
        case .novena: String(localized: "Novenas")
        case .way: String(localized: "The Way of the Cross")
        }
    }
}

/// A movable or fixed day a novena is made towards.
nonisolated enum NovenaAnchor: Hashable, Sendable {
    /// Begins on a fixed date each year.
    case fixed(month: Int, day: Int)
    /// Begins a number of days from Easter Sunday (Good Friday is −2).
    case fromEaster(days: Int)
}

nonisolated struct Devotion: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let kind: DevotionKind
    let symbolName: String
    let introduction: String
    /// Where the devotion comes from, for the reader who wants to look.
    let citation: String?
    /// The edition the words are copied from.
    let source: String
    /// The prayers said every time — or every day, for a novena.
    let steps: [DevotionStep]
    /// For a novena: the first day, and how many days it runs.
    var anchor: NovenaAnchor? = nil
    var length: Int = 9
    /// For a novena whose days differ: what is added on each day, in order.
    var days: [DevotionStep] = []
    /// A page to open for text Andemos does not reproduce.
    var linkTitle: String? = nil
    var linkURLString: String? = nil

    var linkURL: URL? { linkURLString.flatMap(URL.init(string:)) }

    /// The steps to pray on one day of a novena (1-based), or every time.
    func steps(forDay day: Int?) -> [DevotionStep] {
        guard kind == .novena, let day else { return steps }
        let heading = String(localized: "Day \(day) of \(length)")
        let today: DevotionStep
        if days.indices.contains(day - 1) {
            let own = days[day - 1]
            today = DevotionStep(title: heading, paragraphs: [own.title] + own.paragraphs, count: own.count)
        } else {
            today = DevotionStep(title: heading, paragraphs: [
                String(localized: "Make the Sign of the Cross, and bring your intention before God. Then pray the novena prayers.")
            ])
        }
        return [today] + steps
    }
}

// MARK: - Library

nonisolated enum DevotionLibrary {
    static let all: [Devotion] = chaplets + [stationsOfTheCross] + novenas

    static func devotion(id: String) -> Devotion? { all.first { $0.id == id } }

    static func devotions(of kind: DevotionKind) -> [Devotion] { all.filter { $0.kind == kind } }

    // Shared words, from the prayer library, so every devotion prays the
    // same texts as the Rosary.
    static func text(_ id: String) -> String { PrayerLibrary.prayer(id: id)?.text ?? "" }
    static var signOfTheCross: String { text("prayer.sign-of-the-cross") }
    static var ourFather: String { text("prayer.our-father") }
    static var hailMary: String { text("prayer.hail-mary") }
    static var gloryBe: String { text("prayer.glory-be") }
    static var creed: String { text("prayer.apostles-creed") }

    static func step(_ title: String, _ paragraphs: String..., count: Int = 1) -> DevotionStep {
        DevotionStep(title: title, paragraphs: paragraphs, count: count)
    }

    static func ourFatherStep(_ title: String = String(localized: "Our Father"), times: Int = 1) -> DevotionStep {
        DevotionStep(title: title, paragraphs: [ourFather], count: times)
    }

    static func hailMaryStep(_ title: String = String(localized: "Hail Mary"), times: Int = 1) -> DevotionStep {
        DevotionStep(title: title, paragraphs: [hailMary], count: times)
    }

    static func gloryBeStep(_ title: String = String(localized: "Glory Be"), times: Int = 1) -> DevotionStep {
        DevotionStep(title: title, paragraphs: [gloryBe], count: times)
    }

    static let deusInAdjutorium = "V. O God, come to my assistance.\nR. O Lord, make haste to help me."
}

// MARK: - The Church's year of prayer

/// One of the seven great antiphons of December 17–23.
nonisolated enum OAntiphon: Int, CaseIterable, Identifiable, Sendable {
    case sapientia = 17, adonai, radix, clavis, oriens, rex, emmanuel

    var id: Int { rawValue }

    var dateTitle: String {
        let date = Calendar.liturgical.date(from: DateComponents(year: 2026, month: 12, day: rawValue)) ?? .now
        return date.formatted(.dateTime.month(.wide).day())
    }

    var title: String {
        switch self {
        case .sapientia: "O Sapientia — O Wisdom"
        case .adonai: "O Adonai — O Lord"
        case .radix: "O Radix Jesse — O Root of Jesse"
        case .clavis: "O Clavis David — O Key of David"
        case .oriens: "O Oriens — O Dayspring"
        case .rex: "O Rex Gentium — O King of Nations"
        case .emmanuel: "O Emmanuel"
        }
    }

    var latin: String {
        switch self {
        case .sapientia: "O Sapientia, quae ex ore Altissimi prodiisti, attingens a fine usque ad finem, fortiter suaviterque disponens omnia: veni ad docendum nos viam prudentiae."
        case .adonai: "O Adonai, et dux domus Israel, qui Moysi in igne flammae rubi apparuisti, et ei in Sina legem dedisti: veni ad redimendum nos in brachio extenso."
        case .radix: "O Radix Jesse, qui stas in signum populorum, super quem continebunt reges os suum, quem gentes deprecabuntur: veni ad liberandum nos, jam noli tardare."
        case .clavis: "O Clavis David, et sceptrum domus Israel; qui aperis, et nemo claudit; claudis, et nemo aperit: veni, et educ vinctum de domo carceris, sedentem in tenebris, et umbra mortis."
        case .oriens: "O Oriens, splendor lucis aeternae, et sol justitiae: veni, et illumina sedentes in tenebris, et umbra mortis."
        case .rex: "O Rex gentium, et desideratus earum, lapisque angularis, qui facis utraque unum: veni, et salva hominem, quem de limo formasti."
        case .emmanuel: "O Emmanuel, Rex et legifer noster, exspectatio gentium, et Salvator earum: veni ad salvandum nos, Domine Deus noster."
        }
    }

    /// Guéranger's English (1870), word for word.
    var english: String {
        switch self {
        case .sapientia: "O Wisdom, that proceedest from the mouth of the Most High, reaching from end to end, disposing all things with strength and sweetness! come and teach us the way of prudence."
        case .adonai: "O Adonai, and leader of the house of Israel, who appearedst to Moses in the fire of the flaming bush, and gavest him the law on Sinai; come and redeem us by thy outstretched arm."
        case .radix: "O Root of Jesse, who standest as the standard of the people; before whom Kings shall not open their lips; to whom the nations shall pray: come and deliver us; tarry now no more."
        case .clavis: "O Key of David, and Sceptre of the house of Israel! who openest, and no man shutteth: who shuttest, and no man openeth; come and lead the captive from prison, sitting in darkness and in the shadow of death."
        case .oriens: "O Orient! splendour of eternal light, and Sun of Justice! come and enlighten them that sit in darkness, and in the shadow of death."
        case .rex: "O King of nations, and their Desired One, and the Corner-Stone that makest both one; come and save man whom thou formedst out of slime."
        case .emmanuel: "O Emmanuel, our King and Lawgiver, the Expectation and Saviour of the nations! come and save us, O Lord our God!"
        }
    }

    /// Where the prophets speak of him by this name.
    var scripture: String {
        switch self {
        case .sapientia: "Ecclesiasticus 24:5 · Wisdom 8:1 · Isaiah 11:2"
        case .adonai: "Exodus 3:2 · Exodus 20 · Isaiah 33:22"
        case .radix: "Isaiah 11:1, 11:10 · Isaiah 52:15"
        case .clavis: "Isaiah 22:22 · Isaiah 42:7 · Isaiah 9:2"
        case .oriens: "Zacharias 6:12 · Malachias 4:2 · Isaiah 9:2 · Luke 1:78–79"
        case .rex: "Aggeus 2:8 · Isaiah 28:16 · Ephesians 2:14, 20"
        case .emmanuel: "Isaiah 7:14 · Isaiah 33:22"
        }
    }

    /// The antiphon sung at Vespers on a date, December 17–23.
    static func of(_ date: Date, calendar: Calendar = .liturgical) -> OAntiphon? {
        let parts = calendar.dateComponents([.month, .day], from: date)
        guard parts.month == 12, let day = parts.day else { return nil }
        return OAntiphon(rawValue: day)
    }

    static let note = "Read backwards — Emmanuel, Rex, Oriens, Clavis, Radix, Adonai, Sapientia — their first letters spell ERO CRAS: “Tomorrow I will be there.”"
}

/// The month's traditional devotion, and a short prayer for it.
nonisolated struct MonthDedication: Identifiable, Hashable, Sendable {
    let month: Int
    let title: String
    let aspiration: String
    /// A longer prayer in the library for the month, if there is one.
    let prayerID: String?

    var id: Int { month }

    var monthName: String {
        let date = Calendar.liturgical.date(from: DateComponents(year: 2026, month: month, day: 1)) ?? .now
        return date.formatted(.dateTime.month(.wide))
    }

    static let all: [MonthDedication] = [
        MonthDedication(month: 1, title: "The Holy Name of Jesus", aspiration: "Praised be Jesus Christ. — For evermore.", prayerID: "prayer.divine-praises"),
        MonthDedication(month: 2, title: "The Holy Family", aspiration: "Jesus, Mary, and Joseph, I give you my heart and my soul.", prayerID: nil),
        MonthDedication(month: 3, title: "St. Joseph", aspiration: "St Joseph, model and patron of those who love the Sacred Heart of Jesus, pray for us.", prayerID: "prayer.st-joseph-leo"),
        MonthDedication(month: 4, title: "The Holy Spirit", aspiration: "Come, Holy Ghost, fill the hearts of Thy faithful people, and kindle in them the fire of Thy love.", prayerID: "prayer.veni-sancte-spiritus"),
        MonthDedication(month: 5, title: "The Blessed Virgin Mary", aspiration: "Mary, our hope, have pity on us.", prayerID: "prayer.litany-loreto"),
        MonthDedication(month: 6, title: "The Sacred Heart of Jesus", aspiration: "Sacred Heart of Jesus, I trust in Thee.", prayerID: nil),
        MonthDedication(month: 7, title: "The Most Precious Blood", aspiration: "Eternal Father! I offer Thee the Precious Blood of Jesus Christ in satisfaction for my sins, and for the wants of Holy Church.", prayerID: nil),
        MonthDedication(month: 8, title: "The Immaculate Heart of Mary", aspiration: "Sweet Heart of Mary, be my salvation.", prayerID: "prayer.memorare"),
        MonthDedication(month: 9, title: "Our Lady of Sorrows", aspiration: "Mary sorrowing, Mother of all Christians, pray for us.", prayerID: "prayer.stabat-mater"),
        MonthDedication(month: 10, title: "The Holy Rosary", aspiration: "Queen of the most holy Rosary, pray for us.", prayerID: "prayer.queen-of-the-rosary"),
        MonthDedication(month: 11, title: "The Holy Souls", aspiration: "Eternal rest give unto them, O Lord, and let perpetual light shine upon them.", prayerID: "prayer.holy-souls"),
        MonthDedication(month: 12, title: "The Immaculate Conception", aspiration: "O Mary, conceived without sin, pray for us who have recourse to thee.", prayerID: "prayer.sub-tuum")
    ]

    static func of(_ date: Date, calendar: Calendar = .liturgical) -> MonthDedication {
        all[calendar.component(.month, from: date) - 1]
    }

    static let source = "Aspirations: \(PrayerLibrary.Edition.raccolta)"
}

/// Something the Church prays today, shown on Home and in Prayer.
nonisolated struct TodayDevotion: Identifiable, Hashable, Sendable {
    enum Destination: Hashable, Sendable {
        case devotion(Devotion, day: Int?)
        case prayer(Prayer)
        case oAntiphon(OAntiphon)
        case month(MonthDedication)
        case weekday(WeekdayDedication)
    }

    let id: String
    let eyebrow: String
    let title: String
    let detail: String
    let symbolName: String
    let destination: Destination
}

nonisolated enum DevotionCalendar {

    /// A novena's days in the year it falls, or nil if a date can't be built.
    static func window(of devotion: Devotion, civilYear: Int, options: LiturgicalCalendarOptions, calendar: Calendar = .liturgical) -> ClosedRange<Date>? {
        guard let anchor = devotion.anchor else { return nil }
        let start: Date?
        switch anchor {
        case .fixed(let month, let day):
            start = calendar.date(from: DateComponents(year: civilYear, month: month, day: day))
        case .fromEaster(let days):
            start = Computus.easter(year: civilYear, in: calendar).flatMap {
                calendar.date(byAdding: .day, value: days, to: $0)
            }
        }
        guard let start, let end = calendar.date(byAdding: .day, value: devotion.length - 1, to: start) else { return nil }
        return start...end
    }

    /// The day of a novena on a date (1-based), if it is being prayed then.
    static func novenaDay(of devotion: Devotion, on date: Date, options: LiturgicalCalendarOptions, calendar: Calendar = .liturgical) -> Int? {
        let day = calendar.startOfDay(for: date)
        let year = calendar.component(.year, from: day)
        for civilYear in [year - 1, year] {
            if let window = window(of: devotion, civilYear: civilYear, options: options, calendar: calendar), window.contains(day) {
                return (calendar.dateComponents([.day], from: window.lowerBound, to: day).day ?? 0) + 1
            }
        }
        return nil
    }

    /// Novenas under way on a date, with their day.
    static func novenasUnderWay(on date: Date, options: LiturgicalCalendarOptions) -> [(devotion: Devotion, day: Int)] {
        DevotionLibrary.novenas.compactMap { novena in
            novenaDay(of: novena, on: date, options: options).map { (novena, $0) }
        }
    }

    /// Novenas still to begin, soonest first.
    static func upcomingNovenas(after date: Date, options: LiturgicalCalendarOptions, calendar: Calendar = .liturgical) -> [(devotion: Devotion, start: Date)] {
        let today = calendar.startOfDay(for: date)
        let year = calendar.component(.year, from: today)
        return DevotionLibrary.novenas.compactMap { novena -> (Devotion, Date)? in
            let starts = [year, year + 1].compactMap { window(of: novena, civilYear: $0, options: options, calendar: calendar)?.lowerBound }
            return starts.first { $0 > today }.map { (novena, $0) }
        }
        .sorted { $0.1 < $1.1 }
    }

    /// The Marian antiphon the Church sings at the close of the day.
    static func marianAntiphon(on date: Date, options: LiturgicalCalendarOptions, calendar: Calendar = .liturgical) -> Prayer? {
        let day = calendar.startOfDay(for: date)
        let civilYear = calendar.component(.year, from: day)
        guard let year = LiturgicalYear(civilYear: civilYear, options: options, calendar: calendar),
              let purification = calendar.date(from: DateComponents(year: civilYear, month: 2, day: 2)) else { return nil }
        let id: String
        if day >= year.adventStart || day <= purification {
            id = "prayer.alma-redemptoris"
        } else if day < year.easter {
            id = "prayer.ave-regina-caelorum"
        } else if day <= year.pentecost {
            id = "prayer.regina-caeli"
        } else {
            id = "prayer.hail-holy-queen"
        }
        return PrayerLibrary.prayer(id: id)
    }

    /// The week of Advent (1–4) on a date before Christmas, if any.
    static func adventWeek(on date: Date, options: LiturgicalCalendarOptions, calendar: Calendar = .liturgical) -> Int? {
        let day = calendar.startOfDay(for: date)
        guard let year = LiturgicalYear(civilYear: calendar.component(.year, from: day), options: options, calendar: calendar),
              day >= year.adventStart, day < year.christmas,
              let days = calendar.dateComponents([.day], from: year.adventStart, to: day).day else { return nil }
        return min(days / 7 + 1, 4)
    }

    /// Everything the Church prays today, most particular first.
    static func today(_ date: Date, liturgicalDay: LiturgicalDay?, options: LiturgicalCalendarOptions, calendar: Calendar = .liturgical) -> [TodayDevotion] {
        var items: [TodayDevotion] = []
        let parts = calendar.dateComponents([.month, .day, .weekday], from: date)

        if let antiphon = OAntiphon.of(date, calendar: calendar) {
            items.append(TodayDevotion(
                id: "o-antiphon", eyebrow: String(localized: "Tonight’s O Antiphon"), title: antiphon.title,
                detail: antiphon.english, symbolName: "music.note", destination: .oAntiphon(antiphon)))
        }

        // The great days of the year, then the saint of the day.
        items += feastItems(date, options: options, calendar: calendar)
        if let saint = saintItem(liturgicalDay) {
            items.append(saint)
        }

        for (novena, day) in novenasUnderWay(on: date, options: options) {
            items.append(TodayDevotion(
                id: "novena.\(novena.id)", eyebrow: String(localized: "Day \(day) of \(novena.length)"), title: novena.title,
                detail: novena.subtitle, symbolName: novena.symbolName, destination: .devotion(novena, day: day)))
        }

        if let week = adventWeek(on: date, options: options), let wreath = PrayerLibrary.prayer(id: "prayer.advent-collects") {
            items.append(TodayDevotion(
                id: "advent-wreath", eyebrow: String(localized: "The Advent wreath"),
                title: String(localized: "Light \(week) candles"),
                detail: String(localized: "This week’s prayer at the wreath, from the traditional Missal."),
                symbolName: "flame", destination: .prayer(wreath)))
        }

        // The Way of the Cross on the Fridays of Lent and on Good Friday.
        if parts.weekday == 6,
           let season = liturgicalDay?.season ?? season(on: date, options: options, calendar: calendar),
           season == .lent || season == .paschalTriduum {
            items.append(TodayDevotion(
                id: "stations", eyebrow: String(localized: "A Friday of Lent"), title: stationsOfTheCrossTitle,
                detail: String(localized: "Fourteen stations with St. Alphonsus Liguori."),
                symbolName: "cross", destination: .devotion(DevotionLibrary.stationsOfTheCross, day: nil)))
        }

        // The year's thanksgiving and its first prayer.
        if parts.month == 12, parts.day == 31, let teDeum = PrayerLibrary.prayer(id: "prayer.te-deum") {
            items.append(TodayDevotion(
                id: "te-deum", eyebrow: String(localized: "The last day of the year"), title: teDeum.title,
                detail: String(localized: "The Church’s hymn of thanksgiving for the year now ending."),
                symbolName: "sparkles", destination: .prayer(teDeum)))
        }
        if parts.month == 1, parts.day == 1, let veni = PrayerLibrary.prayer(id: "prayer.veni-creator") {
            items.append(TodayDevotion(
                id: "veni-creator", eyebrow: String(localized: "The first day of the year"), title: veni.title,
                detail: String(localized: "Begin the new year by calling on the Holy Spirit."),
                symbolName: "flame", destination: .prayer(veni)))
        }

        // The season's own prayer, unless a great day already offers it.
        if let seasonal = seasonItem(date, options: options, calendar: calendar),
           !items.contains(where: { $0.destination == seasonal.destination }) {
            items.append(seasonal)
        }

        // The day of the week's dedication — the rhythm of Ordinary Time —
        // except in the Triduum, when the Church keeps only the Passion.
        if season(on: date, options: options, calendar: calendar) != .paschalTriduum,
           let weekday = weekdayItem(date, calendar: calendar) {
            items.append(weekday)
        }

        if let antiphon = marianAntiphon(on: date, options: options, calendar: calendar) {
            items.append(TodayDevotion(
                id: "marian-antiphon", eyebrow: String(localized: "To Our Lady, at the end of the day"), title: antiphon.title,
                detail: String(localized: "The Marian antiphon for this time of the year."),
                symbolName: "moon.stars", destination: .prayer(antiphon)))
        }

        let month = MonthDedication.of(date, calendar: calendar)
        items.append(TodayDevotion(
            id: "month", eyebrow: String(localized: "The month of \(month.title)"), title: month.monthName,
            detail: month.aspiration, symbolName: "calendar", destination: .month(month)))

        return items
    }

    static let stationsOfTheCrossTitle = String(localized: "The Stations of the Cross")

    /// Customs of the Christmas novena kept around the world, December 16–24.
    static func christmasCustoms(on date: Date, calendar: Calendar = .liturgical) -> String? {
        let parts = calendar.dateComponents([.month, .day], from: date)
        guard parts.month == 12, let day = parts.day, (16...24).contains(day) else { return nil }
        return String(localized: "In the Philippines these nine days are Simbang Gabi, nine Masses before dawn in honour of Our Lady. In Mexico they are Las Posadas: each night a procession goes from door to door, as Mary and Joseph sought shelter in Bethlehem, until the pilgrims are welcomed in.")
    }
}
