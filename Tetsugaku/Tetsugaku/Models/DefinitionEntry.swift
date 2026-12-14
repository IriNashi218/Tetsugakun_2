import Foundation

//言葉の定義を保存
struct DefinitionEntry: Identifiable, Codable {
    let id: UUID
    let word: String
    let firstDefinition: String
    let exampleText: String
    let dilemmaText: String
    let revisedDefinition: String
    let selectedChoice: String
    let reasonText: String
    let dialogue: [ThoughtExchange]
    let promptQuestion: String
    let conflictAnswer: String
    let ageMode: AgeMode?
    let createdAt: Date
    let updatedAt: Date
    var isFavorite: Bool
    
    init(
        id: UUID = UUID(),
        word: String,
        firstDefinition: String,
        exampleText: String,
        dilemmaText: String,
        revisedDefinition: String,
        selectedChoice: String = "",
        reasonText: String = "",
        dialogue: [ThoughtExchange] = [],
        promptQuestion: String = "",
        conflictAnswer: String = "",
        ageMode: AgeMode? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isFavorite: Bool = false
    ) {
        self.id = id
        self.word = word
        self.firstDefinition = firstDefinition
        self.exampleText = exampleText
        self.dilemmaText = dilemmaText
        self.revisedDefinition = revisedDefinition
        self.selectedChoice = selectedChoice
        self.reasonText = reasonText
        self.dialogue = dialogue
        self.promptQuestion = promptQuestion
        self.conflictAnswer = conflictAnswer
        self.ageMode = ageMode
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isFavorite = isFavorite
    }
    
    private enum CodingKeys: String, CodingKey {
        case id, word, firstDefinition, exampleText, dilemmaText, revisedDefinition
        case selectedChoice, reasonText, promptQuestion, conflictAnswer
        case dialogue
        case ageMode, createdAt, updatedAt, isFavorite
        // 旧形式のキー
        case example, counterExampleQuestion, counterExampleAnswer, finalDefinition
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        word = try container.decodeIfPresent(String.self, forKey: .word) ?? ""
        firstDefinition = try container.decodeIfPresent(String.self, forKey: .firstDefinition) ?? ""
        exampleText = try container.decodeIfPresent(String.self, forKey: .exampleText)
        ?? container.decodeIfPresent(String.self, forKey: .example)
        ?? ""
        
        if let newDilemma = try container.decodeIfPresent(String.self, forKey: .dilemmaText) {
            dilemmaText = newDilemma
        } else {
            let question = try container.decodeIfPresent(String.self, forKey: .counterExampleQuestion) ?? ""
            let answer = try container.decodeIfPresent(String.self, forKey: .counterExampleAnswer) ?? ""
            dilemmaText = [question, answer].filter { !$0.isEmpty }.joined(separator: "\n")
        }
        
        revisedDefinition = try container.decodeIfPresent(String.self, forKey: .revisedDefinition)
        ?? container.decodeIfPresent(String.self, forKey: .finalDefinition)
        ?? ""
        selectedChoice = try container.decodeIfPresent(String.self, forKey: .selectedChoice) ?? ""
        reasonText = try container.decodeIfPresent(String.self, forKey: .reasonText) ?? ""
        dialogue = try container.decodeIfPresent([ThoughtExchange].self, forKey: .dialogue) ?? []
        promptQuestion = try container.decodeIfPresent(String.self, forKey: .promptQuestion) ?? ""
        conflictAnswer = try container.decodeIfPresent(String.self, forKey: .conflictAnswer) ?? dilemmaText
        ageMode = try container.decodeIfPresent(AgeMode.self, forKey: .ageMode)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? createdAt
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(word, forKey: .word)
        try container.encode(firstDefinition, forKey: .firstDefinition)
        try container.encode(exampleText, forKey: .exampleText)
        try container.encode(dilemmaText, forKey: .dilemmaText)
        try container.encode(revisedDefinition, forKey: .revisedDefinition)
        try container.encode(selectedChoice, forKey: .selectedChoice)
        try container.encode(reasonText, forKey: .reasonText)
        try container.encode(dialogue, forKey: .dialogue)
        try container.encode(promptQuestion, forKey: .promptQuestion)
        try container.encode(conflictAnswer, forKey: .conflictAnswer)
        try container.encodeIfPresent(ageMode, forKey: .ageMode)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(isFavorite, forKey: .isFavorite)
    }
}
