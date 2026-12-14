import Foundation

/// 1回考えた記録
struct PhilosophyAnswer: Identifiable, Codable {
    let id: UUID
    let themeTitle: String
    let question: String
    let step1Question: String
    let step2Question: String
    let step3Question: String
    let step4Question: String
    let step1Answer: String
    let step2Answer: String
    let step3Answer: String
    let step4Answer: String
    let rootValueText: String
    let rootAssumptionText: String
    let missingPerspectiveText: String
    let closeViewText: String
    let themeDifferentViewText: String
    let oppositeViewText: String
    let suspiciousAIAnswer: String
    let suspiciousExplanation: String
    let firstPosition: String
    let firstReason: String
    let rootAnalysisText: String
    let differentViewText: String
    let doubtAIAnswer: String
    let finalThought: String
    let createdAt: Date
    
    init(
        id: UUID = UUID(),
        themeTitle: String,
        question: String,
        step1Question: String,
        step2Question: String,
        step3Question: String,
        step4Question: String,
        step1Answer: String,
        step2Answer: String,
        step3Answer: String,
        step4Answer: String,
        rootValueText: String,
        rootAssumptionText: String,
        missingPerspectiveText: String,
        closeViewText: String,
        themeDifferentViewText: String,
        oppositeViewText: String,
        suspiciousAIAnswer: String,
        suspiciousExplanation: String,
        firstPosition: String,
        firstReason: String,
        rootAnalysisText: String,
        differentViewText: String,
        doubtAIAnswer: String,
        finalThought: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.themeTitle = themeTitle
        self.question = question
        self.step1Question = step1Question
        self.step2Question = step2Question
        self.step3Question = step3Question
        self.step4Question = step4Question
        self.step1Answer = step1Answer
        self.step2Answer = step2Answer
        self.step3Answer = step3Answer
        self.step4Answer = step4Answer
        self.rootValueText = rootValueText
        self.rootAssumptionText = rootAssumptionText
        self.missingPerspectiveText = missingPerspectiveText
        self.closeViewText = closeViewText
        self.themeDifferentViewText = themeDifferentViewText
        self.oppositeViewText = oppositeViewText
        self.suspiciousAIAnswer = suspiciousAIAnswer
        self.suspiciousExplanation = suspiciousExplanation
        self.firstPosition = firstPosition
        self.firstReason = firstReason
        self.rootAnalysisText = rootAnalysisText
        self.differentViewText = differentViewText
        self.doubtAIAnswer = doubtAIAnswer
        self.finalThought = finalThought
        self.createdAt = createdAt
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, themeTitle, question
        case step1Question, step2Question, step3Question, step4Question
        case step1Answer, step2Answer, step3Answer, step4Answer
        case rootValueText, rootAssumptionText, missingPerspectiveText
        case closeViewText, themeDifferentViewText, oppositeViewText
        case suspiciousAIAnswer, suspiciousExplanation
        case firstPosition, firstReason, rootAnalysisText, differentViewText
        case doubtAIAnswer, finalThought, createdAt
    }
    
    //古い保存データの読み込み処理
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        question = try container.decode(String.self, forKey: .question)
        themeTitle = try container.decodeIfPresent(String.self, forKey: .themeTitle) ?? "過去のテーマ"
        step1Question = try container.decodeIfPresent(String.self, forKey: .step1Question) ?? question
        step2Question = try container.decodeIfPresent(String.self, forKey: .step2Question) ?? ""
        step3Question = try container.decodeIfPresent(String.self, forKey: .step3Question) ?? ""
        step4Question = try container.decodeIfPresent(String.self, forKey: .step4Question) ?? ""
        firstPosition = try container.decode(String.self, forKey: .firstPosition)
        firstReason = try container.decode(String.self, forKey: .firstReason)
        rootAnalysisText = try container.decode(String.self, forKey: .rootAnalysisText)
        differentViewText = try container.decode(String.self, forKey: .differentViewText)
        doubtAIAnswer = try container.decode(String.self, forKey: .doubtAIAnswer)
        finalThought = try container.decode(String.self, forKey: .finalThought)
        step1Answer = try container.decodeIfPresent(String.self, forKey: .step1Answer) ?? firstReason
        step2Answer = try container.decodeIfPresent(String.self, forKey: .step2Answer) ?? rootAnalysisText
        step3Answer = try container.decodeIfPresent(String.self, forKey: .step3Answer) ?? differentViewText
        step4Answer = try container.decodeIfPresent(String.self, forKey: .step4Answer) ?? finalThought
        rootValueText = try container.decodeIfPresent(String.self, forKey: .rootValueText) ?? rootAnalysisText
        rootAssumptionText = try container.decodeIfPresent(String.self, forKey: .rootAssumptionText) ?? ""
        missingPerspectiveText = try container.decodeIfPresent(String.self, forKey: .missingPerspectiveText) ?? ""
        closeViewText = try container.decodeIfPresent(String.self, forKey: .closeViewText) ?? differentViewText
        themeDifferentViewText = try container.decodeIfPresent(String.self, forKey: .themeDifferentViewText) ?? differentViewText
        oppositeViewText = try container.decodeIfPresent(String.self, forKey: .oppositeViewText) ?? ""
        suspiciousAIAnswer = try container.decodeIfPresent(String.self, forKey: .suspiciousAIAnswer) ?? ""
        suspiciousExplanation = try container.decodeIfPresent(String.self, forKey: .suspiciousExplanation) ?? ""
        createdAt = try container.decode(Date.self, forKey: .createdAt)
    }
}
