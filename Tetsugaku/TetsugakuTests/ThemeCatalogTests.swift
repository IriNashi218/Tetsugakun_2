import Testing
@testable import Tetsugaku

@MainActor
struct ThemeCatalogTests {
    @Test func fixedChoices() {
        let themes = ThemeCatalog.themes
        #expect(themes.count == 42)
        #expect(Set(themes.map(\.id)).count == 42)
        #expect(themes.filter { $0.ageMode == .preschool }.count == 9)
        for theme in themes {
            let answers = theme.intuitionChoices
            #expect(answers.count == (theme.ageMode == .preschool ? 3 : 4))
            #expect(Set(answers).count == answers.count)
            #expect(theme.question == theme.title)
            #expect(theme.positionOptions == answers)
            #expect(theme.responseType != .openEnded)
            #expect(!theme.shakeQuestion.isEmpty)
            for answer in answers {
                #expect(!answer.isEmpty)
                #expect(!ThinkingAnswerState.isUndecidedOption(answer))
                #expect(answer != ThinkingAnswerState.otherLabel(for: theme.ageMode))
            }
        }
    }

    @Test func customQuestionKeepsFreeInput() throws {
        let theme = try #require(PhilosophyTheme.customQuestion("自由とは何か？", ageMode: .juniorHigh))
        #expect(theme.intuitionChoices.isEmpty)
        #expect(theme.responseType == .openEnded)
    }

    @Test func followUpUsesActualSource() throws {
        let theme = try #require(ThemeCatalog.themes.first)
        var result = AIAnalysisResult.fallback(for: theme, ageMode: theme.ageMode)
        #expect(result.followUp(for: theme) == theme.shakeQuestion)
        result.generatedByOpenAI = true
        #expect(result.followUp(for: theme) == result.deepeningQuestion)
        #expect(AIAnalysisResult.undecided(for: theme, ageMode: theme.ageMode).followUp(for: theme) == theme.shakeQuestion)
    }
}
