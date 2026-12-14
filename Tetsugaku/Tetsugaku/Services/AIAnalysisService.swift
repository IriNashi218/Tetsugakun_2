import Foundation

//分析
protocol AIAnalysisServiceProtocol {
    func analyze(request: AIAnalysisRequest) async throws -> AIAnalysisResult
    func retryAnalysis(request: AIAnalysisRequest) async throws -> AIAnalysisResult
}

//追加
extension AIAnalysisServiceProtocol {
    func retryAnalysis(request: AIAnalysisRequest) async throws -> AIAnalysisResult {
        try await analyze(request: request)
    }
}

//仮分析
struct MockAIAnalysisService: AIAnalysisServiceProtocol {
    func analyze(request: AIAnalysisRequest) async throws -> AIAnalysisResult {
        try await Task.sleep(for: .milliseconds(450))
        let child = request.ageMode == .preschool
        let thought = shortQuote(request.firstThought)
        let views = viewpointTexts(for: request.ageMode, thought: thought)
        let reason = shortQuote(request.reason.isEmpty ? request.firstThought : request.reason)
        
        if child {
            return AIAnalysisResult(
                rootValueText: "「\(thought)」って おもったとき、なにを たいせつに したい？",
                rootAssumptionText: "「\(reason)」って おもったのは、どんな とき？",
                missingPerspectiveText: views.question,
                closeViewText: views.close,
                differentViewText: views.different,
                oppositeViewText: views.opposite,
                deepeningQuestion: "どんな ときでも「\(thought)」って おもうかな？",
                reflectionHint: "はじめと いまで、きもちは かわったかな？",
                generatedSuspiciousAIAnswer: "「\(thought)」が せいかいです。ほかの こたえは ぜんぶ まちがいです。",
                suspiciousPointOptions: ["いつも そうだと きめている", "ちがう ひとの きもちを みていない", "どうしてかを いっていない"],
                suspiciousExplanation: "どうして ほかの こたえは ぜんぶ まちがいなのかな？ ちがう こたえを えらんだ こにも きいてみたいね。",
                aiCautionText: "これは ヒントだよ。きみは どう おもう？"
            )
        }
        
        return AIAnalysisResult(
            rootValueText: "「\(thought)」と考えたとき、何を一番大切にしましたか？",
            rootAssumptionText: "「\(reason)」と感じた場面を一つ思い出せますか？",
            missingPerspectiveText: views.question,
            closeViewText: views.close,
            differentViewText: views.different,
            oppositeViewText: views.opposite,
            deepeningQuestion: "どんなときなら「\(thought)」とは違う答えを選びますか？",
            reflectionHint: "最初と今で、変わったところや、やっぱり同じだと思ったところはありますか？",
            generatedSuspiciousAIAnswer: "「\(thought)」が正解です。ほかの答えはすべて間違いです。",
            suspiciousPointOptions: ["一つの正解だと決めつけている", "例外や別の立場を考えていない", "十分な根拠を示していない"],
            suspiciousExplanation: "自分と同じ意見だと、つい納得してしまいませんか？　でも、ほかの答えが全部間違いだと言える理由は書かれていません。",
            aiCautionText: "AIの意見に納得できないところがあれば、そこから考えてみてください。"
        )
    }
    
    func retryAnalysis(request: AIAnalysisRequest) async throws -> AIAnalysisResult {
        let first = try await analyze(request: request)
        let views = viewpointTexts(for: request.ageMode, thought: shortQuote(request.firstThought))
        let child = request.ageMode == .preschool
        return AIAnalysisResult(
            rootValueText: child ? "これだけは ゆずれないって おもうことは ある？" : "考えが変わっても、これだけは大切にしたいと思うことはありますか？",
            rootAssumptionText: first.rootAssumptionText,
            missingPerspectiveText: views.question,
            closeViewText: first.closeViewText,
            differentViewText: views.retryDifferent,
            oppositeViewText: first.oppositeViewText,
            deepeningQuestion: child ? "だれかが ちがう こたえを いったら、なにを きいてみたい？" : "違う意見の人に、一つだけ聞けるとしたら何を聞きますか？",
            reflectionHint: child ? "ちがう こたえの いいところも ひとつ さがしてみよう。" : "ほかの人の意見で、心に残った言葉はありますか？",
            generatedSuspiciousAIAnswer: first.generatedSuspiciousAIAnswer,
            suspiciousPointOptions: first.suspiciousPointOptions,
            suspiciousExplanation: first.suspiciousExplanation,
            aiCautionText: first.aiCautionText
        )
    }
    
    private func viewpointTexts(for ageMode: AgeMode, thought: String) -> (close: String, different: String, opposite: String, retryDifferent: String, question: String) {
        switch ageMode {
        case .preschool:
            return (
                "「\(thought)」って おもったとき、なにが あったの？",
                "おともだちなら なんて いうかな？",
                "ちがう こたえを えらんだ こは、どうして それに したのかな？",
                "あした もういちど きかれたら、なんて こたえる？",
                "だれと いっしょでも おなじかな？"
            )
        case .elementary:
            return (
                "「\(thought)」と思ったときのことを、友だちにどう話す？",
                "自分と友だちが入れかわったら、どうかな？",
                "ちがう答えをえらんだ子は、何を大事にしたのかな？",
                "前の自分なら、どう答えたかな？",
                "家でも学校でも、同じように思うかな？"
            )
        case .juniorHigh:
            return (
                "「\(thought)」と思った場面を一つ挙げるとしたら？",
                "同じ答えを選んだ友達も、理由まで同じかな？",
                "反対の意見にもうなずけるとしたら、どんなとき？",
                "一年前の自分なら、何と答えたかな？",
                "自分と相手の立場が入れ替わったら、どう思う？"
            )
        case .adult:
            return (
                "「\(thought)」という考えにぴったり合う経験はありますか？",
                "同じ結論に、ほかの人はどんな理由でたどり着くでしょうか？",
                "反対の意見にも一理あると感じるのは、どんな場合ですか？",
                "今の考えを、以前の自分にどう説明しますか？",
                "自分と相手の立場が入れ替わっても、同じように考えますか？"
            )
        }
    }

    private func shortQuote(_ text: String) -> String {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean.count > 28 else { return clean.isEmpty ? "まだ まよっている" : clean }
        return String(clean.prefix(28)) + "…"
    }
}
