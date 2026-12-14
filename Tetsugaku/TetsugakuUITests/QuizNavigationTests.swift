import XCTest

@MainActor
final class QuizNavigationTests: XCTestCase {
    func testNextLesson() {
        checkTransition(child: false)
    }

    func testNextPreschoolLesson() {
        checkTransition(child: true)
    }

    private func checkTransition(child: Bool) {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["-selectedAgeMode", child ? "preschool" : "juniorHigh", "-aiProviderType", "mock"]
        app.launch()

        func tap(_ label: String) {
            let button = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", label)).firstMatch
            for _ in 0..<3 {
                if button.waitForExistence(timeout: 2) && button.isHittable { break }
                app.swipeUp()
            }
            XCTAssertTrue(button.isHittable, label)
            button.tap()
        }

        let learn = child ? "まなぶ" : "学ぶ"
        tap(learn)
        let learnTitle = app.navigationBars[child ? "のぞいてみる" : "考えをのぞく"]
        if !learnTitle.waitForExistence(timeout: 3) && app.buttons[learn].exists {
            tap(learn)
        }
        XCTAssertTrue(learnTitle.waitForExistence(timeout: 5))
        tap(child ? "かんがえる クイズ" : "なぜ？で遊ぶクイズ")
        tap(child ? "ともだちと やさしさ" : "はじめての哲学")
        tap("スタート！")
        let count = child ? 3 : 5
        let choice = app.buttons.matching(identifier: "quiz.choice").firstMatch
        for index in 1...count {
            XCTAssertTrue(app.staticTexts["\(index) / \(count)"].waitForExistence(timeout: 5))
            XCTAssertTrue(choice.waitForExistence(timeout: 5))
            choice.tap()
            if index == count {
                tap(child ? "けっかを みる" : "結果を見る")
            } else {
                tap(child ? "つぎへ" : "次の問題へ")
            }
        }
        tap(child ? "つぎの れっすんへ" : "次のレッスンへ")
        let next = child ? "ほんとうと うそ" : "AIを疑う力"
        XCTAssertTrue(app.staticTexts[next].waitForExistence(timeout: 5))
        tap("スタート！")
        XCTAssertTrue(app.navigationBars[next].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["1 / \(count)"].waitForExistence(timeout: 5))
        XCTAssertTrue(choice.waitForExistence(timeout: 5))
    }
}
