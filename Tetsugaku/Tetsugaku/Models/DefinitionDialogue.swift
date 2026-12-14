import Foundation

struct DefinitionDialogue {
    struct Question {
        let text: String
        let generated: Bool
    }

    let word: String
    let answer: String
    let ageMode: AgeMode
    let undecided: Bool
    var first: Question?
    var reply = ""
    var followUp: Question?
    var furtherReply = ""

    var exchanges: [ThoughtExchange] {
        [(first, reply), (followUp, furtherReply)].compactMap { question, answer in
            let text = answer.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let question, !text.isEmpty else { return nil }
            return ThoughtExchange(question: question.text, reply: text)
        }
    }

    var request: AIAnalysisRequest {
        let prompt = DefinitionPromptCatalog.prompt(for: word, ageMode: ageMode)
        let focus = undecided
            ? "まだ意味が浮かばなくても答えられる、身近な場面の短い問い"
            : "答えの中の言葉を手がかりに、身近な場面を一つ想像できる短い問い"
        let guidance = first == nil
            ? "\(focus)。一言で答えられるように、例外や仮定の条件を加えず、30字程度で聞く"
            : "直前の返答から、大切にしたいことに気づける短い問いを一つ"
        return AIAnalysisRequest(
            themeTitle: "ことばの定義「\(word)」",
            themeQuestion: "\(prompt.firstQuestion)（\(guidance)。理由やきっかけは求めない）",
            responseType: .definition, ageMode: ageMode, position: nil,
            firstThought: answer, reason: "", confidenceLevel: 0,
            previousExchange: exchanges.first
        )
    }

    var simpleQuestion: Question {
        let child = ageMode == .preschool
        let text: String
        if undecided {
            text = child ? "「\(word)」って きくと、なにが うかぶ？"
                         : "「\(word)」と聞いて、最初に思い浮かぶ人や場面はありますか？"
        } else if answer.count <= 28 {
            text = child ? "「\(answer)」って、たとえば どんな ときかな？"
                         : "「\(answer)」って、たとえばどんなときですか？"
        } else {
            text = child ? "いまの おはなしを えに かくなら、どんな えかな？"
                         : "今の答えを一枚の絵にするなら、どんな場面を描きますか？"
        }
        return Question(text: text, generated: false)
    }

    func question(from result: AIAnalysisResult?) -> Question {
        let prompt = DefinitionPromptCatalog.prompt(for: word, ageMode: ageMode)
        if let result, result.generatedByOpenAI {
            let text = result.deepeningQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
            let marks = text.filter { $0 == "？" || $0 == "?" }
            if !text.isEmpty, text.count <= (first == nil ? 55 : 80), marks.count <= 1,
               text != first?.text, text != prompt.firstQuestion, text != prompt.conflictQuestion,
               !text.contains("きっかけ"), !text.contains("そう考えた理由") {
                return Question(text: text, generated: true)
            }
        }

        if first == nil { return simpleQuestion }
        let text = ageMode == .preschool ? "その おはなしで、いちばん だいじなのは どこかな？"
            : "今の話の中で、これだけは欠かせないと思うことは何ですか？"
        return Question(text: text, generated: false)
    }
}
