//
//  GivingPlan.swift
//  Andemos
//
//  A private giving plan: what the reader means to give and where, the
//  Church's own collections and when they fall, a Lenten almsgiving plan,
//  quiet reminders, and a private record of gifts made elsewhere for tax
//  receipts.
//
//  Everything is kept on this device (and in its backup) and never sent to
//  Andemos. Nothing here moves money, compares one
//  reader with another, or counts anything toward a score (Charter,
//  Principle 3: charity is not a competition). The record can be exported
//  as CSV and deleted at any time.
//

import Foundation
import UserNotifications

// MARK: - The plan

nonisolated struct GivingPlan: Codable, Equatable, Sendable {
    enum Basis: String, Codable, CaseIterable, Identifiable, Sendable {
        /// A share of income, as with a tithe.
        case percent
        /// A set amount.
        case amount
        var id: String { rawValue }
    }

    enum Period: String, Codable, CaseIterable, Identifiable, Sendable {
        case week, month, year
        var id: String { rawValue }

        var periodsPerYear: Int64 {
            switch self {
            case .week: 52
            case .month: 12
            case .year: 1
            }
        }

        var title: String {
            switch self {
            case .week: String(localized: "A week")
            case .month: String(localized: "A month")
            case .year: String(localized: "A year")
            }
        }
    }

    var basis: Basis = .percent
    /// Hundredths of a percent: 500 is 5%.
    var percentBasisPoints: Int = 500
    /// Income for one period, used only for a percentage. Never leaves the device.
    var incomeCents: Int64 = 0
    /// The set amount for one period.
    var amountCents: Int64 = 0
    var period: Period = .month
    var currencyCode: String = "USD"
    /// Where the reader means to give, in their order. See `GivingDestinations`.
    var destinationIDs: [String] = []
    /// Lenten alms set aside each day of Lent.
    var lentenDailyCents: Int64 = 0

    static let empty = GivingPlan()

    /// The amount for one period, rounded to the nearest cent.
    var amountPerPeriodCents: Int64 {
        switch basis {
        case .amount:
            return max(0, amountCents)
        case .percent:
            let income = max(0, incomeCents)
            let points = Int64(max(0, percentBasisPoints))
            return (income * points + 5_000) / 10_000
        }
    }

    var annualCents: Int64 { amountPerPeriodCents * period.periodsPerYear }

    /// The period's amount shared evenly among the destinations. Any cents
    /// left over go to the first ones, so the shares always add up exactly.
    func split() -> [(destinationID: String, cents: Int64)] {
        guard !destinationIDs.isEmpty else { return [] }
        let count = Int64(destinationIDs.count)
        let total = amountPerPeriodCents
        let share = total / count
        let remainder = total % count
        return destinationIDs.enumerated().map { index, id in
            (id, share + (Int64(index) < remainder ? 1 : 0))
        }
    }

    /// The whole of Lent's alms: the daily amount for each of its forty days.
    var lentenTotalCents: Int64 { max(0, lentenDailyCents) * Int64(LentenAlms.fortyDays) }
}

// MARK: - Where to give

/// The Church's national collections in the United States, with their
/// national dates. Dioceses may move them, so the views say to check.
nonisolated struct ChurchCollection: Identifiable, Hashable, Sendable {
    enum Rule: String, Sendable {
        /// The Fourth Sunday of Lent.
        case laetareSunday
        /// The Sunday nearest 29 June.
        case sundayNearestPeterAndPaul
        /// The next-to-last Sunday of October.
        case nextToLastSundayOfOctober
        /// The 33rd Sunday in Ordinary Time, the Sunday before Christ the King.
        case thirtyThirdSundayInOrdinaryTime
    }

    let id: String
    let name: String
    let summary: String
    let rule: Rule
    let ruleDescription: String
    let url: URL

    /// The national date in a civil year.
    func date(in year: Int, calendar: Calendar = .liturgical) -> Date? {
        switch rule {
        case .laetareSunday:
            return LiturgicalYear(civilYear: year, calendar: calendar)?.laetareSunday
        case .sundayNearestPeterAndPaul:
            guard let june29 = calendar.date(from: DateComponents(year: year, month: 6, day: 29)),
                  let before = calendar.previousOrSame(weekday: .sunday, onOrBefore: june29),
                  let after = calendar.nextOrSame(weekday: .sunday, onOrAfter: june29)
            else { return nil }
            let back = calendar.dateComponents([.day], from: before, to: june29).day ?? 0
            let ahead = calendar.dateComponents([.day], from: june29, to: after).day ?? 0
            return back <= ahead ? before : after
        case .nextToLastSundayOfOctober:
            guard let october31 = calendar.date(from: DateComponents(year: year, month: 10, day: 31)),
                  let last = calendar.previousOrSame(weekday: .sunday, onOrBefore: october31)
            else { return nil }
            return calendar.date(byAdding: .day, value: -7, to: last)
        case .thirtyThirdSundayInOrdinaryTime:
            return LiturgicalYear(civilYear: year, calendar: calendar)
                .flatMap { calendar.date(byAdding: .day, value: -7, to: $0.christTheKing) }
        }
    }

    /// The next national date on or after a day.
    func nextDate(from start: Date, calendar: Calendar = .liturgical) -> Date? {
        let today = calendar.startOfDay(for: start)
        let year = calendar.component(.year, from: today)
        return [year, year + 1].compactMap { date(in: $0, calendar: calendar) }.first { $0 >= today }
    }
}

nonisolated enum GivingDestinations {
    static let parishOffertory = "parish.offertory"
    static let diocesanAppeal = "diocese.appeal"

    /// The four collections the plan offers, in the order of the year.
    static let collections: [ChurchCollection] = [
        ChurchCollection(
            id: "collection.crs",
            name: "Catholic Relief Services Collection",
            summary: "Relief and development abroad, help for refugees and immigrants, and the Holy Father’s relief fund.",
            rule: .laetareSunday,
            ruleDescription: "The Fourth Sunday of Lent",
            url: ParishSourceLink.url("https://www.usccb.org/national-collection/catholic-relief-services-collection/who-we-are")
        ),
        ChurchCollection(
            id: "collection.peterspence",
            name: "Peter’s Pence",
            summary: "Supports the Pope’s mission and his works of charity for people in need around the world.",
            rule: .sundayNearestPeterAndPaul,
            ruleDescription: "The Sunday nearest Saints Peter and Paul, June 29",
            url: ParishSourceLink.url("https://www.usccb.org/national-collection/peters-pence")
        ),
        ChurchCollection(
            id: "collection.worldmission",
            name: "World Mission Sunday",
            summary: "For the Society for the Propagation of the Faith, which supports more than a thousand mission dioceses.",
            rule: .nextToLastSundayOfOctober,
            ruleDescription: "The next-to-last Sunday of October",
            url: ParishSourceLink.url("https://www.missio.org")
        ),
        ChurchCollection(
            id: "collection.cchd",
            name: "Catholic Campaign for Human Development",
            summary: "The U.S. bishops’ work against poverty at home; a quarter of each diocese’s collection stays local.",
            rule: .thirtyThirdSundayInOrdinaryTime,
            ruleDescription: "The 33rd Sunday in Ordinary Time, the World Day of the Poor",
            url: ParishSourceLink.url("https://www.usccb.org/committees/catholic-campaign-human-development")
        )
    ]

    /// The USCCB's own schedule of national collection dates.
    static let scheduleSource = ParishSourceLink(
        title: "USCCB — National collection dates 2027–2029",
        url: ParishSourceLink.url("https://www.usccb.org/resources/2027_2028_2029collxndates-FINAL.pdf")
    )

    /// Every place the plan can name, with a title for each.
    static func title(for id: String) -> String {
        if id == parishOffertory { return String(localized: "Parish offertory") }
        if id == diocesanAppeal { return String(localized: "Diocesan appeal") }
        if let collection = collections.first(where: { $0.id == id }) { return collection.name }
        if let organization = OrganizationDirectory.all.first(where: { $0.id == id }) { return organization.name }
        return id
    }

    static func symbol(for id: String) -> String {
        switch id {
        case parishOffertory: "building.columns"
        case diocesanAppeal: "building.2"
        default: collections.contains { $0.id == id } ? "basket" : "heart"
        }
    }

    /// The charities the plan offers: those in Andemos's directory that take gifts.
    static var charities: [CatholicOrganization] {
        OrganizationDirectory.organizations(in: .charity).filter { $0.engagement.contains(.give) }
    }

    static var allIDs: [String] {
        [parishOffertory] + collections.map(\.id) + [diocesanAppeal] + charities.map(\.id)
    }
}

// MARK: - Teaching

nonisolated enum GivingTeaching {
    /// "To Be a Christian Steward", the USCCB's summary of its pastoral
    /// letter "Stewardship: A Disciple's Response" (1992).
    static let stewardship = ParishSourceLink(
        title: "USCCB — Stewardship: A Disciple’s Response",
        url: ParishSourceLink.url("https://www.usccb.org/committees/evangelization-catechesis/stewardship")
    )

    static let citation = "CCC 2043 · CCC 2443–2449 · Matthew 6:3–4 · Mark 12:41–44"
}

// MARK: - Lent

nonisolated enum LentenAlms {
    /// The forty days of Lent: Ash Wednesday to Holy Saturday, without the
    /// six Sundays.
    static let fortyDays = 40

    /// The days of almsgiving in Lent, counted from the calendar.
    static func days(in year: Int, calendar: Calendar = .liturgical) -> [Date] {
        guard let liturgical = LiturgicalYear(civilYear: year, calendar: calendar) else { return [] }
        var days: [Date] = []
        var day = liturgical.ashWednesday
        while day <= liturgical.holySaturday {
            if calendar.component(.weekday, from: day) != 1 { days.append(day) }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return days
    }

    static let riceBowl = ParishSourceLink(
        title: "CRS Rice Bowl",
        url: ParishSourceLink.url("https://www.crsricebowl.org")
    )
}

// MARK: - Gifts made elsewhere

/// A gift the reader made outside Andemos — the parish envelope, a charity's own
/// site — written down so receipts are easy to match at tax time.
nonisolated struct GiftRecord: Identifiable, Codable, Equatable, Sendable {
    var id = UUID()
    var date: Date
    var recipient: String
    var amountCents: Int64
    var currencyCode: String = "USD"
    var note: String = ""
    /// Whether the recipient has sent a receipt.
    var hasReceipt: Bool = false
}

nonisolated enum GiftRecordCSV {
    static let header = "Date,Recipient,Amount,Currency,Receipt,Note"

    /// The records as CSV, oldest first, one gift a line.
    static func csv(_ records: [GiftRecord], calendar: Calendar = .liturgical) -> String {
        let lines = records.sorted { $0.date < $1.date }.map { record in
            [
                isoDay(record.date, calendar: calendar),
                field(record.recipient),
                amount(record.amountCents, currencyCode: record.currencyCode),
                field(record.currencyCode),
                record.hasReceipt ? "Yes" : "No",
                field(record.note)
            ].joined(separator: ",")
        }
        return ([header] + lines).joined(separator: "\n") + "\n"
    }

    /// Quotes a field that holds a comma, quote, or line break, and keeps a
    /// spreadsheet from reading a leading =, +, -, or @ as a formula.
    static func field(_ text: String) -> String {
        var value = text
        if let first = value.first, "=+-@".contains(first) {
            value = "'" + value
        }
        if value.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" || $0 == "\r" }) {
            value = "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return value
    }

    /// "25.00" — plain digits a spreadsheet reads as a number.
    static func amount(_ cents: Int64, currencyCode: String) -> String {
        let digits = MoneyFormatter.fractionDigits(for: currencyCode)
        guard digits > 0 else { return String(cents) }
        var divisor: Int64 = 1
        for _ in 0..<digits { divisor *= 10 }
        let sign = cents < 0 ? "-" : ""
        let whole = abs(cents) / divisor
        let fraction = String(abs(cents) % divisor)
        return sign + String(whole) + "." + String(repeating: "0", count: max(0, digits - fraction.count)) + fraction
    }

    static func isoDay(_ date: Date, calendar: Calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}

// MARK: - Reminders

/// A quiet reminder to give, set like a reminder: a time, and the days of the
/// week or the day of the month it repeats. Passive — never a sound, never
/// through a Focus, never a nudge about a missed week.
nonisolated struct GivingReminder: Identifiable, Codable, Equatable, Sendable {
    enum Repeat: String, Codable, CaseIterable, Identifiable, Sendable {
        case weekly, monthly
        var id: String { rawValue }
    }

    var id = UUID()
    var note: String = ""
    /// Minutes after midnight.
    var minutes: Int
    var repeats: Repeat = .weekly
    /// 1 = Sunday … 7 = Saturday, for a weekly reminder.
    var weekdays: Set<Int> = [1]
    /// 1…28, for a monthly reminder, so it falls in every month.
    var dayOfMonth: Int = 1
    var isOn = true

    var title: String {
        let note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return note.isEmpty ? String(localized: "Set aside your gift") : note
    }
}

// MARK: - Storage

/// The plan, the record, and the reminders, on this device. Listed in
/// `PersonalData`, so they are exported and deleted with everything else.
nonisolated enum GivingStore {
    static let planKey = "giving.plan"
    static let recordsKey = "giving.records"
    static let remindersKey = "giving.reminders"
    static let reminderPrefix = "givingReminder."

    static func plan(in defaults: UserDefaults = .standard) -> GivingPlan {
        decode(GivingPlan.self, planKey, in: defaults) ?? .empty
    }

    static func save(_ plan: GivingPlan, in defaults: UserDefaults = .standard) {
        encode(plan, planKey, in: defaults)
    }

    static func records(in defaults: UserDefaults = .standard) -> [GiftRecord] {
        (decode([GiftRecord].self, recordsKey, in: defaults) ?? []).sorted { $0.date > $1.date }
    }

    static func save(_ records: [GiftRecord], in defaults: UserDefaults = .standard) {
        encode(records, recordsKey, in: defaults)
    }

    static func reminders(in defaults: UserDefaults = .standard) -> [GivingReminder] {
        (decode([GivingReminder].self, remindersKey, in: defaults) ?? []).sorted { $0.minutes < $1.minutes }
    }

    static func save(_ reminders: [GivingReminder], in defaults: UserDefaults = .standard) {
        encode(reminders, remindersKey, in: defaults)
    }

    /// Forgets the plan, the record, and the reminders.
    static func deleteAll(in defaults: UserDefaults = .standard) {
        for key in [planKey, recordsKey, remindersKey] { defaults.removeObject(forKey: key) }
    }

    /// The notification requests for the reminders that are on.
    static func requests(for reminders: [GivingReminder]) -> [UNNotificationRequest] {
        reminders.filter(\.isOn).flatMap { reminder -> [UNNotificationRequest] in
            let content = UNMutableNotificationContent()
            content.title = reminder.title
            content.body = String(localized: "“God loves a cheerful giver.” — 2 Corinthians 9:7")
            content.interruptionLevel = .passive
            let hour = reminder.minutes / 60
            let minute = reminder.minutes % 60
            switch reminder.repeats {
            case .monthly:
                let day = min(max(reminder.dayOfMonth, 1), 28)
                let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(day: day, hour: hour, minute: minute), repeats: true)
                return [UNNotificationRequest(identifier: reminderPrefix + reminder.id.uuidString, content: content, trigger: trigger)]
            case .weekly:
                return reminder.weekdays.sorted().map { weekday in
                    let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: hour, minute: minute, weekday: weekday), repeats: true)
                    return UNNotificationRequest(identifier: reminderPrefix + "\(reminder.id.uuidString).\(weekday)", content: content, trigger: trigger)
                }
            }
        }
    }

    /// Replaces every pending giving reminder. Returns false when the reader
    /// has declined notifications.
    @discardableResult
    static func reschedule(defaults: UserDefaults = .standard) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        center.removePendingNotificationRequests(
            withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(reminderPrefix) })
        let requests = requests(for: reminders(in: defaults))
        guard !requests.isEmpty else { return true }
        let granted = (try? await center.requestAuthorization(options: [.alert])) ?? false
        guard granted else { return false }
        for request in requests { try? await center.add(request) }
        return true
    }

    private static func decode<T: Decodable>(_ type: T.Type, _ key: String, in defaults: UserDefaults) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private static func encode<T: Encodable>(_ value: T, _ key: String, in defaults: UserDefaults) {
        if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
    }
}
