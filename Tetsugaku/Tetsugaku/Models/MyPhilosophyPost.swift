import Foundation

//投稿の種類
enum MyPhilosophyPostType: String, Codable {
    case thinkingSession
    case definition
}

//リアクション
enum MyPhilosophyReaction: String, Codable, CaseIterable, Identifiable {
    case naruhodo
    case grew
    case wantToHearMore
    case newPerspective
    case empathy
    case deepQuestion
    
    var id: String { rawValue }
    var emoji: String {
        switch self {
        case .naruhodo: "👍"
        case .grew: "🌱"
        case .wantToHearMore: "👀"
        case .newPerspective: "💡"
        case .empathy: "🤝"
        case .deepQuestion: "🔍"
        }
    }
    
    func title(preschool: Bool) -> String {
        switch self {
        case .naruhodo: "なるほど"
        case .grew: preschool ? "そだった" : "考えが育った"
        case .wantToHearMore: preschool ? "もっと ききたい" : "もっと聞きたい"
        case .newPerspective: preschool ? "ひらめき" : "新しい視点"
        case .empathy: preschool ? "わかる" : "共感"
        case .deepQuestion: preschool ? "ふかい とい" : "深い問い"
        }
    }
}

//広場用データ
struct MyPhilosophyPost: Identifiable, Codable {
    let id: UUID
    let sourceSessionId: UUID?
    let sourceDefinitionId: UUID?
    let postType: MyPhilosophyPostType
    let themeTitle: String
    var bodyText: String
    let rootKeywords: [String]
    let philosophyFields: [String]
    let ageMode: AgeMode?
    var isPublic: Bool
    let createdAt: Date
    let monthKey: String
    var reactions: [MyPhilosophyReaction]
    
    init(
        id: UUID = UUID(), sourceSessionId: UUID? = nil, sourceDefinitionId: UUID? = nil,
        postType: MyPhilosophyPostType, themeTitle: String, bodyText: String,
        rootKeywords: [String] = [], philosophyFields: [String] = [], ageMode: AgeMode? = nil,
        isPublic: Bool = true, createdAt: Date = Date(), monthKey: String? = nil,
        reactions: [MyPhilosophyReaction] = []
    ) {
        self.id = id
        self.sourceSessionId = sourceSessionId
        self.sourceDefinitionId = sourceDefinitionId
        self.postType = postType
        self.themeTitle = themeTitle
        self.bodyText = bodyText
        self.rootKeywords = rootKeywords
        self.philosophyFields = philosophyFields
        self.ageMode = ageMode
        self.isPublic = isPublic
        self.createdAt = createdAt
        self.monthKey = monthKey ?? MonthlyThemeProvider.monthKey(for: createdAt)
        self.reactions = reactions
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, sourceSessionId, sourceDefinitionId, postType, themeTitle, bodyText
        case rootKeywords, philosophyFields, ageMode, isPublic, createdAt, monthKey, reactions
    }
    
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        sourceSessionId = try values.decodeIfPresent(UUID.self, forKey: .sourceSessionId)
        sourceDefinitionId = try values.decodeIfPresent(UUID.self, forKey: .sourceDefinitionId)
        postType = try values.decodeIfPresent(MyPhilosophyPostType.self, forKey: .postType) ?? .thinkingSession
        themeTitle = try values.decodeIfPresent(String.self, forKey: .themeTitle) ?? ""
        bodyText = try values.decodeIfPresent(String.self, forKey: .bodyText) ?? ""
        rootKeywords = try values.decodeIfPresent([String].self, forKey: .rootKeywords) ?? []
        philosophyFields = try values.decodeIfPresent([String].self, forKey: .philosophyFields) ?? []
        ageMode = try values.decodeIfPresent(AgeMode.self, forKey: .ageMode)
        isPublic = try values.decodeIfPresent(Bool.self, forKey: .isPublic) ?? true
        createdAt = try values.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        monthKey = try values.decodeIfPresent(String.self, forKey: .monthKey)
        ?? MonthlyThemeProvider.monthKey(for: createdAt)
        reactions = try values.decodeIfPresent([MyPhilosophyReaction].self, forKey: .reactions) ?? []
    }
}
