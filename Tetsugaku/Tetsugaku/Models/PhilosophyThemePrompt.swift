// 問いと一緒に定義する固定の回答候補と、オフラインでも使える深掘りの問い。
struct PhilosophyThemePrompt {
    let type: QuestionResponseType
    let openingHook: String
    let choices: [String]
    let followUp: String
}
