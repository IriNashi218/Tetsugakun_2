import Foundation
import Testing
@testable import Tetsugaku

@MainActor
struct DefinitionPromptTests {
    @Test func customWordsHaveOpenQuestions() {
        for mode in AgeMode.allCases {
            let prompt = DefinitionPromptCatalog.prompt(for: "  不自由とは何か？ ", ageMode: mode)
            #expect(prompt.word == "不自由")
            #expect(prompt.choices.isEmpty)
            for question in [prompt.firstQuestion, prompt.openingQuestion, prompt.conflictQuestion, prompt.finalQuestion] {
                #expect(question.contains("「不自由」"))
                #expect(question.hasSuffix("？"))
            }
        }
    }

    @Test func suggestedWordsHaveDedicatedHints() {
        for prompt in DefinitionPromptCatalog.standardPrompts + DefinitionPromptCatalog.preschoolPrompts {
            let found = DefinitionPromptCatalog.prompt(for: prompt.word, ageMode: prompt.ageMode)
            #expect(found.choices == prompt.choices)
            #expect(found.choices.count >= 3)
            #expect(!found.choices.contains(found.undecided))
        }
        let child = DefinitionPromptCatalog.prompt(for: "自由", ageMode: .preschool)
        #expect(child.word == "じゆう")
        #expect(child.choices.contains("じぶんで えらべる"))
    }

    @Test func definitionConversationUsesPreviousReply() throws {
        var chat = DefinitionDialogue(word: "信頼", answer: "弱いところも話せること", ageMode: .juniorHigh, undecided: false)
        #expect(chat.request.previousExchange == nil)
        #expect(chat.request.ageMode == .juniorHigh)
        #expect(chat.request.responseType == .definition)
        #expect(chat.request.firstThought == chat.answer)
        let first = chat.question(from: nil)
        #expect(first.text.contains(chat.answer))
        #expect(!first.generated)
        chat.first = first
        chat.reply = " 友達に失敗を話したとき "
        let request = try JSONDecoder().decode(AIAnalysisRequest.self, from: JSONEncoder().encode(chat.request))
        #expect(request.previousExchange == ThoughtExchange(question: first.text, reply: "友達に失敗を話したとき"))
        chat.followUp = chat.question(from: nil)
        #expect(chat.followUp?.text != first.text)
        #expect(chat.exchanges.count == 1)
        chat.furtherReply = "安心できたこと"
        let entry = DefinitionEntry(word: chat.word, firstDefinition: chat.answer, exampleText: "", dilemmaText: "",
                                    revisedDefinition: "安心して話せること", dialogue: chat.exchanges)
        let saved = try JSONDecoder().decode(DefinitionEntry.self, from: JSONEncoder().encode(entry))
        #expect(saved.dialogue == chat.exchanges)
        #expect(saved.dialogue.count == 2)
        let old = try JSONDecoder().decode(DefinitionEntry.self, from: Data(#"{"reasonText":"以前の理由"}"#.utf8))
        #expect(old.dialogue.isEmpty)
        #expect(old.reasonText == "以前の理由")
    }

    @Test func onlyNewGeneratedQuestionsAreShownAsAI() {
        var chat = DefinitionDialogue(word: "すき", answer: "まだ わからない", ageMode: .preschool, undecided: true)
        var result = AIAnalysisResult.fallback(for: ThemeCatalog.themes[0], ageMode: .preschool)
        #expect(!chat.question(from: result).generated)
        #expect(chat.question(from: nil).text.contains("すき"))
        result.generatedByOpenAI = true
        let question = chat.question(from: result)
        #expect(question.generated)
        chat.first = question
        #expect(!chat.question(from: result).generated)
    }
}
