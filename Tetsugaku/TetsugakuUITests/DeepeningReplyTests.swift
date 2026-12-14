import XCTest

final class DeepeningReplyTests: XCTestCase {
    @MainActor
    func testReturnKeepsBothReplies() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["-selectedAgeMode", "juniorHigh", "-aiProviderType", "mock"]
        app.launch()
        let theme = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "今月のテーマ")).firstMatch
        XCTAssertTrue(theme.waitForExistence(timeout: 15))
        theme.tap()
        let thought = app.textViews.element(boundBy: 0)
        XCTAssertTrue(thought.waitForExistence(timeout: 5))
        thought.tap()
        thought.typeText("friends")
        let reason = app.textViews.element(boundBy: 1)
        XCTAssertTrue(reason.waitForExistence(timeout: 5))
        reason.tap()
        reason.typeText("relaxed")
        app.buttons["次へ"].tap()

        let first = app.textViews["deepening.reply"]
        XCTAssertTrue(first.waitForExistence(timeout: 8))
        first.tap()
        first.typeText("first\nsecond")
        XCTAssertEqual(first.value as? String, "first\nsecond")
        let more = app.buttons["もう一歩、考えてみる"]
        if !more.isHittable { app.swipeUp() }
        more.tap()
        let followUp = app.textViews["deepening.followUpReply"]
        XCTAssertTrue(followUp.waitForExistence(timeout: 5))
        followUp.tap()
        followUp.typeText("third\nfourth")
        XCTAssertEqual(followUp.value as? String, "third\nfourth")
        XCTAssertEqual(first.value as? String, "first\nsecond")
    }
}
