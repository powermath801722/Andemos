//
//  AppEnvironment.swift
//  Andemos
//
//  Owns the engines and is the one place that converts a thrown error into
//  something the interface can show. A failed save is never swallowed.
//

import AuthenticationServices
import Foundation
import SwiftData
import SwiftUI

@Observable
final class AppEnvironment {
    let practiceEngine: PracticeEngine
    let parishStore: ParishContextStore
    let accountStore: AccountStore
    let membershipStore: MembershipStore
    let feedbackStore: PrototypeFeedbackStore
    /// A signed-in reader's patron and saved prayers, and reading plans.
    let memberStore: MemberStore

    /// How this copy reached the device: Xcode, TestFlight, or the App Store.
    /// Decides whether the sample parishes and appeals and the tester tools
    /// appear (`AppDistribution`).
    private(set) var distribution: AppDistribution

    /// Whether `distribution` is a settled answer. Until it is, bootstrap
    /// leaves the sample parishes as they are — neither seeding nor removing
    /// them — so a TestFlight tester's chosen sample parish isn't wiped by
    /// the moment before StoreKit answers.
    private var hasResolvedDistribution: Bool

    /// Set when an operation fails. Views present it and clear it.
    var errorMessage: String?

    /// Set when a temporary visit lapsed while the app was not running, so the
    /// user is told rather than silently moved back to their home parish.
    var visitExpiredNotice: Bool = false

    /// Whether Mass Mode is on screen. Any view may set it — Home's shortcut,
    /// the More tab — and the root presents it, so there is one Mass Mode.
    var isMassModePresented: Bool = false

    /// A prayer to open over whatever is on screen — set by "Pray the Angelus"
    /// in Siri or Shortcuts. The root presents it and clears it.
    var requestedPrayer: Prayer?
    /// A chaplet, novena, or the Stations opened from Siri or Spotlight.
    var requestedDevotion: Devotion?
    /// A saint opened from Siri or Spotlight.
    var requestedSaint: SaintIndex.Row?
    /// A tab another screen asks to show — a prototype task's starting
    /// place, for one. The root view switches to it and clears it.
    var requestedTab: AndemosTab?
    /// A part of the Parish tab to scroll to when it opens — "times" for
    /// Mass and confession times, from Home's shortcut. Parish clears it.
    var requestedParishSection: String?
    /// Set by "Open the Library" in Siri, Shortcuts, or Spotlight: Learn
    /// opens the Library and clears it.
    var isLibraryRequested: Bool = false

    /// Quiet Mode, read and written in one place for every control that shows it.
    ///
    /// Reads fall back to off rather than recording an error: they happen while
    /// a view body is evaluated (see `perform`). Writes report failures.
    var isQuietModeEnabled: Bool {
        get { (try? parishStore.isQuietModeEnabled()) ?? false }
        set { perform { try parishStore.setQuietModeEnabled(newValue) } }
    }

    /// Whether Ascension, Epiphany, and Corpus Christi move to Sunday.
    ///
    /// The reader sets this to match their bishops' conference; Andemos never
    /// guesses it from the device locale.
    var transfersSolemnitiesToSunday: Bool {
        didSet {
            defaults.set(transfersSolemnitiesToSunday, forKey: Self.transfersKey)
        }
    }

    /// The bishops' conference whose calendar Andemos follows: "US", "MX", …, or
    /// "general" for the General Roman Calendar.
    var nationalCalendarID: String {
        didSet {
            defaults.set(nationalCalendarID, forKey: Self.nationKey)
            // Each conference decides which solemnities move to Sunday.
            transfersSolemnitiesToSunday = homeCalendar.options.epiphanyTransferredToSunday
        }
    }

    /// The calendar of the country the reader is visiting, so a traveler sees
    /// the feasts — and the holy days — kept where they will go to Mass. It
    /// ends on its own after `visitingUntil`, like a parish visit.
    var visitingCalendarID: String? {
        didSet { defaults.set(visitingCalendarID, forKey: Self.visitKey) }
    }

    var visitingUntil: Date? {
        didSet { defaults.set(visitingUntil, forKey: Self.visitUntilKey) }
    }

    /// The visit, while it lasts; nil once its last day has passed.
    var activeVisitCalendar: NationalCalendar? {
        guard let id = visitingCalendarID, id != nationalCalendarID else { return nil }
        if let until = visitingUntil, calendar.startOfDay(for: Date()) > calendar.startOfDay(for: until) {
            return nil
        }
        return NationalCalendar.calendar(id: id)
    }

    func endCalendarVisit() {
        visitingCalendarID = nil
        visitingUntil = nil
    }

    /// The reader's home calendar.
    var homeCalendar: NationalCalendar { NationalCalendar.calendar(id: nationalCalendarID) }

    /// The calendar Andemos follows today: the visit's, or home's.
    var nationalCalendar: NationalCalendar { activeVisitCalendar ?? homeCalendar }

    var calendarOptions: LiturgicalCalendarOptions {
        // In the United States the choice is the reader's, since a few
        // provinces keep Ascension on Thursday. Elsewhere the conference's
        // own choice applies.
        if nationalCalendar.id == NationalCalendar.unitedStates.id {
            return transfersSolemnitiesToSunday ? .unitedStatesTypical : .universal
        }
        return nationalCalendar.options
    }

    var liturgicalCalendar: LiturgicalCalendar {
        LiturgicalCalendar(options: calendarOptions, national: nationalCalendar)
    }

    /// Whether the Home Screen icon follows today's liturgical color. On by
    /// default; iOS confirms each change, so a reader may prefer it off.
    var matchesAppIconToDay: Bool {
        didSet {
            defaults.set(matchesAppIconToDay, forKey: Self.appIconKey)
        }
    }

    /// Themes the app as on this occasion instead of today — a season such as
    /// Easter Time, or a day such as Good Friday — for Xcode previews and for
    /// usability sessions (DesignProcess.md §2.4).
    ///
    /// Set in More › Settings › Test with users › Preview, or in Debug builds at
    /// launch with `-AndemosPreviewOccasion <occasion>`, e.g. `-AndemosPreviewOccasion
    /// goodFriday`. It is never saved, and never changes the Home Screen icon,
    /// which always follows the real date.
    var seasonPreview: LiturgicalOccasion?

    /// A day to test the app on, as if it were today: the season, the saint,
    /// the prayers, devotions, and novenas of that day (`AndemosClock`).
    ///
    /// Set in More › Settings › Test with users › Test date, or in Debug builds
    /// at launch with `-AndemosTestDate 2027-03-26`. Never saved; the Home
    /// Screen icon and widgets keep the real date.
    var testDate: Date? {
        didSet { AndemosClock.setTestDate(testDate) }
    }

    /// Whether the welcome, bishops' conference, and sign-in steps have been
    /// seen. Deleting all data shows them again, as on a fresh install.
    var hasCompletedOnboarding: Bool {
        didSet {
            defaults.set(hasCompletedOnboarding, forKey: Self.onboardingKey)
        }
    }

    private static let transfersKey = PersonalData.Key.transfersSolemnities
    private static let nationKey = PersonalData.Key.nationalCalendar
    private static let visitKey = PersonalData.Key.visitingCalendar
    private static let visitUntilKey = PersonalData.Key.visitingUntil
    private static let appIconKey = PersonalData.Key.matchesAppIconToDay
    private static let onboardingKey = PersonalData.Key.onboardingCompleted

    private let calendar: Calendar
    /// Where the calendar choices, member data, and every other
    /// `PersonalData` key live: `.standard`, or a test's own suite.
    private let defaults: UserDefaults
    /// The examination-of-conscience marks.
    private let conscienceStore: ConscienceStore
    /// Notifications, widgets, and website data, which iOS keeps for Andemos.
    private let systemData: any SystemDataClearing

    init(
        context: ModelContext,
        calendar: Calendar = .current,
        vault: CredentialVault = KeychainCredentialVault(),
        distribution: AppDistribution? = nil,
        defaults: UserDefaults = .standard,
        conscienceStore: ConscienceStore = .onDevice,
        systemData: any SystemDataClearing = DeviceSystemData()
    ) {
        self.calendar = calendar
        self.defaults = defaults
        self.conscienceStore = conscienceStore
        self.systemData = systemData
        // A distribution passed in (by tests) is final; otherwise the launch
        // default is final only when it isn't waiting on StoreKit.
        let initial = distribution ?? AppDistribution.launchDefault()
        self.distribution = initial
        self.hasResolvedDistribution = distribution != nil || initial != .appStore
        self.practiceEngine = PracticeEngine(context: context, calendar: calendar)
        self.parishStore = ParishContextStore(context: context, calendar: calendar)
        self.accountStore = AccountStore(context: context, vault: vault)
        self.membershipStore = MembershipStore()
        self.feedbackStore = PrototypeFeedbackStore(defaults: defaults)
        self.memberStore = MemberStore(defaults: defaults)
        // On unless the reader turns it off: most of the United States keeps
        // Epiphany, Ascension, and Corpus Christi on Sunday.
        self.transfersSolemnitiesToSunday = defaults.object(forKey: Self.transfersKey) as? Bool ?? true
        // The United States until the reader chooses; Andemos never guesses the
        // conference from the device's region.
        self.nationalCalendarID = defaults.string(forKey: Self.nationKey) ?? NationalCalendar.unitedStates.id
        self.visitingCalendarID = defaults.string(forKey: Self.visitKey)
        self.visitingUntil = defaults.object(forKey: Self.visitUntilKey) as? Date
        // Absent means never set, which is on.
        self.matchesAppIconToDay = defaults.object(forKey: Self.appIconKey) as? Bool ?? true
        // UI tests start in the app itself, past the welcome — except the
        // onboarding test, which always starts at the welcome.
        let arguments = CommandLine.arguments
        if arguments.contains("-AndemosUITestingOnboarding") {
            self.hasCompletedOnboarding = false
        } else {
            self.hasCompletedOnboarding = defaults.bool(forKey: Self.onboardingKey)
                || arguments.contains("-AndemosUITesting")
        }
        #if DEBUG
        // Launch arguments of the form `-Key value` arrive in the argument domain.
        if let raw = UserDefaults.standard.string(forKey: "AndemosPreviewOccasion") {
            self.seasonPreview = LiturgicalOccasion(rawValue: raw)
        }
        if let raw = UserDefaults.standard.string(forKey: "AndemosTestDate"),
           let date = try? Date(raw, strategy: .iso8601.year().month().day()) {
            self.testDate = date
            AndemosClock.setTestDate(date)
        }
        #endif
    }

    /// Whether "Delete all my data" keeps usability answers and teaching
    /// reviews. Only builds with tester tools keep them: observers reset the
    /// app between testers (DesignProcess.md §3.2) and must not lose the
    /// round's responses. An App Store copy has no tester tools, so it keeps
    /// nothing.
    var deleteAllKeepsTesterData: Bool { distribution.showsTesterTools }

    /// Every piece of personal data Andemos stores, as one readable JSON
    /// document: SwiftData, every `PersonalData` key, and — only when the
    /// reader asks — the examination-of-conscience marks.
    func exportAllData(includingConscienceMarks: Bool, at date: Date = Date()) throws(AccountStoreError) -> String {
        var additional = PersonalData.export(from: defaults)
        if includingConscienceMarks, let marks = conscienceStore.exportDictionary(now: date) {
            additional["examinationOfConscience"] = marks
        }
        return try accountStore.exportJSON(at: date, additional: additional)
    }

    /// Deletes everything and starts fresh, as on first launch: SwiftData and
    /// the Keychain, every `PersonalData` key, the conscience file, every
    /// notification Andemos scheduled, the widgets' snapshot, and the in-app
    /// browser's website data. Tester data stays only in builds with tester
    /// tools (`deleteAllKeepsTesterData`).
    ///
    /// Returns the website-data removal, which finishes on its own; tests
    /// await it.
    @discardableResult
    func deleteAllDataAndReset() -> Task<Void, Never> {
        perform {
            try accountStore.deleteAllData()
        }
        memberStore.clearAll()
        let keepsTesterData = deleteAllKeepsTesterData
        if !keepsTesterData { feedbackStore.deleteAll() }

        // Back to the defaults in memory first: these setters write their
        // keys, which the registry then removes.
        visitingCalendarID = nil
        visitingUntil = nil
        nationalCalendarID = NationalCalendar.unitedStates.id
        transfersSolemnitiesToSunday = true
        matchesAppIconToDay = true
        hasCompletedOnboarding = false
        PersonalData.deleteAll(in: defaults, keepingTesterData: keepsTesterData)
        DisplayPreferences.reset(in: defaults)
        if defaults === UserDefaults.standard { RememberedFeasts.shared.reload() }

        conscienceStore.deleteAll()
        systemData.removeAllNotifications()
        systemData.clearWidgets()
        let systemData = systemData
        let websiteData = Task { await systemData.removeWebsiteData() }

        bootstrap()
        return websiteData
    }

    /// Signs out a Sign in with Apple account whose credential was revoked —
    /// in Settings › Apple Account › Sign in with Apple, for instance — or
    /// no longer exists. Called at launch and on return to the foreground.
    func verifyAppleCredential() async {
        guard let userID = (try? accountStore.signedInAppleUserID()) ?? nil else { return }
        let state = try? await ASAuthorizationAppleIDProvider().credentialState(forUserID: userID)
        switch state {
        case .revoked, .notFound:
            perform { try accountStore.signOut() }
        default:
            // Authorized, transferred, or unknown (offline): leave it alone.
            break
        }
    }

    /// Prepares the store for use. Safe to call on every launch.
    func bootstrap(at date: Date = Date()) {
        perform {
            try practiceEngine.seedDefaultRuleOfLifeIfEmpty()
        }

        applySampleParishPolicy()
        refreshVisitExpiry(at: date)
    }

    /// Settles where this copy came from, once at launch, without holding up
    /// the interface, then seeds or removes the sample parishes to match.
    func resolveDistribution() async {
        let resolved = await AppDistribution.resolve()
        distribution = resolved
        hasResolvedDistribution = true
        applySampleParishPolicy()
    }

    /// Development and TestFlight builds start at the sample parish, Saint
    /// Brigid, labeled Example everywhere. An App Store copy has no samples
    /// at all: it starts with no parish and asks the reader to find theirs,
    /// and any samples left from a TestFlight install are removed.
    private func applySampleParishPolicy() {
        guard hasResolvedDistribution else { return }
        if distribution.showsSampleContent {
            for parish in SampleContent.parishes {
                perform { try parishStore.cache(parish) }
            }
            perform {
                if try parishStore.parishContext().homeParishID == nil {
                    try parishStore.setHomeParish(SampleContent.saintBrigidID)
                }
            }
        } else {
            perform { try parishStore.removeCachedParishes(SampleContent.parishIDs) }
        }
    }

    /// Drops a lapsed visit and records whether one was actually dropped.
    func refreshVisitExpiry(at date: Date = Date()) {
        perform {
            if try parishStore.pruneExpiredVisit(at: date) {
                visitExpiredNotice = true
            }
        }
    }

    // MARK: - Error handling

    /// Runs a **write** triggered by the user, surfacing any failure instead of
    /// discarding it.
    ///
    /// Only call this from an action closure. There is deliberately no
    /// error-recording equivalent for reads: a read happens while SwiftUI is
    /// evaluating a view body, and setting `errorMessage` there would mutate
    /// observable state during view update. Views read with `try?` and render an
    /// empty state instead.
    func perform(_ operation: () throws -> Void) {
        do {
            try operation()
        } catch {
            errorMessage = Self.message(for: error)
        }
    }

    /// Words for a failure, for views that show errors themselves — a sheet
    /// over the root, for instance, where the root's alert cannot appear.
    static func message(for error: any Error) -> String {
        switch error {
        case PracticeEngineError.unknownHabit, ParishContextError.unknownParish:
            "That item could no longer be found. Pull to refresh and try again."
        case PracticeEngineError.saveFailed, ParishContextError.saveFailed:
            "Your change could not be saved. Please try again."
        case ParishContextError.invalidVisit(.endsBeforeItStarts):
            "A visit has to end after it begins. Choose a later end date."
        case ParishContextError.invalidVisit(.visitingHomeParish):
            "This is already your home parish, so there is nothing to visit."
        case AccountStoreError.invalid(.nameRequired):
            "Please enter a name."
        case AccountStoreError.invalid(.nameTooLong):
            "That name is longer than \(AccountValidation.maximumNameLength) characters."
        case AccountStoreError.invalid(.invalidEmail):
            "That email address doesn’t look complete. Check it and try again."
        case AccountStoreError.invalid(.passwordTooShort):
            "Use at least \(AccountValidation.minimumPasswordLength) characters for your password."
        case AccountStoreError.invalid(.passwordTooLong):
            "That password is longer than \(AccountValidation.maximumPasswordLength) characters."
        case AccountStoreError.invalid(.passwordNeedsLetterAndNumber):
            "Use at least one letter and one number in your password."
        case AccountStoreError.alreadySignedIn:
            "Someone is already signed in on this device. Sign out in Account first."
        case AccountStoreError.accountExists:
            "There’s already an account with that email on this device. Sign in instead."
        case AccountStoreError.incorrectCredentials:
            "That email and password don’t match an account on this device."
        case AccountStoreError.credentialStoreFailed:
            "Your password could not be saved securely. Please try again."
        case AccountStoreError.saveFailed:
            "Your change could not be saved. Please try again."
        case PrototypeFeedbackError.easeOutOfRange:
            "Choose an ease from 1 to 5."
        case PrototypeFeedbackError.noteTooLong:
            "That note is longer than \(PrototypeResponse.maximumNoteLength) characters."
        case PrototypeFeedbackError.saveFailed:
            "The response could not be saved. Please try again."
        default:
            "Something went wrong. Please try again."
        }
    }
}

/// Presents `AppEnvironment.errorMessage` as an alert.
struct AndemosErrorAlert: ViewModifier {
    @Bindable var environment: AppEnvironment

    func body(content: Content) -> some View {
        content.alert(
            "Something went wrong",
            isPresented: Binding(
                get: { environment.errorMessage != nil },
                set: { if !$0 { environment.errorMessage = nil } }
            )
        ) {
            Button("OK") { environment.errorMessage = nil }
        } message: {
            Text(environment.errorMessage ?? "")
        }
    }
}

extension View {
    func andemosErrorAlert(_ environment: AppEnvironment) -> some View {
        modifier(AndemosErrorAlert(environment: environment))
    }
}
