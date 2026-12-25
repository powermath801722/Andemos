//
//  PersonalDataTests.swift
//  AndemosTests
//
//  "Export my data" includes everything Andemos keeps, and "Delete all my
//  data" removes it — both from the one `PersonalData` list, which every
//  store's keys must be in.
//

import Foundation
import SwiftData
import Testing
@testable import Andemos

/// Records what "Delete all my data" asks iOS to clear.
@MainActor
private final class FakeSystemData: SystemDataClearing {
    var removedNotifications = 0
    var clearedWidgets = 0
    var removedWebsiteData = 0

    func removeAllNotifications() { removedNotifications += 1 }
    func clearWidgets() { clearedWidgets += 1 }
    func removeWebsiteData() async { removedWebsiteData += 1 }
}

@MainActor
@Suite("Personal data: export and delete")
struct PersonalDataTests {

    @MainActor
    private struct Fixture {
        let defaults: UserDefaults
        let suiteName: String
        let conscience: ConscienceStore
        let system = FakeSystemData()
        let container: ModelContainer
        let environment: AppEnvironment

        init(_ distribution: AppDistribution = .appStore) throws {
            suiteName = "PersonalDataTests.\(UUID().uuidString)"
            defaults = try #require(UserDefaults(suiteName: suiteName))
            conscience = ConscienceStore(fileURL: FileManager.default.temporaryDirectory
                .appending(path: "PersonalDataTests-\(UUID().uuidString)", directoryHint: .isDirectory)
                .appending(path: "examination.json"))
            container = try TestStore.makeContainer()
            environment = AppEnvironment(
                context: container.mainContext,
                calendar: TestStore.calendar(),
                vault: InMemoryCredentialVault(),
                distribution: distribution,
                defaults: defaults,
                conscienceStore: conscience,
                systemData: system
            )
            environment.bootstrap()
        }

        /// Keys actually written to this suite.
        var storedKeys: Set<String> {
            Set((defaults.persistentDomain(forName: suiteName) ?? [:]).keys)
        }
    }

    private static let question = ConscienceGuide.examination(for: .single).questions[0]

    /// Something in every place Andemos keeps personal data, written through
    /// each store's own API wherever it has one.
    private func seedEverything(_ fixture: Fixture) throws {
        let defaults = fixture.defaults
        let environment = fixture.environment

        var plan = GivingPlan()
        plan.incomeCents = 400_000
        GivingStore.save(plan, in: defaults)
        GivingStore.save([GiftRecord(date: Date(), recipient: "Saint Brigid", amountCents: 2_500)], in: defaults)
        GivingStore.save([GivingReminder(note: "Envelope", minutes: 540)], in: defaults)
        PrayerReminders.save([PrayerTime(prayer: .ownPrayer, note: "Pray for Mom", minutes: 480)], in: defaults)
        RememberedFeasts(defaults: defaults, schedulesNotifications: false)
            .save(RememberedFeast(person: "Maria", feastTitle: "Saint Maria Goretti", month: 7, day: 6))
        ParishStaffPosts.post(.confession, days: "Saturday", times: "3:30 PM", for: UUID(), in: defaults)
        defaults.set(StateOfLife.teen.rawValue, forKey: PersonalData.Key.stateOfLife)
        defaults.set(PenanceAge.under14.rawValue, forKey: PenanceAge.storageKey)
        defaults.set("course/One", forKey: PersonalData.Key.completedCourseSessions)
        defaults.set("1,2", forKey: PersonalData.Key.markReadingPlan)

        let saint = try #require(SaintLibrary.all.first)
        environment.memberStore.setPatronSaint(saint)
        environment.memberStore.toggleSaved(try #require(PrayerLibrary.all.first))
        for plan in ReadingPlan.allCases { environment.memberStore.setComplete(true, plan: plan, day: 1) }

        environment.nationalCalendarID = "MX"
        environment.visitingCalendarID = "CA"
        environment.visitingUntil = Date()
        environment.transfersSolemnitiesToSunday = false
        environment.matchesAppIconToDay = false
        environment.hasCompletedOnboarding = true
        defaults.set(false, forKey: SeasonalArtwork.settingKey)
        var display = DisplayPreferences()
        display.boldText = true
        display.save(to: defaults)

        try environment.feedbackStore.record(PrototypeResponse.make(
            area: .practice, completedTask: true, hesitated: false, ease: 4,
            issue: nil, colorShown: .green, note: "Fine"))
        defaults.set("Fr. A", forKey: PersonalData.Key.reviewerName)
        defaults.set("Priest", forKey: PersonalData.Key.reviewerCredentials)
        ContentReviewRecords.record(ReviewRecord(area: .prayer, reviewerName: "Fr. A", credentials: "Priest",
                                                 verdict: .approved, notes: "", date: Date()), in: defaults)

        fixture.conscience.toggle(Self.question)
    }

    private func exported(_ fixture: Fixture, conscience: Bool) throws -> [String: Any] {
        let json = try fixture.environment.exportAllData(includingConscienceMarks: conscience)
        return try #require(try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
    }

    // MARK: The registry

    @Test func everyStoresKeysAreInTheRegistry() {
        let keys = PersonalData.keys
        let expected = [
            GivingStore.planKey, GivingStore.recordsKey, GivingStore.remindersKey,
            PrayerReminders.defaultsKey, RememberedFeasts.defaultsKey, ParishStaffPosts.defaultsKey,
            ContentReviewRecords.defaultsKey, PenanceAge.storageKey, SeasonalArtwork.settingKey
        ] + DisplayPreferences.Key.all + ReadingPlan.allCases.map(PersonalData.Key.readingPlanDays)
        for key in expected { #expect(keys.contains(key), "\(key)") }
        #expect(keys.isDisjoint(with: PersonalData.keptKeys))
        #expect(PersonalData.entries.count == keys.count, "a key is listed twice")
    }

    /// Whatever the stores write lands only on listed keys.
    @Test func theStoresWriteNoUnlistedKey() throws {
        let fixture = try Fixture()
        try seedEverything(fixture)
        let unlisted = fixture.storedKeys.subtracting(PersonalData.keys)
        #expect(unlisted.isEmpty, "\(unlisted.sorted())")
    }

    /// A literal key in the app's source must be listed — or deliberately
    /// kept, or a launch argument.
    @Test func everyLiteralKeyInTheSourceIsListed() throws {
        let root = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appending(path: "Andemos", directoryHint: .isDirectory)
        let files = try #require(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil))
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        try #require(!files.isEmpty)
        let pattern = /(?:@AppStorage\(|forKey: )"([^"\\]+)"/
        let launchArguments: Set<String> = ["AndemosPreviewOccasion", "AndemosTestDate"]
        let allowed = PersonalData.keys.union(PersonalData.keptKeys).union(launchArguments)
        for file in files {
            let source = try String(contentsOf: file, encoding: .utf8)
            for match in source.matches(of: pattern) {
                let key = String(match.1)
                #expect(allowed.contains(key), "\(file.lastPathComponent): \(key)")
            }
        }
    }

    // MARK: Export

    @Test func theExportIncludesEveryCategory() throws {
        let fixture = try Fixture()
        try seedEverything(fixture)
        let document = try exported(fixture, conscience: false)
        let preferences = try #require(document["preferences"] as? [String: Any])
        let tester = try #require(document["testerData"] as? [String: Any])

        for entry in PersonalData.entries {
            switch entry.kind {
            case .personal: #expect(document[entry.name] != nil, "\(entry.name)")
            case .tester: #expect(tester[entry.name] != nil, "\(entry.name)")
            case .preference: #expect(preferences[entry.name] != nil, "\(entry.name)")
            }
        }
        // Readable, not encoded bytes.
        let plan = try #require(document["givingPlan"] as? [String: Any])
        #expect(plan["incomeCents"] as? Int == 400_000)
        let feasts = try #require(document["rememberedFeasts"] as? [[String: Any]])
        #expect(feasts.first?["person"] as? String == "Maria")
        #expect(document["stateOfLife"] as? String == StateOfLife.teen.rawValue)
        #expect(document["settings"] != nil)
    }

    @Test func conscienceMarksAreExportedOnlyWhenAskedFor() throws {
        let fixture = try Fixture()
        try seedEverything(fixture)
        #expect(try exported(fixture, conscience: false)["examinationOfConscience"] == nil)

        let marks = try #require(try exported(fixture, conscience: true)["examinationOfConscience"] as? [String: Any])
        let first = try #require((marks["marks"] as? [[String: String]])?.first)
        #expect(first["question"] == Self.question.text)
    }

    // MARK: Delete

    @Test func deleteAllLeavesNoPersonalData() async throws {
        let fixture = try Fixture(.appStore)
        try seedEverything(fixture)
        await fixture.environment.deleteAllDataAndReset().value

        let left = fixture.storedKeys.intersection(PersonalData.keys)
        #expect(left.isEmpty, "\(left.sorted())")
        #expect(GivingStore.records(in: fixture.defaults).isEmpty)
        #expect(GivingStore.plan(in: fixture.defaults) == .empty)
        #expect(RememberedFeasts(defaults: fixture.defaults, schedulesNotifications: false).feasts.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: fixture.conscience.fileURL.path()))
        #expect(fixture.environment.feedbackStore.responses.isEmpty)
        #expect(fixture.environment.memberStore.patronSaintID == nil)
        #expect(fixture.environment.nationalCalendarID == NationalCalendar.unitedStates.id)
        #expect(fixture.environment.visitingCalendarID == nil)
        #expect(!fixture.environment.hasCompletedOnboarding)

        #expect(fixture.system.removedNotifications == 1)
        #expect(fixture.system.clearedWidgets == 1)
        #expect(fixture.system.removedWebsiteData == 1)
        #expect(fixture.environment.errorMessage == nil)
    }

    @Test func theAppStoreCopyDeletesTesterDataToo() throws {
        let fixture = try Fixture(.appStore)
        #expect(!fixture.environment.deleteAllKeepsTesterData)
        #expect(!PrivacySettingsView.deleteMessage(keepsTesterData: false).contains("test build"))
    }

    @Test(arguments: [AppDistribution.development, .testFlight])
    func testBuildsKeepTesterDataOnly(_ distribution: AppDistribution) async throws {
        let fixture = try Fixture(distribution)
        try seedEverything(fixture)
        #expect(fixture.environment.deleteAllKeepsTesterData)
        await fixture.environment.deleteAllDataAndReset().value

        let testerKeys = Set(PersonalData.entries.filter { $0.kind == .tester }.map(\.key))
        #expect(fixture.storedKeys.intersection(PersonalData.keys) == testerKeys)
        #expect(fixture.environment.feedbackStore.responses.count == 1)
        #expect(ContentReviewRecords.all(in: fixture.defaults).count == 1)
        #expect(PrivacySettingsView.deleteMessage(keepsTesterData: true).contains("test build"))
    }
}
