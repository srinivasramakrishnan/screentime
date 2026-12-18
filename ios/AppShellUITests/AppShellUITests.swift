import XCTest

final class AppShellUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testHomeGridRendersTilesAndBackToTilesRequiresHold() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestResetDefaults"]
        app.launch()

        let farmTile = app.buttons["homeGrid.tile.quiet-farm"]
        let forestTile = app.buttons["homeGrid.tile.forest-friends"]
        let sorterTile = app.buttons["homeGrid.tile.meadow-animal-sorter"]
        XCTAssertTrue(farmTile.waitForExistence(timeout: 5))
        XCTAssertTrue(forestTile.exists)
        XCTAssertTrue(sorterTile.exists)

        // Enter Quiet Farm
        farmTile.tap()
        let backButton = app.buttons["gameHost.backToTilesButton"]
        XCTAssertTrue(backButton.waitForExistence(timeout: 5))

        // Single stray tap must NOT exit the game (PRD AC-3.2)
        backButton.tap()
        XCTAssertTrue(backButton.exists, "Single tap on Back-to-Tiles must not exit the mini-game")

        // Deliberate 600ms+ calm hold exits back to Home Grid
        backButton.press(forDuration: 0.85)
        XCTAssertTrue(farmTile.waitForExistence(timeout: 5))
    }

    func testParentGateRequiresTwoSecondHold() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestResetDefaults"]
        app.launch()

        let parentTrigger = app.buttons["homeGrid.parentGateTrigger"]
        XCTAssertTrue(parentTrigger.waitForExistence(timeout: 5))

        // Single tap must NOT open Parent Panel
        parentTrigger.tap()
        XCTAssertFalse(app.otherElements["parentPanel.root"].exists)

        // 2.0s continuous hold opens Parent Panel
        parentTrigger.press(forDuration: 2.3)
        XCTAssertTrue(app.buttons["parentPanel.doneButton"].waitForExistence(timeout: 5))
    }

    func testCalmBlockerLockAndParentGateUnlock() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestResetDefaults", "-UITestForceBlocker"]
        app.launch()

        XCTAssertTrue(app.staticTexts["All done for now"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["The animals are resting"].exists)

        // Tapping blocker surface does not dismiss
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.staticTexts["All done for now"].exists)

        // Holding Parent Gate for 2.0s opens Parent Panel where parent can reset timer
        let blockerGate = app.buttons["sessionBlocker.parentGateTrigger"]
        XCTAssertTrue(blockerGate.exists)
        blockerGate.press(forDuration: 2.3)

        let resetButton = app.buttons["parentPanel.timerResetButton"]
        XCTAssertTrue(resetButton.waitForExistence(timeout: 5))
        resetButton.tap()
        app.buttons["parentPanel.doneButton"].tap()

        XCTAssertTrue(app.buttons["homeGrid.tile.quiet-farm"].waitForExistence(timeout: 5))
    }
}
