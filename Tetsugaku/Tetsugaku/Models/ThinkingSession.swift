import Foundation

//データの見つからないとき
@propertyWrapper
struct DefaultFalse: Codable {
    var wrappedValue: Bool = false
    
    init(wrappedValue: Bool = false) {
        self.wrappedValue = wrappedValue
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        wrappedValue = (try? container.decode(Bool.self)) ?? false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue)
    }
}

//保存データの読み込みを使いやすくする
extension KeyedDecodingContainer {
    func decode(_ type: DefaultFalse.Type, forKey key: Key) throws -> DefaultFalse {
        try decodeIfPresent(type, forKey: key) ?? DefaultFalse()
    }
}
//データのないとき空白に
@propertyWrapper
struct DefaultEmptyString: Codable {
    var wrappedValue = ""
    init(wrappedValue: String = "") { self.wrappedValue = wrappedValue }
    init(from decoder: Decoder) throws {
        wrappedValue = (try? decoder.singleValueContainer().decode(String.self)) ?? ""
    }
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue)
    }
}

@propertyWrapper
struct DefaultEmptyStringArray: Codable {
    var wrappedValue: [String] = []
    init(wrappedValue: [String] = []) { self.wrappedValue = wrappedValue }
    init(from decoder: Decoder) throws {
        wrappedValue = (try? decoder.singleValueContainer().decode([String].self)) ?? []
    }
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue)
    }
}

extension KeyedDecodingContainer {
    func decode(_ type: DefaultEmptyString.Type, forKey key: Key) throws -> DefaultEmptyString {
        try decodeIfPresent(type, forKey: key) ?? DefaultEmptyString()
    }
    func decode(_ type: DefaultEmptyStringArray.Type, forKey key: Key) throws -> DefaultEmptyStringArray {
        try decodeIfPresent(type, forKey: key) ?? DefaultEmptyStringArray()
    }
}

enum ThinkingAnswerState: String, Codable {
    case choice, freeInput, undecided

    static func undecidedLabel(for ageMode: AgeMode) -> String {
        ageMode == .preschool ? "まだ わからない" : "まだわからない"
    }

    static func otherLabel(for ageMode: AgeMode) -> String {
        ageMode == .preschool ? "ほかの かんがえ" : "それ以外"
    }

    static func isUndecidedOption(_ text: String) -> Bool {
        ["まだわからない", "わからない", "まだ分からない", "分からない"].contains(
            text.filter { !$0.isWhitespace }
        )
    }

    static func concernPrompt(for ageMode: AgeMode) -> String {
        switch ageMode {
        case .preschool: "どこが きになる？ かかなくても いいよ"
        case .elementary: "何が気になる？ 書かなくても次へ進めるよ"
        case .juniorHigh: "どんなところが気になる？ 何が分かったら考えられそう？（任意）"
        case .adult: "気になることや、判断するために知りたいことはありますか？（任意）"
        }
    }

    static func reflectionPrompt(for ageMode: AgeMode, stillThinking: Bool) -> String {
        switch ageMode {
        case .preschool: stillThinking ? "まだ きになることは？" : "いまは どう おもう？"
        case .elementary: stillThinking ? "まだ気になることを書いてみよう" : "今の考えを書いてみよう"
        case .juniorHigh: stillThinking ? "残った疑問や、これから知りたいことは？" : "今はどう考える？ 自分の言葉で書いてみよう"
        case .adult: stillThinking ? "残った疑問や、引き続き考えたいことはありますか？" : "今の考えを、自分の言葉で書いてみましょう"
        }
    }
}

//考えの流れを保存
struct ThoughtExchange: Codable, Equatable {
    let question: String
    let reply: String
}

enum ValueReflection: Codable, Equatable {
    case discovered(String)
    case notFound
    case exploring

    var value: String? {
        guard case .discovered(let text) = self else { return nil }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    func label(child: Bool) -> String {
        switch self {
        case .discovered(let text): return text
        case .notFound: return child ? "まだ みつからない" : "まだ見つからない"
        case .exploring: return child ? "もうすこし かんがえたい" : "もう少し考えたい"
        }
    }
}

struct ThinkingSession: Identifiable, Codable {
    let id: UUID
    let themeId: UUID
    let themeTitle: String
    let themeQuestion: String
    let firstThought: String
    let reason: String
    let confidenceLevel: Int
    let rootValueText: String
    let rootAssumptionText: String
    let missingPerspectiveText: String
    let closeViewText: String
    let differentViewText: String
    let oppositeViewText: String
    let suspiciousAIAnswer: String
    let suspiciousAISelectedPoints: [String]
    let suspiciousExplanation: String
    let finalThought: String
    let changedPoint: String
    let noticedPoint: String
    // 旧形式では両方とも nil。AIの推測から本人の価値を補完しない。
    let dialogue: [ThoughtExchange]?
    let valueReflection: ValueReflection?
    let hasUserNoticedPoint: Bool?
    let createdAt: Date
    let updatedAt: Date
    let ageMode: AgeMode?
    let responseType: QuestionResponseType?
    let initialAnswerState: ThinkingAnswerState?
    let remainsUndecided: Bool?
    let deepeningQuestion: String?
    let reflectionHint: String?
    let generatedSuspiciousAIAnswer: String?
    let suspiciousPointOptions: [String]?
    let aiCautionText: String?
    let rootAnalysisFeedback: AIAnalysisFeedback?
    let differentViewsFeedback: AIAnalysisFeedback?
    let reflectionHintFeedback: AIAnalysisFeedback?
    let doubtAIFeedback: AIAnalysisFeedback?
    @DefaultEmptyString var openingHook: String
    @DefaultEmptyString var selectedIntuition: String
    @DefaultEmptyStringArray var intuitionChoices: [String]
    @DefaultEmptyString var shakeQuestion: String
    @DefaultEmptyString var finalQuestion: String
    @DefaultFalse var isFavorite: Bool
    
    init(
        id: UUID = UUID(),
        themeId: UUID,
        themeTitle: String,
        themeQuestion: String,
        firstThought: String,
        reason: String,
        confidenceLevel: Int,
        rootValueText: String,
        rootAssumptionText: String,
        missingPerspectiveText: String,
        closeViewText: String,
        differentViewText: String,
        oppositeViewText: String,
        suspiciousAIAnswer: String,
        suspiciousAISelectedPoints: [String],
        suspiciousExplanation: String,
        finalThought: String,
        changedPoint: String,
        noticedPoint: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        ageMode: AgeMode? = nil,
        responseType: QuestionResponseType? = nil,
        deepeningQuestion: String? = nil,
        reflectionHint: String? = nil,
        generatedSuspiciousAIAnswer: String? = nil,
        suspiciousPointOptions: [String]? = nil,
        aiCautionText: String? = nil,
        rootAnalysisFeedback: AIAnalysisFeedback? = nil,
        differentViewsFeedback: AIAnalysisFeedback? = nil,
        reflectionHintFeedback: AIAnalysisFeedback? = nil,
        doubtAIFeedback: AIAnalysisFeedback? = nil,
        openingHook: String = "",
        selectedIntuition: String = "",
        intuitionChoices: [String] = [],
        shakeQuestion: String = "",
        finalQuestion: String = "",
        isFavorite: Bool = false,
        initialAnswerState: ThinkingAnswerState? = nil,
        remainsUndecided: Bool? = nil,
        hasUserNoticedPoint: Bool? = nil,
        dialogue: [ThoughtExchange]? = nil,
        valueReflection: ValueReflection? = nil
    ) {
        self.id = id
        self.themeId = themeId
        self.themeTitle = themeTitle
        self.themeQuestion = themeQuestion
        self.firstThought = firstThought
        self.reason = reason
        self.confidenceLevel = confidenceLevel
        self.rootValueText = rootValueText
        self.rootAssumptionText = rootAssumptionText
        self.missingPerspectiveText = missingPerspectiveText
        self.closeViewText = closeViewText
        self.differentViewText = differentViewText
        self.oppositeViewText = oppositeViewText
        self.suspiciousAIAnswer = suspiciousAIAnswer
        self.suspiciousAISelectedPoints = suspiciousAISelectedPoints
        self.suspiciousExplanation = suspiciousExplanation
        self.finalThought = finalThought
        self.changedPoint = changedPoint
        self.noticedPoint = noticedPoint
        self.hasUserNoticedPoint = hasUserNoticedPoint
        self.dialogue = dialogue
        self.valueReflection = valueReflection
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.ageMode = ageMode
        self.responseType = responseType
        self.initialAnswerState = initialAnswerState
        self.remainsUndecided = remainsUndecided
        self.deepeningQuestion = deepeningQuestion
        self.reflectionHint = reflectionHint
        self.generatedSuspiciousAIAnswer = generatedSuspiciousAIAnswer
        self.suspiciousPointOptions = suspiciousPointOptions
        self.aiCautionText = aiCautionText
        self.rootAnalysisFeedback = rootAnalysisFeedback
        self.differentViewsFeedback = differentViewsFeedback
        self.reflectionHintFeedback = reflectionHintFeedback
        self.doubtAIFeedback = doubtAIFeedback
        self._openingHook = DefaultEmptyString(wrappedValue: openingHook)
        self._selectedIntuition = DefaultEmptyString(wrappedValue: selectedIntuition)
        self._intuitionChoices = DefaultEmptyStringArray(wrappedValue: intuitionChoices)
        self._shakeQuestion = DefaultEmptyString(wrappedValue: shakeQuestion)
        self._finalQuestion = DefaultEmptyString(wrappedValue: finalQuestion)
        self._isFavorite = DefaultFalse(wrappedValue: isFavorite)
    }

    var hasNoticedPoint: Bool {
        let text = noticedPoint.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return false }
        if let hasUserNoticedPoint { return hasUserNoticedPoint }
        return !["これからも考え続けたいです。", "これからも かんがえてみたいです。"].contains(text)
    }

    var currentThought: String {
        if !finalThought.isEmpty { return finalThought }
        if isStillThinking { return ageMode == .preschool ? "まだ かんがえちゅう" : "まだ考え中" }
        return firstThought
    }

    var discoveredValue: String? { valueReflection?.value }

    var bearsFruit: Bool {
        if valueReflection != nil { return discoveredValue != nil }
        // 過去の木にあった実は元の判定で残す。
        return isFavorite || hasFormedThought || hasOpinionChanged || hasNoticedPoint
    }

    var startedUndecided: Bool { initialAnswerState == .undecided }
    var hasFormedThought: Bool { startedUndecided && remainsUndecided == false }
    var isStillThinking: Bool { remainsUndecided == true || (startedUndecided && remainsUndecided == nil) }
    var hasOpinionChanged: Bool {
        !isStillThinking && !startedUndecided && !finalThought.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        finalThought.trimmingCharacters(in: .whitespacesAndNewlines) != firstThought.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    var progressTitle: String {
        let child = ageMode == .preschool
        if hasFormedThought { return child ? "かんがえが まとまった" : "考えがまとまった" }
        return child ? "まだ かんがえちゅう" : "疑問が残った・まだ考え中"
    }

}

//考えの途中を引き継ぐ
struct ThinkingSessionDraft {
    let theme: PhilosophyTheme
    let ageMode: AgeMode
    let firstThought: String
    let reason: String
    let confidenceLevel: Int
    var answerState: ThinkingAnswerState = .choice
    var dialogue: [ThoughtExchange] = []

    var analysisRequest: AIAnalysisRequest {
        AIAnalysisRequest(
            themeTitle: theme.title, themeQuestion: theme.question,
            responseType: theme.responseType, ageMode: ageMode,
            position: answerState == .choice ? firstThought : nil,
            firstThought: firstThought, reason: reason, confidenceLevel: confidenceLevel
        )
    }

    var isUndecided: Bool { answerState == .undecided }
}
