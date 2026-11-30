import XCTest

final class UnfollowTests: UITestCase {
    /// Unfollow and Remove takes the show's queued episodes out of the Queue, from a Shows tile and from the show page.
    @MainActor
    func testUnfollowAndRemove() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-hasSeenTip.inboxCardSwipe", "YES", "-hasSeenOnboarding", "YES"]
        app.launch()

        app.tabBars.buttons["Shows"].tap()
        for address in [feed, "https://feeds.npr.org/510325/podcast.xml"] {
            subscribe(to: address)
            XCTAssertTrue(app.navigationBars["Add Show"].waitForNonExistence(timeout: 30))
        }

        // From a tile: queue 2 Planet Money episodes, then unfollow and remove them.
        let tile = app.buttons["Planet Money, NPR"]
        XCTAssertTrue(tile.waitForExistence(timeout: 30))
        tile.tap()
        queue(2)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        tile.press(forDuration: 1.2)
        app.buttons["Unfollow"].tap()
        XCTAssertTrue(app.staticTexts["2 of its episodes are in your Queue."].waitForExistence(timeout: 5))
        snapshot("27 Unfollow And Remove")
        app.buttons["Unfollow and Remove"].tap()
        XCTAssertTrue(tile.waitForNonExistence(timeout: 5), "Unfollow didn't remove the tile")
        assertQueueEmpty()

        // From the show page: one queued episode, and the question says so.
        app.tabBars.buttons["Shows"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'The Indicator'")).firstMatch.tap()
        queue(1)
        app.buttons["followShow"].tap()
        XCTAssertTrue(app.staticTexts["1 of its episodes is in your Queue."].waitForExistence(timeout: 5))
        app.buttons["Unfollow and Remove"].tap()
        XCTAssertTrue(app.buttons["Follow"].waitForExistence(timeout: 5), "the page lost Follow after unfollowing")
        assertQueueEmpty()
    }

    /// Adds the show page's first `count` episodes to the Queue with a swipe.
    @MainActor
    private func queue(_ count: Int) {
        let episodes = app.buttons.matching(identifier: "episode")
        XCTAssertTrue(episodes.firstMatch.waitForExistence(timeout: 10))
        // Scroll a little so the rows sit above the floating up-next bar, which a swipe would otherwise tap.
        let list = app.collectionViews.firstMatch
        list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
            .press(forDuration: 0, thenDragTo: list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.42)))
        let add = app.buttons["Add to Queue"]
        for index in 0..<count {
            // A swipe right after the last one's animation can miss, so it tries once more.
            for _ in 0..<2 where !add.exists {
                episodes.element(boundBy: index).swipeRight()
                _ = add.waitForExistence(timeout: 3)
            }
            add.tap()
            XCTAssertTrue(add.waitForNonExistence(timeout: 3))
        }
        XCTAssertTrue(
            app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Queued'")).firstMatch.waitForExistence(
                timeout: 5))
    }

    @MainActor
    private func assertQueueEmpty() {
        app.tabBars.buttons["Queue"].tap()
        XCTAssertTrue(
            app.buttons.matching(identifier: "queueItem").firstMatch.waitForNonExistence(timeout: 5),
            "the show's episodes stayed in the Queue")
    }
}
