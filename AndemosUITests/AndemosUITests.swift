//
//  AndemosUITests.swift
//  AndemosUITests
//
//  Created by Jacob Ignatius Lain on 10/14/26.
//
//  A single launch smoke test. The template's launch-performance test was
//  removed because it relaunches the app repeatedly and made every test run
//  slow without checking anything about Andemos itself.
//

import XCTest
import XCUIAutomation

final class AndemosUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Launches once, confirms each tab can be reached, that every tab but
    /// Home has a back button to Home and no gear in its navigation bar, that More holds the account,
    /// the calendar, Quiet Mode, Mass Mode, and Settings, that Settings holds
    /// Prototype testing, and that the product charter can be found in More ›
    /// Settings › About Andemos. `-AndemosUITesting` starts past onboarding.
    @MainActor
    func testEveryTabOpensAndCharterIsReachable() throws {
        // If an earlier run left a seasonal icon in place, iOS confirms the
        // change back with a system notice; dismiss it rather than stall on it.
        addUIInterruptionMonitor(withDescription: "App icon changed") { alert in
            let ok = alert.buttons["OK"]
            guard ok.exists else { return false }
            ok.tap()
            return true
        }

        let app = XCUIApplication()
        // No animations: XCTest need not wait for the tab bar's spring or the
        // glass morphs to settle, which keeps the run fast and steady.
        app.launchArguments.append("-AndemosUITesting")
        app.launch()

        for identifier in ["home", "practice", "parish", "give", "learn", "more"] {
            let tab = app.buttons["tab.\(identifier)"]
            XCTAssertTrue(tab.waitForExistence(timeout: 5), "Missing tab: \(identifier)")
            tab.tap()
            XCTAssertTrue(tab.isSelected, "Tab did not select: \(identifier)")
            XCTAssertFalse(app.navigationBars.buttons["Settings"].exists,
                           "The \(identifier) tab still has a Settings button in its navigation bar")
            // A tab's first screen has no system back button (that would
            // mean a second navigation controller around it). Every tab but
            // Home has one way back: the Home button.
            XCTAssertFalse(app.navigationBars.buttons["BackButton"].exists,
                           "The \(identifier) tab opens with a system back button")
            XCTAssertEqual(app.buttons["tab.backToHome"].exists, identifier != "home",
                           "The \(identifier) tab's back button to Home is missing or misplaced")
        }

        // More: the account first, then every other destination and the modes.
        XCTAssertTrue(app.descendants(matching: .any)["Account"].firstMatch.waitForExistence(timeout: 5),
                      "Missing Account in More")
        for row in ["Calendar", "Quiet Mode", "Mass Mode", "Settings"] {
            let element = startingWith(row, in: app)
            XCTAssertTrue(scrollIntoClearView(element, in: app), "Missing \(row) in More")
        }

        let settings = startingWith("Settings", in: app)
        XCTAssertTrue(scrollIntoClearView(settings, in: app))
        settings.tap()

        // Observers reach the usability tools from Settings.
        let testingPane = startingWith("Test with users", in: app)
        XCTAssertTrue(scrollIntoClearView(testingPane, in: app), "Test with users not found in Settings")
        testingPane.tap()
        XCTAssertTrue(app.navigationBars["Test with users"].waitForExistence(timeout: 5),
                      "Prototype testing did not open")
        let back = app.navigationBars["Test with users"].buttons["BackButton"]
        XCTAssertTrue(back.waitForExistence(timeout: 5), "No way back from Prototype testing")
        back.tap()

        // The pane row's label combines its title and subtitle, so match the start.
        let aboutPane = startingWith("About Andemos", in: app)
        XCTAssertTrue(scrollIntoClearView(aboutPane, in: app), "About Andemos not found in Settings")
        aboutPane.tap()

        let charterLink = app.buttons["Why Andemos works the way it does"].firstMatch
        XCTAssertTrue(charterLink.waitForExistence(timeout: 5), "Charter link not found in About Andemos")
        charterLink.tap()
        XCTAssertTrue(app.navigationBars["Charter"].waitForExistence(timeout: 5),
                      "Charter did not open")
    }

    /// The navigation bar slides away on scrolling down a long page and
    /// stays away on a small scroll back up, with a floating back button in
    /// its place; back at the top, the bar and its Home button return. The
    /// floating button goes to Home from a tab's first screen.
    @MainActor
    func testBarStaysHiddenUntilTheTopWithAFloatingBackButton() throws {
        let app = XCUIApplication()
        app.launchArguments.append("-AndemosUITesting")
        app.launch()

        let learn = app.buttons["tab.learn"]
        XCTAssertTrue(learn.waitForExistence(timeout: 5))
        learn.tap()

        let barHome = app.buttons["tab.backToHome"]
        let floatingBack = app.buttons["floating.back"]
        XCTAssertTrue(barHome.waitForExistence(timeout: 5), "Learn opens without its Home button")
        XCTAssertFalse(floatingBack.exists, "The floating back button shows with the bar")

        // Down the page: the bar goes, the floating button comes.
        app.swipeUp()
        app.swipeUp()
        XCTAssertTrue(barHome.waitForNonExistence(timeout: 5), "The bar did not hide on scrolling down")
        XCTAssertTrue(floatingBack.waitForExistence(timeout: 5), "No floating back button while the bar is hidden")
        XCTAssertEqual(floatingBack.label, "Back to Home")

        // A little way back up, mid-page: the bar stays away.
        let window = app.windows.firstMatch
        let from = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        let to = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.55))
        from.press(forDuration: 0.05, thenDragTo: to, withVelocity: .slow, thenHoldForDuration: 0.2)
        XCTAssertFalse(barHome.exists, "The bar came back on a small scroll up, mid-page")
        XCTAssertTrue(floatingBack.exists, "The floating back button went away mid-page")

        // Back at the top: the bar and its Home button return.
        for _ in 0..<6 where !barHome.exists {
            app.swipeDown()
        }
        XCTAssertTrue(barHome.waitForExistence(timeout: 5), "The bar did not return at the top")
        XCTAssertTrue(floatingBack.waitForNonExistence(timeout: 5), "The floating back button stayed with the bar")

        // Down again, and the floating button goes Home.
        app.swipeUp()
        app.swipeUp()
        XCTAssertTrue(floatingBack.waitForExistence(timeout: 5))
        floatingBack.tap()
        XCTAssertTrue(app.buttons["tab.home"].isSelected, "The floating back button did not go to Home")
    }

    /// The first control whose label starts with `text` — list rows combine a
    /// title and its subtitle into one label.
    private func startingWith(_ text: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@ AND (elementType == %d OR elementType == %d OR elementType == %d)",
                                  text, XCUIElement.ElementType.button.rawValue,
                                  XCUIElement.ElementType.switch.rawValue, XCUIElement.ElementType.cell.rawValue))
            .firstMatch
    }

    /// Scrolls until the element is on screen and above the floating tab bar,
    /// which `isHittable` alone does not account for. A handful of swipes is
    /// enough for any list in Andemos; more would only mean the element is missing.
    private func scrollIntoClearView(_ element: XCUIElement, in app: XCUIApplication) -> Bool {
        let window = app.windows.firstMatch
        let clearBottom = window.frame.maxY - 110
        for _ in 0..<8 {
            if element.exists, element.isHittable, element.frame.maxY < clearBottom { return true }
            app.swipeUp()
        }
        return element.exists && element.isHittable && element.frame.maxY < clearBottom
    }
}
