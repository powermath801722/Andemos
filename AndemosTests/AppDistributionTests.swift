//
//  AppDistributionTests.swift
//  AndemosTests
//
//  Sample content is for development and TestFlight builds only: an App
//  Store copy starts with no parish, shows no sample appeals or tester
//  tools, and never offers a made-up number in an emergency.
//

import Foundation
import StoreKit
import SwiftData
import Testing
@testable import Andemos

@Suite("App distribution")
struct AppDistributionTests {

    @Test func onlyTheAppStoreHidesSamplesAndTesterTools() {
        #expect(AppDistribution.development.showsSampleContent)
        #expect(AppDistribution.testFlight.showsSampleContent)
        #expect(!AppDistribution.appStore.showsSampleContent)

        #expect(AppDistribution.development.showsTesterTools)
        #expect(AppDistribution.testFlight.showsTesterTools)
        #expect(!AppDistribution.appStore.showsTesterTools)
    }

    @Test func theAppStoreEnvironmentMapsToADistribution() {
        #expect(AppDistribution.from(.xcode) == .development)
        #expect(AppDistribution.from(.sandbox) == .testFlight)
        #expect(AppDistribution.from(.production) == .appStore)
        // Unknown is the App Store: the safe mistake shows no samples.
        #expect(AppDistribution.from(nil) == .appStore)
    }

    /// The unit tests run a Debug build, which is always development.
    @Test func debugBuildsAreDevelopment() async {
        #expect(AppDistribution.launchDefault(arguments: []) == .development)
        #expect(await AppDistribution.resolve(arguments: []) == .development)
    }

    @Test func testerPanesExistOnlyWithTesterTools() {
        for pane in SettingsPane.allCases {
            #expect(pane.isAvailable(showsTesterTools: true))
            #expect(pane.isAvailable(showsTesterTools: false) == (pane.section != .team))
        }
        #expect(!SettingsPane.testing.isAvailable(showsTesterTools: false))
        #expect(!SettingsPane.review.isAvailable(showsTesterTools: false))
    }
}

@MainActor
@Suite("Sample parishes at launch")
struct SampleParishBootstrapTests {

    private func environment(
        _ distribution: AppDistribution,
        container: ModelContainer
    ) -> AppEnvironment {
        AppEnvironment(
            context: container.mainContext,
            calendar: TestStore.calendar(),
            vault: InMemoryCredentialVault(),
            distribution: distribution
        )
    }

    @Test func anAppStoreCopyStartsWithNoParish() throws {
        let container = try TestStore.makeContainer()
        let environment = environment(.appStore, container: container)
        environment.bootstrap()

        #expect(try environment.parishStore.cachedParishes().isEmpty)
        #expect(try environment.parishStore.parishContext().homeParishID == nil)
        #expect(try environment.parishStore.activeParish(at: Date()) == nil)
        #expect(environment.errorMessage == nil)
    }

    @Test(arguments: [AppDistribution.development, .testFlight])
    func testBuildsStartAtTheSampleParish(_ distribution: AppDistribution) throws {
        let container = try TestStore.makeContainer()
        let environment = environment(distribution, container: container)
        environment.bootstrap()

        let cached = Set(try environment.parishStore.cachedParishes().map(\.id))
        #expect(cached == SampleContent.parishIDs)
        #expect(try environment.parishStore.parishContext().homeParishID == SampleContent.saintBrigidID)
    }

    /// A TestFlight install updated to the App Store loses the samples, but
    /// keeps a real parish the reader found.
    @Test func anAppStoreCopyRemovesSamplesLeftFromTestFlight() throws {
        let container = try TestStore.makeContainer()
        let tester = environment(.testFlight, container: container)
        tester.bootstrap()
        let real = ParishReference(
            name: "Saint Anne", city: "Austin", region: "Texas", source: .appleMaps
        )
        try tester.parishStore.cache(real)
        try tester.parishStore.beginVisit(to: SampleContent.holyRedeemerID, duration: .week, startingAt: Date())

        let reader = environment(.appStore, container: container)
        reader.bootstrap()

        let cached = try reader.parishStore.cachedParishes()
        #expect(cached.map(\.id) == [real.id])
        let context = try reader.parishStore.parishContext()
        #expect(context.homeParishID == nil)
        #expect(context.activeVisit == nil)
    }

    @Test func bootstrapIsSafeToRepeat() throws {
        let container = try TestStore.makeContainer()
        let environment = environment(.development, container: container)
        environment.bootstrap()
        environment.bootstrap()
        #expect(try environment.parishStore.cachedParishes().count == SampleContent.parishes.count)
    }
}

@Suite("Sample content is never presented as real")
struct SampleHonestyTests {

    @Test func theUrgentCallIsNeverOfferedForASampleParish() {
        for parish in SampleContent.parishes {
            let office = ParishOffice.office(for: parish)
            #expect(office.isSample)
            #expect(!office.offersUrgentCall)
            #expect(office.emergencyPhone == nil)
        }
    }

    @Test func aRealParishWithAPhoneOffersTheUrgentCall() {
        let listing = ParishReference(
            name: "Saint Anne", city: "Austin", region: "Texas",
            source: .appleMaps, phoneNumber: "+1 512 555 0100"
        )
        #expect(ParishOffice.office(for: listing).offersUrgentCall)

        let noPhone = ParishReference(name: "Saint Anne", city: "Austin", region: "Texas", source: .appleMaps)
        #expect(!ParishOffice.office(for: noPhone).offersUrgentCall)
    }

    /// Emergency numbers differ by country, so no screen names one.
    @Test func noUrgentNoteNamesACountrysEmergencyNumber() {
        for request in SacramentRequests.all {
            #expect(request.urgentNote?.contains("911") != true, "\(request.title)")
        }
    }

    @Test func siriReadsNoSampleConfessionTimes() {
        for parish in SampleContent.parishes {
            #expect(ConfessionTimesIntent.confessionTimes(for: parish).isEmpty)
        }
    }

    @Test func samplesAreKnownByIdentity() {
        #expect(SampleContent.parishes.allSatisfy { SampleContent.isSample($0) })
        #expect(!SampleContent.isSample(ParishReference(name: "Saint Brigid of Kildare", city: "Riverbend", region: "Florida")))
        #expect(!SampleContent.isSample(parishID: nil))
        #expect(SampleContent.fundingRequests.allSatisfy { SampleContent.isSample($0) })
    }

    @Test func sampleSchedulesClaimNoConfirmationInTheirNotes() {
        for schedule in SampleContent.schedules.values.flatMap(\.self) {
            let note = schedule.sourceNote ?? ""
            #expect(!note.localizedCaseInsensitiveContains("published by"))
            #expect(!note.localizedCaseInsensitiveContains("checked by"))
        }
    }

    /// No reading is published under an invented reviewer.
    @Test func noSampleReadingClaimsAReview() {
        for item in SampleContent.formationItems {
            #expect(item.reviewerName != "Sample Reviewer")
        }
        #expect(SampleContent.presentableFormationItems.isEmpty)
    }
}
