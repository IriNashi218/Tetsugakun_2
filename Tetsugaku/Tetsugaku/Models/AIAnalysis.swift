import Foundation

//データ

struct AIAnalysisRequest: Codable {
    let themeTitle: String
    let themeQuestion: String
    let responseType: QuestionResponseType
    let ageMode: AgeMode
    let position: String?
    let firstThought: String
    let reason: String
    let confidenceLevel: Int
    var previousExchange: ThoughtExchange? = nil
}

struct AIAnalysisResult: Codable {
    let rootValueText: String
    let rootAssumptionText: String
    let missingPerspectiveText: String
    let closeViewText: String
    let differentViewText: String
    let oppositeViewText: String
    let deepeningQuestion: String
    let reflectionHint: String
    let generatedSuspiciousAIAnswer: String
    var suspiciousPointOptions: [String]
    var suspiciousExplanation: String
    let aiCautionText: String
    
    var usedServerFallback = false
    // サーバーが生成元を明示したときだけ、生成された問いを採用する。
    var generatedByOpenAI = false

    func followUp(for theme: PhilosophyTheme) -> String {
        let question = deepeningQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        return generatedByOpenAI && !question.isEmpty ? question : theme.shakeQuestion
    }

    private enum CodingKeys: String, CodingKey {
        case rootValueText, rootAssumptionText, missingPerspectiveText
        case closeViewText, differentViewText, oppositeViewText
        case deepeningQuestion, reflectionHint, generatedSuspiciousAIAnswer
        case suspiciousPointOptions, suspiciousExplanation, aiCautionText
    }

    func serverFallbackNotice(for ageMode: AgeMode) -> String? {
        guard usedServerFallback else { return nil }
        return ageMode == .preschool
            ? "AIに つながらなかったので、よういした ヒントを みせているよ。このまま かんがえを つづけられるよ。"
            : "AIにつながらなかったため、用意されたヒントを表示しています。このまま考えを続けられます。"
    }

    func preparingDoubtContent(for ageMode: AgeMode) -> Self {
        var result = self
        var seen = Set<String>()
        result.suspiciousPointOptions = suspiciousPointOptions.filter {
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && seen.insert($0).inserted
        }
        if result.suspiciousPointOptions.isEmpty {
            result.suspiciousPointOptions = ageMode == .preschool
                ? ["きめつけている", "りゆうが ない", "ほかの みかたが ない", "ほんとうか わからない"]
                : ["決めつけている", "理由がない", "他の見方がない", "本当か分からない"]
        }
        if result.suspiciousExplanation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            result.suspiciousExplanation = ageMode == .preschool
                ? "AIの こたえは、ほんとうみたいでも まちがうことが あるよ。りゆうを たしかめよう。"
                : "AIの答えは、正しそうに見えても間違うことがあります。理由や根拠を見ることが大切です。"
        }
        return result
    }

    enum RetrySection {
        case root, viewpoints, doubtAI
    }

    func updating(_ section: RetrySection, with result: Self) -> Self {
        var updated = Self(
            rootValueText: (section == .root ? result.rootValueText : rootValueText),
            rootAssumptionText: (section == .root ? result.rootAssumptionText : rootAssumptionText),
            missingPerspectiveText: (section == .root ? result.missingPerspectiveText : missingPerspectiveText),
            closeViewText: (section == .viewpoints ? result.closeViewText : closeViewText),
            differentViewText: (section == .viewpoints ? result.differentViewText : differentViewText),
            oppositeViewText: (section == .viewpoints ? result.oppositeViewText : oppositeViewText),
            deepeningQuestion: result.generatedByOpenAI ? result.deepeningQuestion : deepeningQuestion,
            reflectionHint: result.generatedByOpenAI ? result.reflectionHint : reflectionHint,
            generatedSuspiciousAIAnswer: (section == .doubtAI ? result.generatedSuspiciousAIAnswer : generatedSuspiciousAIAnswer),
            suspiciousPointOptions: (section == .doubtAI ? result.suspiciousPointOptions : suspiciousPointOptions),
            suspiciousExplanation: (section == .doubtAI ? result.suspiciousExplanation : suspiciousExplanation),
            aiCautionText: aiCautionText
        )
        updated.usedServerFallback = usedServerFallback || result.usedServerFallback
        updated.generatedByOpenAI = generatedByOpenAI || result.generatedByOpenAI
        return updated
    }

    static func undecided(for theme: PhilosophyTheme, ageMode: AgeMode) -> Self {
        let child = ageMode == .preschool
        let views: [String]
        switch ageMode {
        case .preschool:
            views = ["じぶんは どんな きもちかな？", "ほかの ひとは どう おもうかな？", "ばしょや ときが ちがったら どうかな？"]
        case .elementary:
            views = ["自分がうれしいか、こまるかで考えてみるのもよさそう。", "まわりの人は、どんな気持ちになるかな？", "場面が変わったら、答えも変わるかな？"]
        case .juniorHigh:
            views = ["自分にとって大切なことから、この問いを考える人もいるかも。", "相手の立場から見ると、気になることが違ってきそう。", "もし状況が変わったら、別の選び方もありそう。どう思う？"]
        case .adult:
            views = ["まず、自分が大切にしたいことから考えてみてもよさそうです。", "相手の立場なら、どんなことが気になるでしょうか。", "状況が変われば、別の選び方もできそうです。どんな条件が関わるでしょうか。"]
        }
        return Self(
            rootValueText: "", rootAssumptionText: "", missingPerspectiveText: "",
            closeViewText: views[0], differentViewText: views[1], oppositeViewText: views[2],
            deepeningQuestion: "", reflectionHint: "",
            generatedSuspiciousAIAnswer: child ? "「\(theme.title)」の こたえは、だれでも いつでも おなじです。" : "「\(theme.title)」の答えは、誰にとっても、どんな場合でも同じです。",
            suspiciousPointOptions: child ? ["だれでも おなじと きめている", "りゆうが ない", "ちがう ばあいを みていない"] : ["誰でも同じだと決めつけている", "理由が示されていない", "違う状況を考えていない"],
            suspiciousExplanation: child ? "ひとや ばあいで、こたえは ちがうかも。きめつけずに たしかめよう。" : "人や状況によって、考えが違うこともあります。理由や例外を確かめてみましょう。",
            aiCautionText: child ? "よういした みかただよ。こたえを きめなくても いいよ。" : "用意された見方です。今は一つの答えに決めなくても大丈夫です。"
        )
    }

    static func fallback(for theme: PhilosophyTheme, ageMode: AgeMode) -> Self {
        let child = ageMode == .preschool
        return Self(
            rootValueText: "", rootAssumptionText: "",
            missingPerspectiveText: theme.shakeQuestion,
            closeViewText: theme.closeViewText,
            differentViewText: theme.differentViewText,
            oppositeViewText: theme.oppositeViewText,
            deepeningQuestion: child ? "ほかのひとは どう おもうかな？" : "立場が変わると、この考えはどう見えるでしょうか？",
            reflectionHint: child ? "はじめの かんがえと くらべてみよう。" : "最初の考えと比べながら、今の言葉で書いてみましょう。",
            generatedSuspiciousAIAnswer: theme.suspiciousAIAnswer,
            suspiciousPointOptions: theme.suspiciousPointOptions,
            suspiciousExplanation: theme.suspiciousExplanation,
            aiCautionText: child ? "これは こたえ じゃなくて、ヒントだよ。" : "ここで紹介するのは考え方の例です。どれとも違う考えでもかまいません。"
        )
    }
}
