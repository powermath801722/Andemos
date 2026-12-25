//
//  ParishAndGivingTests.swift
//  AndemosTests
//
//  Holy days of obligation (the USCCB's norm, Canada, the universal list),
//  sacrament requests, the private giving plan, the Church's collection
//  dates (checked against the USCCB's published schedule), the gift record's
//  CSV, and that every source is https.
//

import Foundation
import Testing
import UserNotifications
@testable import Andemos

@Suite("Holy days of obligation")
struct HolyDaysOfObligationTests {

    private let calendar = Calendar.liturgical

    private func date(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: year, month: month, day: day)))
    }

    private func day(_ kind: HolyDayOfObligation.Kind, _ year: Int, _ conference: HolyDayConference) throws -> HolyDayOfObligation {
        try #require(HolyDaysOfObligation.days(in: year, conference: conference).first { $0.kind == kind })
    }

    private let us = HolyDayConference.unitedStates(ascensionOnThursday: false)

    @Test func unitedStates2026() throws {
        #expect(try day(.maryMotherOfGod, 2026, us).isObligatory)            // Thursday
        let assumption = try day(.assumption, 2026, us)                       // Saturday
        #expect(!assumption.isObligatory && assumption.note == .abrogatedSaturday)
        let allSaints = try day(.allSaints, 2026, us)                         // Sunday
        #expect(allSaints.isObligatory && allSaints.note == .onSunday)
        #expect(try day(.immaculateConception, 2026, us).isObligatory)        // Tuesday
        #expect(try day(.christmas, 2026, us).isObligatory)                   // Friday
    }

    @Test func unitedStates2027() throws {
        #expect(try day(.maryMotherOfGod, 2027, us).isObligatory)            // Friday
        #expect(try day(.assumption, 2027, us).isObligatory)                  // Sunday
        let allSaints = try day(.allSaints, 2027, us)                         // Monday
        #expect(!allSaints.isObligatory && allSaints.note == .abrogatedMonday)
        #expect(try day(.immaculateConception, 2027, us).isObligatory)        // Wednesday
        // Christmas on a Saturday still obliges.
        let christmas = try day(.christmas, 2027, us)
        #expect(christmas.isObligatory && calendar.component(.weekday, from: christmas.date) == 7)
    }

    @Test func unitedStates2028() throws {
        let mary = try day(.maryMotherOfGod, 2028, us)                        // Saturday
        #expect(!mary.isObligatory && mary.note == .abrogatedSaturday)
        #expect(try day(.assumption, 2028, us).isObligatory)                  // Tuesday
        #expect(try day(.allSaints, 2028, us).isObligatory)                   // Wednesday
        #expect(try day(.immaculateConception, 2028, us).isObligatory)        // Friday
        // Christmas on a Monday still obliges.
        #expect(try day(.christmas, 2028, us).isObligatory)
    }

    @Test func unitedStatesListsOnlyItsSixDays() {
        for year in 2026...2028 {
            let kinds = Set(HolyDaysOfObligation.days(in: year, conference: .unitedStates(ascensionOnThursday: true)).map(\.kind))
            #expect(kinds == [.maryMotherOfGod, .ascension, .assumption, .allSaints, .immaculateConception, .christmas])
            let sundayKinds = Set(HolyDaysOfObligation.days(in: year, conference: us).map(\.kind))
            #expect(!sundayKinds.contains(.ascension))
        }
    }

    @Test func ascensionOnThursdayWhereKept() throws {
        let thursday = HolyDayConference.unitedStates(ascensionOnThursday: true)
        #expect(try day(.ascension, 2026, thursday).date == date(2026, 5, 14))
        #expect(try day(.ascension, 2027, thursday).date == date(2027, 5, 6))
        #expect(try day(.ascension, 2028, thursday).date == date(2028, 5, 25))
        #expect(try day(.ascension, 2027, thursday).isObligatory)
    }

    @Test func immaculateConceptionOnASundayMovesWithoutTheObligation() throws {
        // December 8, 2024 was the Second Sunday of Advent.
        let immaculate = try day(.immaculateConception, 2024, us)
        let monday = try date(2024, 12, 9)
        #expect(immaculate.date == monday)
        #expect(!immaculate.isObligatory && immaculate.note == .transferredWithoutObligation)
    }

    @Test func canadaKeepsChristmasAndMaryMotherOfGod() {
        for year in 2026...2028 {
            let days = HolyDaysOfObligation.days(in: year, conference: .canada)
            #expect(days.map(\.kind) == [.maryMotherOfGod, .christmas])
            // No Saturday or Monday exception in Canada: 1 January 2028 is a Saturday.
            #expect(days.allSatisfy { $0.isObligatory })
        }
    }

    @Test func universalListIsCanon1246() throws {
        #expect(HolyDaysOfObligation.universalList.count == 10)
        let days = HolyDaysOfObligation.days(in: 2027, conference: .universal(.universal))
        #expect(Set(days.map(\.kind)) == Set(HolyDayOfObligation.Kind.allCases))
        #expect(days.allSatisfy { $0.isObligatory })
        #expect(try day(.epiphany, 2027, .universal(.universal)).date == date(2027, 1, 6))
        #expect(try day(.peterAndPaul, 2027, .universal(.universal)).date == date(2027, 6, 29))
        // 19 March 2028 is a Sunday of Lent, so Saint Joseph moves to Monday.
        #expect(try day(.joseph, 2028, .universal(.universal)).date == date(2028, 3, 20))
        // Where Epiphany moves to Sunday, the day says so.
        #expect(try day(.epiphany, 2027, .universal(.unitedStatesTypical)).note == .keptOnSunday)
    }

    @Test func conferenceFollowsTheCalendar() {
        #expect(HolyDayConference.forCalendar(.unitedStates, options: .unitedStatesTypical) == .unitedStates(ascensionOnThursday: false))
        #expect(HolyDayConference.forCalendar(.unitedStates, options: .universal) == .unitedStates(ascensionOnThursday: true))
        #expect(HolyDayConference.forCalendar(NationalCalendar.calendar(id: "CA"), options: .universal) == .canada)
        let mexico = NationalCalendar.calendar(id: "MX")
        #expect(!HolyDayConference.forCalendar(mexico, options: mexico.options).isConferenceSpecific)
    }

    @Test func upcomingCrossesTheYear() throws {
        let upcoming = HolyDaysOfObligation.upcoming(from: try date(2026, 12, 20), conference: us, count: 2)
        #expect(upcoming.map(\.kind) == [.christmas, .maryMotherOfGod])
        let newYear = try date(2027, 1, 1)
        #expect(upcoming.last?.date == newYear)
    }
}

@Suite("Sacrament requests")
struct SacramentRequestTests {

    @Test func everyPathIsComplete() {
        #expect(Set(SacramentRequests.all.map(\.kind)) == Set(SacramentRequest.Kind.allCases))
        for request in SacramentRequests.all {
            #expect(!request.title.isEmpty && !request.summary.isEmpty)
            #expect(request.citation.hasPrefix("CCC "))
            #expect(!request.whoToAsk.isEmpty && !request.timeline.isEmpty)
            #expect(!request.whatToBring.isEmpty)
            #expect(!request.goodToKnow.isEmpty)
            #expect(!request.sources.isEmpty)
        }
    }

    @Test func anointingAndBaptismCarryAnUrgentNote() {
        #expect(SacramentRequests.request(.anointing).urgentNote?.contains("local emergency number") == true)
        #expect(SacramentRequests.request(.infantBaptism).isUrgentCapable)
        #expect(!SacramentRequests.request(.marriage).isUrgentCapable)
    }

    @Test func linksToTheGuidesInLearn() {
        #expect(SacramentRequests.request(.infantBaptism).sacrament == .baptism)
        #expect(SacramentRequests.request(.anointing).sacrament == .anointingOfTheSick)
        #expect(SacramentRequests.request(.marriage).sacrament == .matrimony)
    }

    @Test func sampleParishesHaveClearlySampleContacts() throws {
        for parish in SampleContent.parishes {
            let office = ParishOffice.office(for: parish)
            #expect(office.isSample)
            let phone = try #require(office.phone)
            #expect(phone.contains("555"))
            if let email = office.email { #expect(email.hasSuffix(".example")) }
            #expect(office.callURL?.scheme == "tel")
            #expect(office.directionsURL(name: parish.name)?.scheme == "https")
        }
        #expect(ParishOffice.telURL("(555) 010-0142")?.absoluteString == "tel:5550100142")
    }

    @Test func aMapsListingInventsNothing() {
        let parish = ParishReference(
            id: UUID(), name: "Saint Anne", city: "Austin", region: "Texas",
            verification: .unverified, updatedAt: Date(), source: .appleMaps,
            phoneNumber: "+1 512 555 0100", latitude: 30.27, longitude: -97.74
        )
        let office = ParishOffice.office(for: parish)
        #expect(!office.isSample)
        #expect(office.email == nil && office.holyDayMasses.isEmpty && office.pantryNeeds.isEmpty)
        #expect(office.callURL?.absoluteString == "tel:+15125550100")
        #expect(office.directionsURL(name: parish.name)?.query?.contains("30.27") == true)
    }
}

@Suite("Giving plan")
struct GivingPlanTests {

    private func defaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "GivingPlanTests.\(UUID().uuidString)"))
    }

    @Test func percentOfIncome() {
        var plan = GivingPlan()
        plan.basis = .percent
        plan.percentBasisPoints = 1_000          // 10%
        plan.incomeCents = 412_345               // $4,123.45 a month
        plan.period = .month
        #expect(plan.amountPerPeriodCents == 41_235)   // $412.345, rounded
        #expect(plan.annualCents == 41_235 * 12)
    }

    @Test func setAmountWeekly() {
        var plan = GivingPlan()
        plan.basis = .amount
        plan.amountCents = 2_500
        plan.period = .week
        #expect(plan.amountPerPeriodCents == 2_500)
        #expect(plan.annualCents == 130_000)
    }

    @Test func splitAddsUpExactly() {
        var plan = GivingPlan()
        plan.basis = .amount
        plan.amountCents = 10_000
        plan.destinationIDs = [GivingDestinations.parishOffertory, "collection.crs", "org.crs"]
        let split = plan.split()
        #expect(split.map(\.cents) == [3_334, 3_333, 3_333])
        #expect(split.reduce(0) { $0 + $1.cents } == 10_000)
        #expect(GivingPlan().split().isEmpty)
    }

    @Test func negativeAndEmptyValuesGiveNothing() {
        var plan = GivingPlan()
        plan.incomeCents = -5_000
        #expect(plan.amountPerPeriodCents == 0)
        plan.basis = .amount
        plan.amountCents = -1
        #expect(plan.amountPerPeriodCents == 0)
    }

    @Test func lentHasFortyDays() throws {
        for year in 2026...2028 {
            #expect(LentenAlms.days(in: year).count == LentenAlms.fortyDays)
        }
        let first = try #require(LentenAlms.days(in: 2027).first)
        #expect(Calendar.liturgical.dateComponents([.month, .day], from: first) == DateComponents(month: 2, day: 10))
        var plan = GivingPlan()
        plan.lentenDailyCents = 125
        #expect(plan.lentenTotalCents == 5_000)
    }

    @Test func planRecordsAndRemindersPersist() throws {
        let defaults = try defaults()
        #expect(GivingStore.plan(in: defaults) == .empty)

        var plan = GivingPlan()
        plan.basis = .amount
        plan.amountCents = 5_000
        plan.destinationIDs = ["collection.peterspence"]
        GivingStore.save(plan, in: defaults)
        #expect(GivingStore.plan(in: defaults) == plan)

        let older = GiftRecord(date: Date(timeIntervalSince1970: 1_700_000_000), recipient: "Parish", amountCents: 2_000)
        let newer = GiftRecord(date: Date(timeIntervalSince1970: 1_800_000_000), recipient: "CRS", amountCents: 3_000)
        GivingStore.save([older, newer], in: defaults)
        #expect(GivingStore.records(in: defaults).map(\.id) == [newer.id, older.id])

        GivingStore.save([GivingReminder(minutes: 600, weekdays: [1])], in: defaults)
        #expect(GivingStore.reminders(in: defaults).count == 1)

        GivingStore.deleteAll(in: defaults)
        #expect(GivingStore.plan(in: defaults) == .empty)
        #expect(GivingStore.records(in: defaults).isEmpty)
        #expect(GivingStore.reminders(in: defaults).isEmpty)
    }

    @Test func remindersArePassiveAndOnlyWhenOn() {
        let weekly = GivingReminder(minutes: 9 * 60 + 30, weekdays: [1, 4])
        var monthly = GivingReminder(minutes: 8 * 60, repeats: .monthly, dayOfMonth: 31)
        var off = GivingReminder(minutes: 60)
        off.isOn = false
        monthly.note = "Diocesan appeal"
        let requests = GivingStore.requests(for: [weekly, monthly, off])
        #expect(requests.count == 3)
        #expect(requests.allSatisfy { $0.content.interruptionLevel == .passive })
        #expect(requests.allSatisfy { $0.identifier.hasPrefix(GivingStore.reminderPrefix) })
        // A monthly day is kept to 28, so it comes every month.
        let days = requests.compactMap { ($0.trigger as? UNCalendarNotificationTrigger)?.dateComponents.day }
        #expect(days == [28])
        #expect(requests.contains { $0.content.title == "Diocesan appeal" })
    }

    @Test func everyDestinationHasATitle() {
        for id in GivingDestinations.allIDs {
            #expect(GivingDestinations.title(for: id) != id)
        }
        #expect(GivingDestinations.charities.contains { $0.id == "org.crs" })
    }
}

@Suite("Church collections")
struct ChurchCollectionTests {

    private func components(_ id: String, _ year: Int) throws -> DateComponents {
        let collection = try #require(GivingDestinations.collections.first { $0.id == id })
        let date = try #require(collection.date(in: year))
        return Calendar.liturgical.dateComponents([.month, .day], from: date)
    }

    /// The USCCB's National Collection Dates 2027, 2028 & 2029.
    @Test func matchTheUSCCBSchedule() throws {
        #expect(try components("collection.crs", 2027) == DateComponents(month: 3, day: 7))
        #expect(try components("collection.crs", 2028) == DateComponents(month: 3, day: 26))
        #expect(try components("collection.peterspence", 2027) == DateComponents(month: 6, day: 27))
        #expect(try components("collection.peterspence", 2028) == DateComponents(month: 7, day: 2))
        #expect(try components("collection.peterspence", 2029) == DateComponents(month: 7, day: 1))
        #expect(try components("collection.worldmission", 2027) == DateComponents(month: 10, day: 24))
        #expect(try components("collection.worldmission", 2028) == DateComponents(month: 10, day: 22))
        #expect(try components("collection.cchd", 2027) == DateComponents(month: 11, day: 14))
        #expect(try components("collection.cchd", 2028) == DateComponents(month: 11, day: 19))
        #expect(try components("collection.cchd", 2029) == DateComponents(month: 11, day: 18))
    }

    @Test func nextDateIsNeverPast() throws {
        let start = try #require(Calendar.liturgical.date(from: DateComponents(year: 2026, month: 12, day: 6)))
        for collection in GivingDestinations.collections {
            let next = try #require(collection.nextDate(from: start))
            #expect(next >= Calendar.liturgical.startOfDay(for: start))
        }
    }
}

@Suite("Gift record CSV")
struct GiftRecordCSVTests {

    @Test func exportsAHeaderAndOneLinePerGift() throws {
        let calendar = Calendar.liturgical
        let first = try #require(calendar.date(from: DateComponents(year: 2026, month: 3, day: 15)))
        let second = try #require(calendar.date(from: DateComponents(year: 2026, month: 6, day: 28)))
        let records = [
            GiftRecord(date: second, recipient: "Peter’s Pence", amountCents: 2_000, hasReceipt: false),
            GiftRecord(date: first, recipient: "Saint Brigid, offertory", amountCents: 12_345, note: "Check 1042", hasReceipt: true)
        ]
        let lines = GiftRecordCSV.csv(records).split(separator: "\n").map(String.init)
        #expect(lines.count == 3)
        #expect(lines[0] == GiftRecordCSV.header)
        #expect(lines[1] == "2026-03-15,\"Saint Brigid, offertory\",123.45,USD,Yes,Check 1042")
        #expect(lines[2] == "2026-06-28,Peter’s Pence,20.00,USD,No,")
    }

    @Test func escapesQuotesAndFormulas() {
        #expect(GiftRecordCSV.field("Say \"thanks\"") == "\"Say \"\"thanks\"\"\"")
        #expect(GiftRecordCSV.field("=HYPERLINK(1)") == "'=HYPERLINK(1)")
        #expect(GiftRecordCSV.field("line\nbreak") == "\"line\nbreak\"")
        #expect(GiftRecordCSV.amount(5, currencyCode: "USD") == "0.05")
        #expect(GiftRecordCSV.amount(1_500, currencyCode: "JPY") == "1500")
    }

    @Test func anEmptyRecordIsJustTheHeader() {
        #expect(GiftRecordCSV.csv([]) == GiftRecordCSV.header + "\n")
    }
}

@Suite("Parish and giving sources")
struct ParishAndGivingSourceTests {

    @Test func everyURLIsHTTPS() {
        var urls: [URL] = HolyDaysOfObligation.sources.map(\.url)
        urls += SacramentRequests.all.flatMap { $0.sources.map(\.url) }
        urls += GivingDestinations.collections.map(\.url)
        urls += [GivingDestinations.scheduleSource.url, GivingTeaching.stewardship.url, LentenAlms.riceBowl.url]
        #expect(!urls.isEmpty)
        for url in urls {
            #expect(url.scheme == "https", "\(url)")
            #expect(url.host() != nil, "\(url)")
        }
    }

    @Test func everyWorkOfMercyHasAWayThisWeek() {
        #expect(CharityStudy.worksOfMercy.count == 14)
        for work in CharityStudy.worksOfMercy {
            #expect(CharityStudy.mercyThisWeek[work.title] != nil, "\(work.title)")
        }
    }
}
