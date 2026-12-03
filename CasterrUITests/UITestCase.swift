import XCTest

/// The base class of the UI tests, with the steps they share. Most tests need network, because they follow real
/// public feeds.
class UITestCase: XCTestCase {
    /// Planet Money.
    let feed = "https://feeds.npr.org/510289/podcast.xml"
    /// The Indicator from Planet Money.
    let indicatorFeed = "https://feeds.npr.org/510325/podcast.xml"
    /// Up First.
    let upFirstFeed = "https://feeds.npr.org/510318/podcast.xml"
    var app: XCUIApplication!

    /// Waits for Apple's top shows. Its chart fails now and then, so this taps Try Again a few times.
    @MainActor
    func waitForTopShows() -> Bool {
        for _ in 0..<4 {
            // Plain text, or a menu outside the United States.
            let heading = app.descendants(matching: .any).matching(
                NSPredicate(format: "label BEGINSWITH 'Popular now'")
            ).firstMatch
            if heading.waitForExistence(timeout: 25) { return true }
            let retry = app.buttons["Try Again"]
            guard retry.exists else { return false }
            retry.tap()
        }
        return false
    }

    @MainActor
    func subscribe(to address: String) {
        openAddMenu()
        app.buttons["Add by Feed Address"].tap()
        let field = app.textFields["feedAddress"]
        field.tap()
        field.typeText(address)
        app.navigationBars["Add Show"].buttons["Follow"].tap()
    }

    /// Follows each feed in turn, and waits for each Add Show sheet to close.
    @MainActor
    func follow(_ feeds: [String]) {
        for address in feeds {
            subscribe(to: address)
            XCTAssertTrue(app.navigationBars["Add Show"].waitForNonExistence(timeout: 30))
        }
    }

    /// Adds the show page's first `count` episodes to the Queue with a swipe.
    @MainActor
    func queue(_ count: Int) {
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

    /// Closes a control sheet by tapping above it.
    @MainActor
    func closeSheet() {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15)).tap()
    }

    /// Opens the Shows tab's Add menu. Right after launch the tab can still be loading, and then the first tap
    /// doesn't open the menu, so this taps again.
    @MainActor
    func openAddMenu() {
        let add = app.navigationBars["Shows"].buttons["Add"]
        XCTAssertTrue(add.waitForExistence(timeout: 10), "no Add button")
        for _ in 0..<3 {
            add.tap()
            if app.buttons["Add by Feed Address"].waitForExistence(timeout: 3) { return }
        }
        XCTFail("the Add menu didn't open")
    }

    @MainActor
    /// Taps the open menu's choice named `title`, with or without its explanation after it.
    func choose(_ title: String) {
        let predicate = NSPredicate(format: "label == %@ OR label BEGINSWITH %@", title, title + ", ")
        let choice = app.buttons.matching(predicate).firstMatch
        XCTAssertTrue(choice.waitForExistence(timeout: 5), "no \(title) in the menu")
        choice.tap()
    }

    @MainActor
    func snapshot(_ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}

extension XCUIElement {
    /// Waits until the element's accessibility value reads `value`.
    @MainActor
    func waitForValue(_ value: String, timeout: TimeInterval = 5) -> Bool {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", value), object: self)
        return XCTWaiter().wait(for: [expectation], timeout: timeout) == .completed
    }

    /// Opens an episode row's action line and taps Play.
    @MainActor
    func playFromRow() {
        tap()
        let play = XCUIApplication().buttons["rowPlay"]
        XCTAssertTrue(play.waitForExistence(timeout: 5), "no Play in the row's line")
        play.tap()
    }
}
