import Foundation
import Testing
@testable import Tetsugaku

@MainActor
struct ValueReflectionTests {
    private func session(_ reflection: ValueReflection?) -> ThinkingSession {
        ThinkingSession(
            themeId: UUID(), themeTitle: "幸せとは何か？", themeQuestion: "幸せとは何か？",
            firstThought: "友達といる時間", reason: "安心するから", confidenceLevel: 3,
            rootValueText: "以前の分析", rootAssumptionText: "", missingPerspectiveText: "",
            closeViewText: "", differentViewText: "", oppositeViewText: "",
            suspiciousAIAnswer: "", suspiciousAISelectedPoints: [], suspiciousExplanation: "",
            finalThought: "一人の時間もいい", changedPoint: "", noticedPoint: "気づき",
            isFavorite: true, dialogue: reflection == nil ? nil : [
                ThoughtExchange(question: "どんなところが好き？", reply: "安心できるところ"),
                ThoughtExchange(question: "一人ならどう？", reply: "安心できることもある")
            ], valueReflection: reflection
        )
    }

    @Test func ownWordsBecomeFruit() throws {
        let original = session(.discovered("  安心できること  "))
        let saved = try JSONDecoder().decode(ThinkingSession.self, from: JSONEncoder().encode(original))
        #expect(saved.dialogue == original.dialogue)
        #expect(saved.discoveredValue == "安心できること")
        let trees = ThoughtTreeClusterBuilder.make(sessions: [saved], definitions: [])
        #expect(trees[0].fruits.map(\.text) == ["安心できること"])
        #expect(trees[0].fruits.first?.reference == .session(saved.id))
        #expect(trees[0].leaves.first?.text == "一人の時間もいい")
        #expect(trees[0].growthState(season: .spring).visibleFruitCount == 1)
        #expect(trees[2].fruits.first?.kind == .value)
    }

    @Test func openQuestionsRemainLeaves() throws {
        for status in [ValueReflection.notFound, .exploring, .discovered("  ")] {
            let saved = try JSONDecoder().decode(ThinkingSession.self, from: JSONEncoder().encode(session(status)))
            #expect(saved.valueReflection == status)
            #expect(saved.discoveredValue == nil)
            let trees = ThoughtTreeClusterBuilder.make(sessions: [saved], definitions: [])
            #expect(trees[0].leaves.count == 1)
            #expect(trees.allSatisfy { $0.fruits.isEmpty })
            let growth = ThoughtTreeGrowthState.make(sessions: [saved, saved], definitions: [], season: .spring)
            #expect(growth.visibleFruitCount == 0)
        }
    }

    @Test func previousRecordsKeepTheirFruit() throws {
        let data = try JSONEncoder().encode(session(nil))
        let saved = try JSONDecoder().decode(ThinkingSession.self, from: data)
        #expect(saved.valueReflection == nil)
        #expect(saved.dialogue == nil)
        #expect(saved.discoveredValue == nil)
        #expect(saved.bearsFruit)
        let trees = ThoughtTreeClusterBuilder.make(sessions: [saved], definitions: [])
        #expect(trees[0].fruits.first?.text == saved.finalThought)
    }

    @Test func preparedHintsDoNotAssignValues() {
        for theme in ThemeCatalog.themes {
            let hints = AIAnalysisResult.fallback(for: theme, ageMode: theme.ageMode)
            #expect(hints.rootValueText.isEmpty && hints.rootAssumptionText.isEmpty)
            #expect(hints.followUp(for: theme) == theme.shakeQuestion)
            #expect(hints.differentViewText == theme.differentViewText)
        }
    }

    @Test func dialogueOnlySentWhenRequested() throws {
        let draft = ThinkingSessionDraft(theme: ThemeCatalog.themes[0], ageMode: .preschool,
            firstThought: "じぶんで えらぶ", reason: "うれしいから", confidenceLevel: 3,
            answerState: .freeInput, dialogue: [ThoughtExchange(question: "いつ？", reply: "きのう")])
        #expect(draft.analysisRequest.position == nil)
        #expect(draft.analysisRequest.previousExchange == nil)
        var request = draft.analysisRequest
        request.previousExchange = draft.dialogue.first
        let decoded = try JSONDecoder().decode(AIAnalysisRequest.self, from: JSONEncoder().encode(request))
        #expect(decoded.previousExchange == draft.dialogue.first)
    }
}
