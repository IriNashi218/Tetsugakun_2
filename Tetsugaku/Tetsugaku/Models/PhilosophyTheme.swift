import Foundation

//哲学テーマ
struct PhilosophyTheme: Identifiable {
    let id: UUID
    let title: String
    let shortDescription: String
    let question: String
    let step1Question: String
    let step2Question: String
    let step3Question: String
    let step4Question: String
    let ageGroup: String
    let category: String
    let rootValueText: String
    let rootAssumptionText: String
    let missingPerspectiveText: String
    let closeViewText: String
    let differentViewText: String
    let oppositeViewText: String
    let suspiciousAIAnswer: String
    let suspiciousPointOptions: [String]
    let suspiciousExplanation: String
    let responseType: QuestionResponseType
    let positionOptions: [String]
    let openingHook: String
    let intuitionQuestion: String
    let intuitionChoices: [String]
    let reasonQuestion: String
    let shakeQuestion: String
    let finalQuestion: String
    
    var ageMode: AgeMode { AgeMode(ageGroup: ageGroup) }
    
    init(
        id: UUID = UUID(),
        title: String,
        shortDescription: String,
        prompt: PhilosophyThemePrompt,
        step1Question: String,
        step2Question: String,
        step3Question: String,
        step4Question: String,
        ageGroup: String,
        category: String,
        rootValueText: String = "そう考えたとき、何を一番大切にしていましたか？",
        rootAssumptionText: String = "当たり前だと思っていたことはありますか？",
        missingPerspectiveText: String = "立場が変わっても、同じ答えを選びますか？",
        closeViewText: String = "自分の考えにぴったり合う出来事はありますか？",
        differentViewText: String = "友達なら、どんなところに注目するでしょうか？",
        oppositeViewText: String = "反対の意見を持つ人には、どんな理由があるでしょうか？",
        suspiciousAIAnswer: String = "この問いには、だれにでも当てはまる正解が一つだけあります。",
        suspiciousPointOptions: [String] = ["根拠が示されていない", "例外を考えていない", "一つの正解だと決めつけている"],
        suspiciousExplanation: String = "「だれにでも」と言えるのはなぜでしょう？　一人でも当てはまらない人がいたら、この答えをどう書き直しますか？"
    ) {
        self.id = id
        self.title = title
        self.shortDescription = shortDescription
        self.question = title
        self.step1Question = step1Question
        self.step2Question = step2Question
        self.step3Question = step3Question
        self.step4Question = step4Question
        self.ageGroup = ageGroup
        self.category = category
        self.rootValueText = rootValueText
        self.rootAssumptionText = rootAssumptionText
        self.missingPerspectiveText = missingPerspectiveText
        self.closeViewText = closeViewText
        self.differentViewText = differentViewText
        self.oppositeViewText = oppositeViewText
        self.suspiciousAIAnswer = suspiciousAIAnswer
        self.suspiciousPointOptions = suspiciousPointOptions
        self.suspiciousExplanation = suspiciousExplanation
        let child = AgeMode(ageGroup: ageGroup) == .preschool
        self.responseType = prompt.type
        self.positionOptions = prompt.choices
        self.openingHook = prompt.openingHook
        self.intuitionChoices = prompt.choices
        self.intuitionQuestion = prompt.choices.isEmpty
            ? (child ? "おもいついたことを かいてみよう" : "自分の考えを書いてみよう")
            : (child ? "どれが いちばん ちかいかな？" : "今の考えに一番近いものを選んでください")
        self.reasonQuestion = child ? "どうして そう おもったの？" : "そう考えたのはなぜですか？"
        self.shakeQuestion = prompt.followUp
        self.finalQuestion = child ? "いまは どう おもう？" : "今のあなたなら、この問いにどう答えますか？"
    }
}

extension PhilosophyTheme {
    static func customQuestion(_ question: String, ageMode: AgeMode) -> PhilosophyTheme? {
        let question = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return nil }
        let child = ageMode == .preschool
        return PhilosophyTheme(
            title: question,
            shortDescription: child ? "じぶんで つくった とい" : "自分で作った問い",
            prompt: .init(type: .openEnded, openingHook: question, choices: [],
                          followUp: child ? "ほかの ひとは どう おもうかな？" : "別の立場から見ると、どうでしょうか？"),
            step1Question: child ? "どう おもう？" : "今、どんなことを思いますか？",
            step2Question: child ? "どうして そう おもう？" : "そう思った理由は？",
            step3Question: child ? "べつの みかたも あるかな？" : "別の見方はあるでしょうか？",
            step4Question: child ? "いまは どう おもう？" : "考えてみて、今はどう思いますか？",
            ageGroup: ageMode.displayName,
            category: "自分"
        )
    }
}
