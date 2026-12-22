//
//  PracticeRuleOfLifeTests.swift
//  AndemosTests
//
//  The Practice tab's rule of life: fasting and abstinence that know the
//  rules (canons 1249–1253, the USCCB's norms), an examination of conscience
//  for every state of life whose marks are wiped after confession, and an
//  Examen reminder at the reader's own time.
//

import Foundation
import Testing
import UserNotifications
@testable import Andemos

private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
    Calendar.liturgical.date(from: DateComponents(year: year, month: month, day: day))!
}

private let usCalendar = LiturgicalCalendar(options: .unitedStatesTypical, national: .unitedStates)

private func usDay(_ year: Int, _ month: Int, _ day: Int) -> PenanceDay {
    FastingRules.day(for: date(year, month, day), conference: .unitedStates, liturgicalCalendar: usCalendar)
}

// MARK: - Fasting and abstinence

@Suite("Fasting and abstinence")
struct FastingRulesTests {

    @Test(arguments: [
        (2026, 2, 18, 2026, 4, 3),
        (2027, 2, 10, 2027, 3, 26),
        (2028, 3, 1, 2028, 4, 14)
    ])
    func ashWednesdayAndGoodFridayAreFastAndAbstinence(
        _ ashYear: Int, _ ashMonth: Int, _ ashDay: Int,
        _ goodYear: Int, _ goodMonth: Int, _ goodDay: Int
    ) {
        let ash = usDay(ashYear, ashMonth, ashDay)
        #expect(ash.occasion == .ashWednesday)
        #expect(ash.obligation == .fastAndAbstinence)

        let good = usDay(goodYear, goodMonth, goodDay)
        #expect(good.occasion == .goodFriday)
        #expect(good.obligation == .fastAndAbstinence)

        // The day before Ash Wednesday asks nothing.
        let dayBefore = Calendar.liturgical.date(byAdding: .day, value: -1, to: date(ashYear, ashMonth, ashDay))!
        let shrove = FastingRules.day(for: dayBefore, conference: .unitedStates, liturgicalCalendar: usCalendar)
        #expect(shrove.obligation == .none)
    }

    @Test func everyFridayOfLentIsAbstinenceInTheUnitedStates() {
        // 2026: Lent's Fridays, and 2028's.
        for (month, day) in [(2, 20), (2, 27), (3, 6), (3, 13), (3, 20), (3, 27)] {
            let friday = usDay(2026, month, day)
            #expect(friday.occasion == .fridayOfLent, "2026-\(month)-\(day)")
            #expect(friday.obligation == .abstinence, "2026-\(month)-\(day)")
        }
        for (month, day) in [(3, 3), (3, 10), (3, 17), (3, 24), (3, 31), (4, 7)] {
            #expect(usDay(2028, month, day).obligation == .abstinence, "2028-\(month)-\(day)")
        }
    }

    @Test func lentWeekdaysAndHolySaturdayAskNothingRequired() {
        let weekday = usDay(2026, 3, 4)
        #expect(weekday.occasion == .weekdayOfLent)
        #expect(weekday.obligation == .none)
        #expect(!weekday.isNotable)

        let holySaturday = usDay(2027, 3, 27)
        #expect(holySaturday.occasion == .holySaturday)
        #expect(holySaturday.obligation == .none)
        #expect(holySaturday.isNotable)
    }

    @Test func fridaysOutsideLentArePenanceOfYourChoiceInTheUnitedStates() {
        for (year, month, day) in [(2026, 1, 16), (2027, 7, 16), (2028, 10, 13)] {
            let friday = usDay(year, month, day)
            #expect(friday.occasion == .friday)
            #expect(friday.obligation == .penanceOfYourChoice, "\(year)-\(month)-\(day)")
        }
        #expect(usDay(2026, 1, 15).obligation == .none)
    }

    @Test func aSolemnityOnAFridayLiftsThePenance() {
        // St. Joseph falls on a Friday of Lent in 2027 (canon 1251).
        let joseph = usDay(2027, 3, 19)
        #expect(joseph.occasion == .fridayOfLent)
        #expect(joseph.obligation == .none)
        #expect(joseph.liftingSolemnity != nil)
        #expect(joseph.isNotable)

        // Christmas 2026 and the Sacred Heart are Fridays too.
        #expect(usDay(2026, 12, 25).liftingSolemnity != nil)
        #expect(usDay(2026, 6, 12).liftingSolemnity != nil)
        #expect(usDay(2026, 6, 12).obligation == .none)
    }

    @Test func otherConferencesKeepTheirOwnFridays() {
        let friday = date(2026, 1, 16)
        let lentFriday = date(2026, 2, 27)
        func day(_ date: Date, _ conference: PenanceConference) -> PenanceObligation {
            FastingRules.day(for: date, conference: conference, liturgicalCalendar: usCalendar).obligation
        }
        #expect(day(friday, .englandAndWales) == .abstinence)
        #expect(day(friday, .canada) == .abstinenceOrOtherPenance)
        #expect(day(lentFriday, .canada) == .abstinenceOrOtherPenance)
        #expect(day(friday, .universal) == .abstinenceOrOtherPenance)
        #expect(day(date(2027, 2, 10), .universal) == .fastAndAbstinence)
    }

    @Test func conferencesFollowTheCalendar() {
        #expect(PenanceConference.forCalendar(id: "US") == .unitedStates)
        #expect(PenanceConference.forCalendar(id: "CA") == .canada)
        #expect(PenanceConference.forCalendar(id: "GB-ENG") == .englandAndWales)
        #expect(PenanceConference.forCalendar(id: "GB-WLS") == .englandAndWales)
        #expect(PenanceConference.forCalendar(id: "MX") == .universal)
        #expect(PenanceConference.forCalendar(id: "general") == .universal)
        for conference in PenanceConference.allCases {
            #expect(!conference.rules.isEmpty)
            #expect(conference.source?.url.scheme == "https")
        }
    }

    @Test func agesFollowCanon1252() {
        #expect(PenanceAge(age: 13) == .under14)
        #expect(PenanceAge(age: 14) == .fourteenToSeventeen)
        #expect(PenanceAge(age: 17) == .fourteenToSeventeen)
        #expect(PenanceAge(age: 18) == .eighteenToFiftyEight)
        #expect(PenanceAge(age: 58) == .eighteenToFiftyEight)
        // The sixtieth year begins on the fifty-ninth birthday.
        #expect(PenanceAge(age: 59) == .fiftyNineOrOlder)
        #expect(PenanceAge(age: 75) == .fiftyNineOrOlder)

        #expect(PenanceAge.under14.abstains == false)
        #expect(PenanceAge.fourteenToSeventeen.abstains == true)
        #expect(PenanceAge.fourteenToSeventeen.fasts == false)
        #expect(PenanceAge.eighteenToFiftyEight.fasts == true)
        #expect(PenanceAge.fiftyNineOrOlder.fasts == false)
        #expect(PenanceAge.fiftyNineOrOlder.abstains == true)
        #expect(PenanceAge.unspecified.fasts == nil)
    }

    @Test func personalNotesAreOnlyForThoseWhoSaid() {
        let ash = usDay(2027, 2, 10)
        #expect(ash.personalNote(for: .unspecified) == nil)
        for age in PenanceAge.allCases where age != .unspecified {
            #expect(ash.personalNote(for: age) != nil, "\(age)")
        }
        // Nothing to say on a day that asks nothing.
        #expect(usDay(2026, 1, 15).personalNote(for: .eighteenToFiftyEight) == nil)
        #expect(usDay(2027, 3, 19).personalNote(for: .eighteenToFiftyEight) == nil)
    }

    @Test func upcomingListsOnlyDaysThatAskSomething() {
        let days = FastingRules.upcoming(from: date(2026, 2, 16), days: 14, conference: .unitedStates, liturgicalCalendar: usCalendar)
        let calendar = Calendar.liturgical
        let dayNumbers = days.map { calendar.component(.day, from: $0.date) }
        #expect(dayNumbers == [18, 20, 27])
        let everyDayIsNotable = days.allSatisfy(\.isNotable)
        #expect(everyDayIsNotable)
    }

    @Test func todaysHeadlineSaysWhatTheDayIs() {
        #expect(usDay(2026, 2, 18).todayHeadline != nil)
        #expect(usDay(2026, 2, 20).todayHeadline != nil)
        #expect(usDay(2026, 3, 4).todayHeadline == nil)
        #expect(!FastingRules.exemptions.isEmpty)
        #expect(FastingRules.eucharisticFast.count == 2)
    }
}

// MARK: - Examination of conscience

@Suite("Examination of conscience")
struct ConscienceExaminationTests {

    @Test(arguments: StateOfLife.allCases)
    func everyStateIsComplete(_ state: StateOfLife) {
        let examination = ConscienceGuide.examination(for: state)
        #expect(examination.state == state)
        for part in ExaminationPart.allCases {
            #expect(!examination.sections(in: part).isEmpty, "\(state) lacks \(part)")
        }
        #expect(examination.sections(in: .commandments).map(\.key) == ConscienceGuide.commandmentKeys)
        for section in examination.sections {
            #expect(!section.questions.isEmpty, "\(section.id) is empty")
            #expect(!section.citation.isEmpty)
            #expect(section.id.hasPrefix(state.rawValue + "."))
            for question in section.questions {
                #expect(question.id.hasPrefix(section.id + "."))
                #expect(question.text.hasSuffix("?"), "\(question.id)")
            }
        }
        #expect(examination.sourceURL.scheme == "https")
    }

    @Test func questionIDsAreUniqueAcrossEveryState() {
        let ids = ConscienceGuide.all.flatMap(\.questions).map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func itBeginsWithMercy() {
        #expect(!ConscienceGuide.mercy.isEmpty)
        // CCC 1454 recommends examining one's conscience in the light of God's word.
        #expect(ConscienceGuide.mercyCitation.contains("CCC"))
        #expect(ConscienceGuide.mercyCitation.contains("1454"))
        #expect(PrayerLibrary.prayer(id: "prayer.act-of-contrition") != nil)
    }
}

// MARK: - Private marks

@Suite("Conscience marks stay private and clear")
struct ConscienceStoreTests {

    private func makeStore() -> ConscienceStore {
        let directory = FileManager.default.temporaryDirectory
            .appending(path: "ConscienceTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        return ConscienceStore(fileURL: directory.appending(path: "examination.json"))
    }

    private var question: ExaminationQuestion {
        ConscienceGuide.examination(for: .single).questions[0]
    }

    @Test func clearAfterConfessionWipesEveryMark() throws {
        let store = makeStore()
        let all = ConscienceGuide.examination(for: .teen).questions
        for question in all.prefix(5) { store.toggle(question) }
        #expect(store.load().marks.count == 5)
        #expect(FileManager.default.fileExists(atPath: store.fileURL.path()))

        store.clearAfterConfession()
        #expect(!store.load().hasMarks)
        // The marks are gone from the disk, not merely hidden.
        if FileManager.default.fileExists(atPath: store.fileURL.path()) {
            let data = try Data(contentsOf: store.fileURL)
            let text = String(decoding: data, as: UTF8.self)
            #expect(!text.contains(all[0].id))
        }
    }

    @Test func clearingKeepsTheAutoClearChoice() {
        let store = makeStore()
        store.setAutoClear(.afterOneDay)
        store.toggle(question)
        store.clearAfterConfession()
        let record = store.load()
        #expect(record.autoClear == .afterOneDay)
        #expect(!record.hasMarks)
    }

    @Test func togglingTwiceUnmarks() {
        let store = makeStore()
        store.toggle(question)
        #expect(store.load().isMarked(question))
        store.toggle(question)
        #expect(!store.load().isMarked(question))
    }

    @Test func marksClearOnTheirOwnWhenAsked() {
        let store = makeStore()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        store.setAutoClear(.afterOneDay)
        store.toggle(question, now: start)
        #expect(store.load(now: start.addingTimeInterval(3_600)).hasMarks)
        #expect(!store.load(now: start.addingTimeInterval(25 * 3_600)).hasMarks)

        let keeper = makeStore()
        keeper.setAutoClear(.never)
        keeper.toggle(question, now: start)
        #expect(keeper.load(now: start.addingTimeInterval(400 * 86_400)).hasMarks)
    }

    @Test func theFileIsExcludedFromBackups() throws {
        let store = makeStore()
        store.toggle(question)
        let values = try store.fileURL.resourceValues(forKeys: [.isExcludedFromBackupKey])
        #expect(values.isExcludedFromBackup == true)
    }
}

// MARK: - Examen

@MainActor
@Suite("Nightly Examen")
struct ExamenReminderTests {

    private func makeDefaults() -> UserDefaults {
        let name = "ExamenReminderTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test func theExamenFollowsSaintIgnatiusFivePoints() {
        #expect(GuidedPrayer.examen.steps.map(\.title)
                == ["Give thanks", "Ask for light", "Review the day", "Ask forgiveness", "Resolve with his grace"])
        #expect(GuidedPrayer.examen.citation.contains("Spiritual Exercises 43"))
    }

    @Test func theReminderUsesTheReadersOwnTime() throws {
        let defaults = makeDefaults()
        #expect(PrayerReminders.time(for: .examen, in: defaults) == nil)

        PrayerReminders.setTime(for: .examen, minutes: 22 * 60 + 40, in: defaults)
        let time = try #require(PrayerReminders.time(for: .examen, in: defaults))
        #expect(time.minutes == 22 * 60 + 40)

        let request = try #require(PrayerReminders.requests(for: [time]).first)
        let trigger = try #require(request.trigger as? UNCalendarNotificationTrigger)
        #expect(trigger.dateComponents.hour == 22)
        #expect(trigger.dateComponents.minute == 40)
        #expect(request.content.interruptionLevel == .passive)
        #expect(request.content.sound == nil)
    }

    @Test func changingTheTimeKeepsOneReminderAndLeavesOthersAlone() {
        let defaults = makeDefaults()
        PrayerReminders.save([PrayerTime(prayer: .angelus, minutes: 12 * 60)], in: defaults)
        PrayerReminders.setTime(for: .examen, minutes: 5 * 60 + 15, in: defaults)
        PrayerReminders.setTime(for: .examen, minutes: 23 * 60, in: defaults)

        let all = PrayerReminders.times(in: defaults)
        #expect(all.count(where: { $0.prayer == .examen }) == 1)
        #expect(PrayerReminders.time(for: .examen, in: defaults)?.minutes == 23 * 60)
        #expect(PrayerReminders.time(for: .angelus, in: defaults)?.minutes == 12 * 60)

        PrayerReminders.setOn(false, for: .examen, in: defaults)
        #expect(PrayerReminders.time(for: .examen, in: defaults)?.isOn == false)

        PrayerReminders.setTime(for: .examen, minutes: nil, in: defaults)
        #expect(PrayerReminders.time(for: .examen, in: defaults) == nil)
        #expect(PrayerReminders.times(in: defaults).count == 1)
    }
}
