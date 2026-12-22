//
//  CourseLibraryTests.swift
//  AndemosTests
//
//  The study content of the plans: which plan includes which course, that
//  every session's passages open in their sources, and that Sunday
//  preparation always lands on a Sunday.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Courses and retreats")
struct CourseLibraryTests {

    @Test func everyPlanIncludesItsContent() {
        let family: [MembershipTier] = [.family, .education, .parish, .diocese, .archdiocese]
        for tier in MembershipTier.allCases {
            for course in CourseLibrary.all {
                let expected: Bool = switch course.library {
                case .free: true
                case .plus: tier != .free
                case .family: family.contains(tier)
                case .education: [.education, .diocese, .archdiocese].contains(tier)
                case .parish: [.parish, .diocese, .archdiocese].contains(tier)
                case .diocese: [.diocese, .archdiocese].contains(tier)
                case .archdiocese: tier == .archdiocese
                }
                #expect(tier.includes(course) == expected, "\(tier) and \(course.title)")
            }
        }
    }

    /// Every plan, free included, has courses; and every plan has content of
    /// its own — courses that first appear with it, and enough of them.
    @Test func everyPlanHasContentOfItsOwn() {
        let minimumOwn: [MembershipTier: Int] = [
            .free: 4, .plus: 10, .family: 10, .education: 3, .parish: 3,
            .diocese: 1, .archdiocese: 1
        ]
        for tier in MembershipTier.allCases {
            #expect(tier.ownCourses.count >= minimumOwn[tier] ?? 1, "\(tier) has too little of its own")
            #expect(tier.ownCourses.filter { !tier.includes($0) }.isEmpty)
            #expect(tier.ownCourses.flatMap(\.sessions).count >= 4, "\(tier)'s own content is thin")
        }
        // Higher plans in each line include everything below them.
        #expect(MembershipTier.family.courses.count > MembershipTier.plus.courses.count)
        #expect(Set(MembershipTier.family.courses.map(\.id)).isSuperset(of: MembershipTier.plus.courses.map(\.id)))
        #expect(MembershipTier.archdiocese.courses.count == CourseLibrary.all.count)
        #expect(Set(MembershipTier.diocese.courses.map(\.id)).isSuperset(of: MembershipTier.parish.courses.map(\.id)))
        #expect(Set(MembershipTier.diocese.courses.map(\.id)).isSuperset(of: MembershipTier.education.courses.map(\.id)))
    }

    /// Prayer and the sacraments are never gated: every course on them is in
    /// the free library, and every plan includes it.
    @Test func nothingNeverGatedIsGated() {
        let ungated = CourseLibrary.all.filter { $0.subject != .study }
        #expect(ungated.count >= 4)
        for course in ungated {
            #expect(course.library == .free, "\(course.title) is about prayer or the sacraments but needs a plan")
            for tier in MembershipTier.allCases {
                #expect(tier.includes(course))
            }
        }
        for id in ["course.theMass", "guide.generalConfession", "course.sevenSacraments", "course.learningToPray"] {
            #expect(CourseLibrary.course(id: id)?.library == .free, "\(id)")
        }
        // No paid plan lists prayer or the sacraments as something it adds.
        for tier in MembershipTier.allCases where tier != .free {
            for feature in tier.features {
                #expect(!feature.localizedCaseInsensitiveContains("prayer library"), "\(tier): \(feature)")
            }
        }
    }

    /// Classroom units, parish groups, and pathways tell the leader how to
    /// run each session.
    @Test func organizationContentHasLeaderNotes() {
        for course in CourseLibrary.all where [.unit, .pathway].contains(course.kind) || course.library == .parish && course.id.hasPrefix("group.") {
            for session in course.sessions {
                #expect(!session.leaderNotes.isEmpty, "\(course.title): \(session.title) has no leader notes")
                #expect(session.questions.count >= 2, "\(course.title): \(session.title) needs discussion questions")
            }
        }
    }

    @Test func everyKindHasItsWords() {
        for kind in FormationCourse.Kind.allCases {
            #expect(!kind.title.isEmpty && !kind.sessionName.isEmpty && !kind.markFinishedTitle.isEmpty)
        }
    }

    @Test func everyPassageOpensInItsSource() {
        for course in CourseLibrary.all {
            #expect(!course.sessions.isEmpty, "\(course.title) has no sessions")
            for session in course.sessions {
                #expect(CitationLabel.url(for: session.scripture) != nil, "\(course.title): \(session.scripture) has no link")
                #expect(CitationLabel.url(for: session.catechism) != nil, "\(course.title): \(session.catechism) has no link")
                #expect(!session.questions.isEmpty, "\(course.title): \(session.title) has no questions")
            }
        }
    }

    @Test func idsAreUnique() {
        let ids = CourseLibrary.all.map(\.id)
        #expect(Set(ids).count == ids.count)
        for course in CourseLibrary.all {
            let titles = course.sessions.map(\.title)
            #expect(Set(titles).count == titles.count, "\(course.title) repeats a session title")
        }
    }

    @Test func sundayPreparationLandsOnASunday() throws {
        let calendar = Calendar(identifier: .gregorian)
        for day in 1...14 {
            let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: day)))
            let sunday = SundayPreparation.nextSunday(after: date, calendar: calendar)
            #expect(calendar.component(.weekday, from: sunday) == 1)
            #expect(sunday >= calendar.startOfDay(for: date))
            #expect(calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: sunday).day ?? 99 < 7)
        }
        let readings = SundayPreparation.readingsURL(for: try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 22))))
        #expect(readings?.absoluteString == "https://bible.usccb.org/bible/readings/112226.cfm")
    }
}
