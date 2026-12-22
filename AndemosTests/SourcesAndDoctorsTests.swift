//
//  SourcesAndDoctorsTests.swift
//  AndemosTests
//
//  The Old Testament and Compendium plans, the thirty-eight Doctors, the
//  councils, and the courses that read the Church's own documents: every
//  day has its reading, every entry links to its source.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Old Testament and Compendium plans")
struct OldTestamentPlanTests {

    @Test func salvationHistoryIsThirtyDaysGenesisToMalachi() throws {
        let plan = ReadingPlan.salvationHistory
        #expect(plan.dayCount == 30)
        let first = try #require(plan.assignment(forDay: 1))
        let last = try #require(plan.assignment(forDay: 30))
        #expect(first.url?.absoluteString == "https://bible.usccb.org/bible/genesis/1")
        #expect(last.url?.absoluteString == "https://bible.usccb.org/bible/malachi/3")
    }

    /// Every day of the Old Testament plans has a passage, a Catechism link,
    /// and a question to pray with.
    @Test func everyDayHasAPassageTheCatechismAndAQuestion() throws {
        for plan in [ReadingPlan.salvationHistory, .psalmsIn30Days, .wisdomBooks] {
            for day in 1...plan.dayCount {
                let reading = try #require(plan.assignment(forDay: day), "\(plan) day \(day)")
                #expect(reading.url?.host() == "bible.usccb.org", "\(plan) day \(day)")
                let catechism = try #require(reading.catechism, "\(plan) day \(day)")
                #expect(CitationLabel.url(for: catechism) != nil, "\(plan) day \(day): \(catechism)")
                #expect(reading.question?.isEmpty == false, "\(plan) day \(day)")
            }
        }
    }

    @Test func thePsalmsAreAllPrayedOnce() {
        var psalms: [Int] = []
        for day in 1...30 {
            let title = ReadingPlan.psalmsIn30Days.assignment(forDay: day)?.title ?? ""
            psalms += title.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
        }
        #expect(psalms.sorted() == Array(1...150))
    }

    @Test func theWisdomBooksReadEveryChapter() throws {
        let plan = ReadingPlan.wisdomBooks
        #expect(plan.dayCount == 42 + 31 + 12 + 8 + 19 + 51)
        #expect(try #require(plan.assignment(forDay: 1)).title == "Job 1")
        #expect(try #require(plan.assignment(forDay: plan.dayCount)).title == "Sirach 51")
        #expect(plan.assignment(forDay: plan.dayCount + 1) == nil)
    }

    /// One or two of the Compendium's 598 questions a day, none skipped.
    @Test func theCompendiumCoversAll598Questions() {
        var next = 1
        for day in 1...365 {
            let title = ReadingPlan.compendiumInAYear.assignment(forDay: day)?.title ?? ""
            let numbers = title.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
            #expect(numbers.first == next, "day \(day)")
            let last = numbers.last ?? 0
            #expect((1...2).contains(last - next + 1), "day \(day)")
            next = last + 1
        }
        #expect(next == 599)
    }
}

@Suite("Doctors of the Church")
struct DoctorsOfTheChurchTests {

    @Test func thereAreThirtyEight() {
        #expect(DoctorsOfTheChurch.all.count == 38)
        #expect(Set(DoctorsOfTheChurch.all.map(\.id)).count == 38)
    }

    @Test func theyAreInTheOrderTheyWereProclaimed() {
        let years = DoctorsOfTheChurch.all.map(\.proclaimedYear)
        #expect(years == years.sorted())
        #expect(DoctorsOfTheChurch.all.first?.id == "gregory-the-great")
        #expect(DoctorsOfTheChurch.all.last?.id == "newman")
        #expect(DoctorsOfTheChurch.doctor(id: "newman")?.proclaimedYear == 2025)
    }

    @Test func everyDoctorLinksToVaticanOrNewAdvent() throws {
        for doctor in DoctorsOfTheChurch.all {
            let host = try #require(doctor.url?.host(), "\(doctor.name)")
            #expect(["www.vatican.va", "www.newadvent.org"].contains(host), "\(doctor.name): \(host)")
            #expect(!doctor.knownFor.isEmpty, "\(doctor.name)")
        }
    }
}

@Suite("Councils and source courses")
struct CouncilAndSourceCourseTests {

    @Test func everyCouncilLinksSomewhere() {
        #expect(PrimarySources.councils.count == 21)
        for council in PrimarySources.councils {
            #expect(council.url != nil, "\(council.name)")
        }
    }

    @Test func everyDocumentSessionOpensItsDocument() throws {
        let sourceCourses = ["course.vaticanII", "course.socialTeaching", "course.canonLaw", "course.doctorsOnPrayer", "track.childrenDoctors", "track.teensSources"]
        for id in sourceCourses {
            let course = try #require(CourseLibrary.course(id: id), "\(id)")
            for session in course.sessions {
                let source = try #require(session.source, "\(course.title): \(session.title)")
                #expect(source.url?.scheme == "https", "\(course.title): \(session.title)")
            }
        }
    }

    /// Every plan gains something: each library has a source course.
    @Test func sourceCoursesSpanThePlans() throws {
        #expect(try #require(CourseLibrary.course(id: "course.vaticanII")).library == .plus)
        #expect(try #require(CourseLibrary.course(id: "course.socialTeaching")).library == .plus)
        #expect(try #require(CourseLibrary.course(id: "course.canonLaw")).library == .plus)
        #expect(try #require(CourseLibrary.course(id: "course.doctorsOnPrayer")).library == .plus)
        #expect(try #require(CourseLibrary.course(id: "track.childrenDoctors")).library == .family)
        #expect(try #require(CourseLibrary.course(id: "track.teensSources")).library == .family)
    }
}
