import Foundation

//分析
struct AIAnalysisPromptBuilder {
    func build(from request: AIAnalysisRequest) -> String {
        let languageRule = request.ageMode == .preschool
        ? "短い文とやさしい言葉を使い、むずかしい漢字を避ける。"
        : "利用者の年代に合う、明快で落ち着いた日本語を使う。"
        
        return """
        あなたは、利用者が自分で考えるための補助役です。正解を決める先生ではありません。
        意見を否定せず、人格診断をせず、「あなたは〇〇な人」と断定しないでください。
        「今回の考えには〇〇を大切にする根っこがありそうです」のような仮説表現を使ってください。
        近い見方、少し違う見方、反対に近い見方を明確に分け、最後に考えを深める質問を一つ示してください。
        AIの出力は正解ではなく、考えるためのヒントだと明記してください。
        \(languageRule)
        
        テーマ: \(request.themeTitle)
        問い: \(request.themeQuestion)
        回答形式: \(request.responseType.rawValue)
        年代: \(request.ageMode.rawValue)
        立場: \(request.position ?? "なし")
        最初の考え: \(request.firstThought)
        理由: \(request.reason)
        自信度: \(request.confidenceLevel)
        
        AIAnalysisResultと同じキーを持つJSONだけを返してください。
        """
    }
}
