import XCTest

final class CalmPlayDemoUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testCalmPlayStage3Walkthrough() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestResetDefaults"]
        app.launch()

        // 1. Home Grid: confirm all 3 Stage 3 tiles render calmly
        let farmTile = app.buttons["homeGrid.tile.quiet-farm"]
        let forestTile = app.buttons["homeGrid.tile.forest-friends"]
        let sorterTile = app.buttons["homeGrid.tile.meadow-animal-sorter"]
        XCTAssertTrue(farmTile.waitForExistence(timeout: 5))
        XCTAssertTrue(forestTile.exists)
        XCTAssertTrue(sorterTile.exists)
        pause(1.2)

        // 2. Quiet Farm 2.0 (Feed & Wonder + Purposeful Tractor)
        farmTile.tap()
        let backButton = app.buttons["gameHost.backToTilesButton"]
        XCTAssertTrue(backButton.waitForExistence(timeout: 5))
        pause(0.8)

        tapIfPresent(app, identifier: "quietFarm.barnButton", pauseAfter: 0.7)
        // Feed Hay -> Cow -> Milk Pail
        tapIfPresent(app, identifier: "quietFarm.feed.hay", pauseAfter: 0.4)
        tapIfPresent(app, identifier: "quietFarm.animal.cow", pauseAfter: 0.9)
        tapIfPresent(app, identifier: "quietFarm.milkPail", pauseAfter: 0.7)
        // Feed Grain -> Hen -> Egg -> Hatch Baby Chick
        tapIfPresent(app, identifier: "quietFarm.feed.grain", pauseAfter: 0.4)
        tapIfPresent(app, identifier: "quietFarm.animal.hen", pauseAfter: 0.9)
        tapIfPresent(app, identifier: "quietFarm.egg", pauseAfter: 1.0)
        // Feed Clover -> Sheep -> Wool -> Tractor
        tapIfPresent(app, identifier: "quietFarm.feed.clover", pauseAfter: 0.4)
        tapIfPresent(app, identifier: "quietFarm.animal.sheep", pauseAfter: 0.9)
        tapIfPresent(app, identifier: "quietFarm.tractor", pauseAfter: 0.9)

        backButton.press(forDuration: 0.85)
        XCTAssertTrue(forestTile.waitForExistence(timeout: 5))
        pause(0.8)

        // 3. Forest Friends 2.0 (Peek-a-Boo Clues, Chunky Acorns, Sun <-> Moon Twilight)
        forestTile.tap()
        XCTAssertTrue(backButton.waitForExistence(timeout: 5))
        pause(0.8)

        tapIfPresent(app, identifier: "forestFriends.fox", pauseAfter: 0.7)
        tapIfPresent(app, identifier: "forestFriends.bear", pauseAfter: 0.7)
        tapIfPresent(app, identifier: "forestFriends.deer", pauseAfter: 0.7)
        tapIfPresent(app, identifier: "forestFriends.acorn.0", pauseAfter: 0.6)
        tapIfPresent(app, identifier: "forestFriends.acorn.1", pauseAfter: 0.6)
        tapIfPresent(app, identifier: "forestFriends.acorn.2", pauseAfter: 0.8)
        // Switch Day -> Cozy Twilight & tap waking Owl + Firefly
        tapIfPresent(app, identifier: "forestFriends.skyToggle", pauseAfter: 1.0)
        tapIfPresent(app, identifier: "forestFriends.owl", pauseAfter: 0.8)
        tapIfPresent(app, identifier: "forestFriends.firefly.0", pauseAfter: 0.9)

        backButton.press(forDuration: 0.85)
        XCTAssertTrue(sorterTile.waitForExistence(timeout: 5))
        pause(0.8)

        // 4. Meadow Animal Sorter 2.0 (Board 1 Animal Homes -> Next Board -> Board 2 Favorite Foods)
        sorterTile.tap()
        XCTAssertTrue(backButton.waitForExistence(timeout: 5))
        pause(0.8)

        let board1Pairs: [(piece: String, target: String)] = [
            ("meadowAnimalSorter.piece.barn", "meadowAnimalSorter.target.barn"),
            ("meadowAnimalSorter.piece.treeHollow", "meadowAnimalSorter.target.treeHollow"),
            ("meadowAnimalSorter.piece.pond", "meadowAnimalSorter.target.pond"),
            ("meadowAnimalSorter.piece.burrow", "meadowAnimalSorter.target.burrow")
        ]

        for pair in board1Pairs {
            tapIfPresent(app, identifier: pair.piece, pauseAfter: 0.4)
            tapIfPresent(app, identifier: pair.target, pauseAfter: 0.8)
        }

        let nextBoardButton = app.buttons["meadowAnimalSorter.nextBoardButton"]
        XCTAssertTrue(nextBoardButton.waitForExistence(timeout: 5))
        pause(1.2)
        nextBoardButton.tap()
        pause(1.2)

        backButton.press(forDuration: 0.85)
        let parentTrigger = app.buttons["homeGrid.parentGateTrigger"]
        XCTAssertTrue(parentTrigger.waitForExistence(timeout: 5))
        pause(0.8)

        // 5. Parent Gate Preview
        parentTrigger.press(forDuration: 2.3)
        let doneButton = app.buttons["parentPanel.doneButton"]
        XCTAssertTrue(doneButton.waitForExistence(timeout: 5))
        pause(1.2)

        doneButton.tap()
        XCTAssertTrue(farmTile.waitForExistence(timeout: 5))
        pause(0.8)
    }

    // MARK: - Helpers

    private func pause(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }

    private func tapIfPresent(
        _ app: XCUIApplication,
        identifier: String,
        timeout: TimeInterval = 3,
        pauseAfter: TimeInterval = 0.8
    ) {
        let button = app.buttons[identifier]
        if button.exists {
            button.tap()
            pause(pauseAfter)
            return
        }

        let anyElement = app.descendants(matching: .any)[identifier]
        if anyElement.waitForExistence(timeout: timeout) {
            anyElement.tap()
            pause(pauseAfter)
        }
    }
}
