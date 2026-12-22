//
//  OnboardingAndAccountUITests.swift
//  AndemosUITests
//
//  The first-launch flow and email sign-up, each on a fresh in-memory store
//  (`-AndemosUITestingFreshStore`) so no earlier run — an account already made,
//  onboarding already seen — can change the result.
//

import XCTest
import XCUIAutomation

final class OnboardingAndAccountUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launch(_ arguments: [String]) -> XCUIApplication {
        // A seasonal icon left by another run makes iOS show a notice.
        addUIInterruptionMonitor(withDescription: "App icon changed") { alert in
            let ok = alert.buttons["OK"]
            guard ok.exists else { return false }
            ok.tap()
            return true
        }
        let app = XCUIApplication()
        app.launchArguments += ["-AndemosUITesting", "-AndemosUITestingFreshStore"] + arguments
        app.launch()
        return app
    }

    /// Welcome → bishops' conference → home parish → continue without an
    /// account → the app.
    @MainActor
    func testOnboardingReachesTheApp() throws {
        let app = launch(["-AndemosUITestingOnboarding"])

        let begin = app.buttons["onboarding.begin"]
        XCTAssertTrue(begin.waitForExistence(timeout: 10), "Onboarding did not open")
        begin.tap()

        let onTheirOwnDays = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "On their own days")).firstMatch
        XCTAssertTrue(onTheirOwnDays.waitForExistence(timeout: 5), "No bishops' conference choice")
        onTheirOwnDays.tap()
        XCTAssertTrue(onTheirOwnDays.isSelected, "The conference choice did not select")
        app.buttons["onboarding.continue"].tap()

        let holyRedeemer = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Holy Redeemer")).firstMatch
        XCTAssertTrue(holyRedeemer.waitForExistence(timeout: 5), "No parish choices")
        holyRedeemer.tap()
        XCTAssertTrue(holyRedeemer.isSelected, "The parish did not become home")
        app.buttons["onboarding.parishContinue"].tap()

        let withoutAccount = app.buttons["onboarding.withoutAccount"]
        XCTAssertTrue(withoutAccount.waitForExistence(timeout: 5), "No way past the account step")
        withoutAccount.tap()

        XCTAssertTrue(app.buttons["tab.home"].waitForExistence(timeout: 10), "The app did not appear after onboarding")
        XCTAssertFalse(begin.exists, "Onboarding is still showing")
    }

    /// More → Account → Create an account → the profile shows the new name.
    @MainActor
    func testEmailSignUpCreatesAnAccount() throws {
        let app = launch([])

        let more = app.buttons["tab.more"]
        XCTAssertTrue(more.waitForExistence(timeout: 10))
        more.tap()

        let account = app.buttons["more.account"]
        XCTAssertTrue(account.waitForExistence(timeout: 5), "No Account card in More")
        XCTAssertTrue(account.waitForHittable(timeout: 5), "The Account card never became tappable")
        account.tap()

        // The More tab's stack is built on its first visit; a tap that lands
        // while it is still settling can be dropped, so try once more.
        let create = app.buttons["account.createAccount"]
        if !create.waitForExistence(timeout: 4) {
            account.tap()
        }
        XCTAssertTrue(create.waitForExistence(timeout: 5), "No Create an account button")
        create.tap()

        let name = app.textFields["auth.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5), "The create-account page did not open")
        name.tap()
        name.typeText("Teresa Benedicta")

        let email = app.textFields["auth.email"]
        email.tap()
        email.typeText("teresa@example.org")

        // Plain fields under -AndemosUITesting: iOS's strong-password panel would
        // otherwise fill both secure fields itself (see AuthenticationForm).
        let password = app.textFields["auth.password"]
        password.typeSecurely("carmel1942")

        let confirm = app.textFields["auth.confirm"]
        confirm.typeSecurely("carmel1942")

        // Both fields hold the whole password, so the form enables Create.
        let submit = app.buttons["auth.submit"]
        XCTAssertTrue(submit.waitForEnabled(timeout: 5), "Create account stayed disabled — the passwords didn’t match")
        // Return submits the form, so the button never hides behind the keyboard.
        confirm.typeText("\n")

        XCTAssertTrue(app.staticTexts["Teresa Benedicta"].waitForExistence(timeout: 10),
                      "The new profile did not appear in Account")
        XCTAssertTrue(app.buttons["Sign out"].exists, "Signed in, but no way to sign out")
    }
}

private extension XCUIElement {
    /// Types into a field once it has keyboard focus, and checks the field
    /// holds every character, clearing and retrying if anything was lost.
    func typeSecurely(_ text: String) {
        for _ in 0..<3 {
            tap()
            let focused = XCTNSPredicateExpectation(predicate: NSPredicate(format: "hasKeyboardFocus == true"), object: self)
            _ = XCTWaiter().wait(for: [focused], timeout: 3)
            // Let the keyboard finish switching layouts.
            RunLoop.current.run(until: Date().addingTimeInterval(0.6))
            if let current = value as? String, !current.isEmpty, current != placeholderValue {
                typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
            }
            typeText(text)
            if (value as? String)?.count == text.count { return }
        }
    }

    func waitForEnabled(timeout: TimeInterval) -> Bool {
        let predicate = NSPredicate(format: "exists == true AND enabled == true")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: self)
        return XCTWaiter().wait(for: [expectation], timeout: timeout) == .completed
    }

    /// Waits until the element exists and can receive a tap.
    func waitForHittable(timeout: TimeInterval) -> Bool {
        let predicate = NSPredicate(format: "exists == true AND hittable == true")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: self)
        return XCTWaiter().wait(for: [expectation], timeout: timeout) == .completed
    }
}
