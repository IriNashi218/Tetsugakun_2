import Foundation

//考えの木種類わけ
enum ThoughtTreeClusterKind: String, CaseIterable, Identifiable {
    case overall
    case words
    case important
    
    var id: String { rawValue }
    
    func title(preschool: Bool) -> String {
        switch self {
        case .overall: preschool ? "ぜんぶの き" : "全体の木"
        case .words: preschool ? "ことばの き" : "ことばの木"
        case .important: preschool ? "たいせつな き" : "大事な考えの木"
        }
    }
}

//考えの木葉分け
enum ThoughtTreeLeafKind: String, Hashable {
    case thought
    case word
    case insight
    case uncertainty
    case change
    
    var displayName: String {
        switch self {
        case .thought: "考え葉"
        case .word: "ことば葉"
        case .insight: "ひらめき葉"
        case .uncertainty: "迷い葉"
        case .change: "変化葉"
        }
    }
}

enum ThoughtTreeRecordReference: Hashable {
    case session(UUID)
    case definition(UUID)
}

//葉っぱ情報
struct ThoughtTreeLeaf: Identifiable, Hashable {
    let id: String
    let text: String
    let kind: ThoughtTreeLeafKind
    let reference: ThoughtTreeRecordReference
}

//実種類
enum ThoughtTreeFruitKind: String, Hashable {
    case value
    case important
    case word
    case change
    
    var displayName: String {
        switch self {
        case .value: "自分で見つけた価値"
        case .important: "大事な実"
        case .word: "ことばの実"
        case .change: "変化の実"
        }
    }
}

//実データ
struct ThoughtTreeFruit: Identifiable, Hashable {
    let id: String
    let text: String
    let kind: ThoughtTreeFruitKind
    let reference: ThoughtTreeRecordReference
}

//考えの繋がり
struct ThoughtTreeConnection: Identifiable {
    let from: ThoughtTreeClusterKind
    let to: ThoughtTreeClusterKind
    let message: String
    
    var id: String { "\(from.rawValue)->\(to.rawValue)" }
}

//木一本データ
struct ThoughtTreeCluster: Identifiable {
    let id: String
    let kind: ThoughtTreeClusterKind
    let subtitle: String
    let leafCount: Int
    let fruitCount: Int
    let leaves: [ThoughtTreeLeaf]
    let fruits: [ThoughtTreeFruit]
    let connections: [ThoughtTreeConnection]
    
    // 1ページに葉と実を最大6個ずつ配置し、タップ領域を確保する。
    private static let pageSize = 6
    var pageCount: Int { max(1, (max(leaves.count, fruits.count) + Self.pageSize - 1) / Self.pageSize) }

    func records(on page: Int) -> (leaves: [ThoughtTreeLeaf], fruits: [ThoughtTreeFruit]) {
        let start = min(max(0, page), pageCount - 1) * Self.pageSize
        return (Array(leaves.dropFirst(start).prefix(Self.pageSize)),
                Array(fruits.dropFirst(start).prefix(Self.pageSize)))
    }

    var thoughtCount: Int { leafCount }
    var representativeText: String? { leaves.first?.text }
    var hasNewSeed: Bool { !connections.isEmpty && fruitCount > 0 }
    
    func title(preschool: Bool) -> String { kind.title(preschool: preschool) }
    
    func treeImageName(for season: ThoughtTreeSeason) -> String {
        switch (season, kind) {
        case (.spring, .overall): "harunoki"
        case (.spring, .words): "harunoki2"
        case (.spring, .important): "harunoki3"
        case (.summer, .overall): "natunoki"
        case (.summer, .words): "natunoki2"
        case (.summer, .important): "natunoki3"
        case (.autumn, .overall): "akinoki"
        case (.autumn, .words): "akinoki2"
        case (.autumn, .important): "akinoki3"
        case (.winter, .overall), (.winter, .words): "huyunoki"
        case (.winter, .important): "huyunoki3"
        }
    }
    
    func growthState(season: ThoughtTreeSeason) -> ThoughtTreeGrowthState {
        ThoughtTreeGrowthState(
            season: season,
            totalThoughtCount: leafCount,
            fruitCount: fruitCount,
            favoriteCount: 0,
            definitionCount: 0,
            changedThoughtCount: 0,
            reflectedCount: 0
        )
    }
}

//データから木
@MainActor
enum ThoughtTreeClusterBuilder {
    static func make(sessions: [ThinkingSession], definitions: [DefinitionEntry]) -> [ThoughtTreeCluster] {
        let sessionLeaves = sessions.map(leaf)
        let definitionLeaves = definitions.map(definitionLeaf)
        let importantSessions = sessions.filter(isImportant)
        let importantDefinitions = definitions.filter(\.isFavorite)
        let importantLeaves = importantSessions.map(leaf) + importantDefinitions.map(definitionLeaf)
        let importantFruits = importantSessions.filter(\.bearsFruit).map(fruit) + importantDefinitions.map(definitionFruit)
        let wordFruits = importantDefinitions.map(definitionFruit)
        
        let overallToWords = ThoughtTreeConnection(
            from: .overall, to: .words,
            message: "考えの中の言葉を見つめると、ことばの木につながります。"
        )
        let overallToImportant = ThoughtTreeConnection(
            from: .overall, to: .important,
            message: "自分で見つけた価値が実になり、大事な考えの木につながります。"
        )
        let wordsToImportant = ThoughtTreeConnection(
            from: .words, to: .important,
            message: "自分の言葉になった考えは、大事な実へ育っていきます。"
        )
        
        return [
            ThoughtTreeCluster(
                id: ThoughtTreeClusterKind.overall.rawValue,
                kind: .overall,
                subtitle: "これまで考えたことが集まる、あなたの中心の木です。",
                leafCount: sessions.count + definitions.count,
                fruitCount: importantFruits.count,
                leaves: sessionLeaves + definitionLeaves,
                fruits: importantFruits,
                connections: [overallToWords, overallToImportant]
            ),
            ThoughtTreeCluster(
                id: ThoughtTreeClusterKind.words.rawValue,
                kind: .words,
                subtitle: "自分の言葉で定義したことが、葉っぱになります。",
                leafCount: definitions.count,
                fruitCount: wordFruits.count,
                leaves: definitionLeaves,
                fruits: wordFruits,
                connections: [overallToWords, wordsToImportant]
            ),
            ThoughtTreeCluster(
                id: ThoughtTreeClusterKind.important.rawValue,
                kind: .important,
                subtitle: "自分で見つけた価値や、大切に残した記録が集まります。",
                leafCount: importantLeaves.count,
                fruitCount: importantFruits.count,
                leaves: importantLeaves,
                fruits: importantFruits,
                connections: [overallToImportant, wordsToImportant]
            )
        ]
    }
    
    private static func isImportant(_ session: ThinkingSession) -> Bool {
        session.bearsFruit || session.isFavorite || session.hasFormedThought || hasChangedThought(session) || session.hasNoticedPoint
    }
    
    private static func hasChangedThought(_ session: ThinkingSession) -> Bool {
        session.hasOpinionChanged
    }

    private static func representativeText(_ session: ThinkingSession) -> String {
        session.finalThought.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        ? session.firstThought : session.finalThought
    }
    
    private static func leaf(_ session: ThinkingSession) -> ThoughtTreeLeaf {
        let kind: ThoughtTreeLeafKind
        if session.startedUndecided { kind = session.hasFormedThought ? .insight : .uncertainty }
        else if hasChangedThought(session) { kind = .change }
        else if session.hasNoticedPoint { kind = .insight }
        else if !session.suspiciousExplanation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { kind = .uncertainty }
        else { kind = .thought }
        return ThoughtTreeLeaf(
            id: session.id.uuidString,
            text: representativeText(session),
            kind: kind,
            reference: .session(session.id)
        )
    }
    
    private static func fruit(_ session: ThinkingSession) -> ThoughtTreeFruit {
        ThoughtTreeFruit(
            id: session.id.uuidString,
            text: session.discoveredValue ?? representativeText(session),
            kind: session.discoveredValue != nil ? .value : (hasChangedThought(session) ? .change : .important),
            reference: .session(session.id)
        )
    }
    
    private static func definitionLeaf(_ definition: DefinitionEntry) -> ThoughtTreeLeaf {
        ThoughtTreeLeaf(
            id: definition.id.uuidString,
            text: definitionText(definition),
            kind: .word,
            reference: .definition(definition.id)
        )
    }
    
    private static func definitionFruit(_ definition: DefinitionEntry) -> ThoughtTreeFruit {
        ThoughtTreeFruit(
            id: definition.id.uuidString,
            text: definitionText(definition),
            kind: .word,
            reference: .definition(definition.id)
        )
    }
    
    private static func definitionText(_ definition: DefinitionEntry) -> String {
        "\(definition.word)：\(definition.revisedDefinition.isEmpty ? definition.firstDefinition : definition.revisedDefinition)"
    }
}
