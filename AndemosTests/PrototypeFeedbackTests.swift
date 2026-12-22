//
//  PrototypeFeedbackTests.swift
//  AndemosTests
//
//  Feedback validation, the validation bar, issue ranking, CSV export, and
//  persistence and deletion (DesignProcess.md §3.5).
//

import Foundation
import Testing
@testable import Andemos

@Suite("Prototype feedback")
struct PrototypeFeedbackTests {

    private func response(
        _ area: PrototypeArea = .practice,
        completed: Bool = true,
        ease: Int = 5,
        issue: PrototypeIssueCategory? = nil,
        note: String = "",
        at date: Date = Date(timeIntervalSince1970: 1_800_000_000)
    ) throws -> PrototypeResponse {
        try PrototypeResponse.make(
            area: area, completedTask: completed, hesitated: false, ease: ease,
            issue: issue, colorShown: .green, note: note, at: date
        )
    }

    // MARK: Validation

    @Test func easeMustBeOneToFive() throws {
        #expect(throws: PrototypeFeedbackError.easeOutOfRange) { try response(ease: 0) }
        #expect(throws: PrototypeFeedbackError.easeOutOfRange) { try response(ease: 6) }
        #expect(try response(ease: 1).ease == 1)
    }

    @Test func notesAreTrimmedAndBounded() throws {
        #expect(try response(note: "  paused at the card \n").note == "paused at the card")
        let long = String(repeating: "a", count: PrototypeResponse.maximumNoteLength + 1)
        #expect(throws: PrototypeFeedbackError.noteTooLong) { try response(note: long) }
    }

    // MARK: The validation bar

    @Test func areaWithNoResponsesIsNotValidated() {
        let summaries = PrototypeAreaSummary.all(from: [])
        #expect(summaries.count == PrototypeArea.allCases.count)
        #expect(summaries.allSatisfy { !$0.meetsValidationBar && $0.completionRate == nil })
    }

    @Test func fiveGoodResponsesValidate() throws {
        let responses = try (0..<5).map { _ in try response(ease: 4) }
        #expect(PrototypeAreaSummary(area: .practice, responses: responses).meetsValidationBar)
    }

    @Test func fourResponsesAreNotEnough() throws {
        let responses = try (0..<4).map { _ in try response() }
        #expect(!PrototypeAreaSummary(area: .practice, responses: responses).meetsValidationBar)
    }

    @Test func completionBelowEightyPercentFails() throws {
        // 3 of 5 finished: 60%.
        let responses = try [true, true, true, false, false].map { try response(completed: $0) }
        #expect(!PrototypeAreaSummary(area: .practice, responses: responses).meetsValidationBar)
    }

    @Test func averageEaseBelowFourFails() throws {
        let responses = try [5, 4, 3, 3, 4].map { try response(ease: $0) }   // 3.8
        #expect(!PrototypeAreaSummary(area: .practice, responses: responses).meetsValidationBar)
    }

    @Test func summariesCountOnlyTheirArea() throws {
        let responses = try (0..<5).map { _ in try response(.home) }
        #expect(PrototypeAreaSummary(area: .practice, responses: responses).responseCount == 0)
    }

    // MARK: Insights

    @Test func insightsRankThemesByFrequency() throws {
        let responses = try [
            response(.home, issue: .navigation),
            response(.parish, issue: .flow),
            response(.parish, issue: .flow),
            response(.give, issue: .flow),
            response(.give)
        ]
        let insights = PrototypeInsight.ranked(from: responses)
        #expect(insights.map(\.category) == [.flow, .navigation])
        #expect(insights.first?.count == 3)
        #expect(insights.first?.areas == [.parish, .give])
        #expect(PrototypeIssueCategory.flow.phaseToRevisit != PrototypeIssueCategory.interface.phaseToRevisit)
    }

    // MARK: CSV

    @Test func csvHasTheDocumentedHeader() {
        let csv = PrototypeFeedbackCSV.export([])
        #expect(csv == "recorded_at,area,completed_task,hesitated,ease,issue,color_shown,note\r\n")
    }

    @Test func csvQuotesCommasQuotesAndLineBreaks() throws {
        let csv = PrototypeFeedbackCSV.export([try response(issue: .interface, note: "Said \"Recorded?\", then\nbacked out")])
        let row = csv.components(separatedBy: "\r\n")[1]
        #expect(row.hasPrefix("2027-01-15T08:00:00Z,practice,yes,no,5,interface,green,"))
        #expect(csv.contains("\"Said \"\"Recorded?\"\", then\nbacked out\""))
    }

    @Test func csvNeutralizesSpreadsheetFormulas() {
        #expect(PrototypeFeedbackCSV.escape("=HYPERLINK(1)") == "'=HYPERLINK(1)")
        #expect(PrototypeFeedbackCSV.escape("plain") == "plain")
    }

    @Test func csvRowsAreOldestFirst() throws {
        let later = try response(.give, at: Date(timeIntervalSince1970: 1_800_000_100))
        let earlier = try response(.home, at: Date(timeIntervalSince1970: 1_800_000_000))
        let rows = PrototypeFeedbackCSV.export([later, earlier]).components(separatedBy: "\r\n")
        #expect(rows[1].contains(",home,"))
        #expect(rows[2].contains(",give,"))
    }

    // MARK: Persistence

    @MainActor
    @Test func responsesPersistAndDelete() throws {
        let suite = "andemos-tests-feedback-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = PrototypeFeedbackStore(defaults: defaults)
        let first = try response(.home)
        try store.record(first)
        try store.record(try response(.parish))

        let reopened = PrototypeFeedbackStore(defaults: defaults)
        #expect(reopened.responses.count == 2)
        #expect(reopened.responses(for: .home) == [first])

        try reopened.delete(first.id)
        #expect(PrototypeFeedbackStore(defaults: defaults).responses.count == 1)

        reopened.deleteAll()
        #expect(PrototypeFeedbackStore(defaults: defaults).responses.isEmpty)
    }
}
