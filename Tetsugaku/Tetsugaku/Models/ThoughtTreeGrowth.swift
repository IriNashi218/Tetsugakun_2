import Foundation

//木の成長表す
enum ThoughtTreeGrowthPhase: String {
    case sprout
    case tree
}

//木の成長管理
enum ThoughtTreeGrowthStage: Int, CaseIterable, Identifiable {
    case seed
    case sprout
    case youngTree
    case tree
    case leafyTree
    case fruitingTree
    
    var id: Self { self }
    
    func title(season: ThoughtTreeSeason, preschool: Bool) -> String {
        if preschool {
            switch self {
            case .seed, .sprout: return "\(season.japaneseName)の め"
            case .youngTree, .tree: return "\(season.japaneseName)の き"
            case .leafyTree: return "はっぱが そだっているよ"
            case .fruitingTree: return "みが なったよ"
            }
        }
        switch self {
        case .seed, .sprout: return "\(season.japaneseName)の芽"
        case .youngTree, .tree: return "\(season.japaneseName)の木"
        case .leafyTree: return "葉っぱが育っています"
        case .fruitingTree: return "実がなりました"
        }
    }
    
    var iconName: String {
        switch self {
        case .seed, .sprout: "camera.macro"
        case .youngTree: "tree"
        case .tree: "tree.fill"
        case .leafyTree: "leaf.fill"
        case .fruitingTree: "apple.logo"
        }
    }
}

//木の育ち具合データ
struct ThoughtTreeGrowthState {
    static let treeThreshold = 2
    static let fullTreeThreshold = 4
    static let leafyTreeThreshold = 5
    static let nextSeasonThoughtThreshold = 12
    static let nextSeasonFruitThreshold = 2
    
    let season: ThoughtTreeSeason
    let totalThoughtCount: Int
    let fruitCount: Int
    let favoriteCount: Int
    let definitionCount: Int
    let changedThoughtCount: Int
    let reflectedCount: Int
    
    var totalThoughts: Int { totalThoughtCount }
    
    var phase: ThoughtTreeGrowthPhase { totalThoughtCount <= 1 && fruitCount == 0 ? .sprout : .tree }
    
    var stage: ThoughtTreeGrowthStage {
        if totalThoughtCount == 0 { return .seed }
        if visibleFruitCount > 0 { return .fruitingTree }
        if totalThoughtCount == 1 { return .sprout }
        if totalThoughtCount <= 3 { return .youngTree }
        if totalThoughtCount >= Self.leafyTreeThreshold { return .leafyTree }
        return .tree
    }
    
    var isReadyForNextSeason: Bool {
        totalThoughtCount >= Self.nextSeasonThoughtThreshold &&
        visibleFruitCount >= Self.nextSeasonFruitThreshold
    }
    
    var thoughtsUntilTree: Int { phase == .tree ? 0 : max(Self.treeThreshold - totalThoughtCount, 0) }
    var thoughtsUntilFullTree: Int { max(Self.fullTreeThreshold - totalThoughtCount, 0) }
    var thoughtsUntilLeafyTree: Int { max(Self.leafyTreeThreshold - totalThoughtCount, 0) }
    
    func statusTitle(preschool: Bool) -> String {
        return stage.title(season: season, preschool: preschool)
    }
    
    func statusSummary(preschool: Bool) -> String {
        if isReadyForNextSeason {
            return preschool ? "みが つぎの めに つながるよ" : "実が次の季節の芽につながります"
        }
        if visibleFruitCount > 0 {
            return preschool ? "だいじな かんがえが みに なったよ" : "大事な考えが実になりました"
        }
        switch stage {
        case .seed:
            return preschool ? "かんがえの きせつが はじまったよ" : "考えの季節が始まりました"
        case .sprout:
            return preschool ? "あと すこしで \(season.japaneseName)の きに なるよ" : "あと少し考えると、\(season.japaneseName)の木になります"
        case .youngTree, .tree:
            return preschool ? "かんがえが そだって、きに なったよ" : "考えが育って、木になりました"
        case .leafyTree:
            return preschool ? "かんがえるほど、はっぱが ふえるよ" : "考えるほど、葉っぱが増えます"
        case .fruitingTree:
            return preschool ? "だいじな かんがえが みに なったよ" : "大事な考えが実になりました"
        }
    }
    
    func nextStageTitle(preschool: Bool) -> String {
        if isReadyForNextSeason {
            return preschool ? "\(season.nextSeason.japaneseName)の め" : "\(season.nextSeason.japaneseName)の芽"
        }
        if thoughtsUntilTree > 0 {
            return preschool ? "\(season.japaneseName)の き" : "\(season.japaneseName)の木"
        }
        if thoughtsUntilFullTree > 0 {
            return preschool ? "おおきな \(season.japaneseName)の き" : "しっかりした\(season.japaneseName)の木"
        }
        if thoughtsUntilLeafyTree > 0 {
            return preschool ? "はっぱの き" : "葉っぱが育つ木"
        }
        if visibleFruitCount == 0 {
            return preschool ? "みの なる き" : "実のなる木"
        }
        return preschool ? "つぎの きせつの じゅんび" : "次の季節への準備"
    }
    
    func nextActionText(preschool: Bool) -> String {
        if thoughtsUntilTree > 0 {
            return preschool
            ? "あと \(thoughtsUntilTree)こ かんがえると、きに なるよ"
            : "あと\(thoughtsUntilTree)つ考えると木になります"
        }
        if thoughtsUntilFullTree > 0 {
            return preschool
            ? "あと \(thoughtsUntilFullTree)こで、きが おおきく なるよ"
            : "あと\(thoughtsUntilFullTree)つ考えると木が大きくなります"
        }
        if thoughtsUntilLeafyTree > 0 {
            return preschool
            ? "あと \(thoughtsUntilLeafyTree)こで、はっぱが ふえるよ"
            : "あと\(thoughtsUntilLeafyTree)つ考えると葉っぱが増えます"
        }
        if visibleFruitCount == 0 {
            return preschool
            ? "たいせつな ことを かくと みが なるよ"
            : "自分で見つけた価値を残すと、実になります"
        }
        if !isReadyForNextSeason {
            let thoughtsNeeded = max(Self.nextSeasonThoughtThreshold - totalThoughtCount, 0)
            let fruitsNeeded = max(Self.nextSeasonFruitThreshold - visibleFruitCount, 0)
            if thoughtsNeeded > 0 {
                return preschool ? "あと \(thoughtsNeeded)こで、つぎの きせつの じゅんび" : "あと\(thoughtsNeeded)つ考えると、次の季節への準備が進みます"
            }
            return preschool ? "あと \(fruitsNeeded)この みで、つぎの きせつへ" : "あと\(fruitsNeeded)つ実がなると、次の季節への準備が整います"
        }
        return preschool ? "きせつが かわると、つぎの めから はじまるよ" : "季節が変わると、次の芽から始まります"
    }
    
    var visibleLeafCount: Int {
        guard phase == .tree else { return 0 }
        return min(max(totalThoughtCount - 4, 0), 26)
    }
    
    var visibleFruitCount: Int { min(fruitCount, 9) }

    static func make(
        sessions: [ThinkingSession],
        definitions: [DefinitionEntry],
        season: ThoughtTreeSeason,
        date: Date = Date(),
        calendar: Calendar = .current
    ) -> Self {
        _ = date
        _ = calendar
        let favorites = sessions.filter(\.isFavorite).count + definitions.filter(\.isFavorite).count
        let changed = sessions.filter(\.hasOpinionChanged).count
        let reflected = sessions.filter {
            !$0.isStillThinking && !$0.finalThought.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }.count
        return Self(
            season: season,
            totalThoughtCount: sessions.count + definitions.count,
            fruitCount: sessions.filter(\.bearsFruit).count + definitions.filter(\.isFavorite).count,
            favoriteCount: favorites,
            definitionCount: definitions.count,
            changedThoughtCount: changed,
            reflectedCount: reflected
        )
    }
}
