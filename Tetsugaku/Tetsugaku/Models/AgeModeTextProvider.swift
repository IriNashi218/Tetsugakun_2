import Foundation

/// 年代別の言葉
struct AgeModeTextProvider {
    let ageMode: AgeMode
    
    var isPreschool: Bool { ageMode == .preschool }
    
    func text(_ standard: String, preschool: String) -> String {
        isPreschool ? preschool : standard
    }
    
    func step(_ current: Int, total: Int = 6) -> String {
        "\(current) / \(total)"
    }
    
    var todayQuestion: String { text("今日の問い", preschool: "きょうの もんだい") }
    var chooseTheme: String { text("テーマを選ぶ", preschool: "ことばを えらぶ") }
    var definitionLab: String { text("ことばの定義ラボ", preschool: "ことばの いみをかんがえよう！") }
    var learn: String { text("学ぶ", preschool: "まなぶ") }
    var myPhilosophy: String { text("マイ哲学", preschool: "わたし・ぼくの かんがえ") }
    var next: String { text("次へ", preschool: "つぎへ") }
    var save: String { text("保存", preschool: "ほぞん") }
    var home: String { text("ホームへ戻る", preschool: "さいしょに もどる") }
    var thoughtMap: String { text("考えのつながりを見る", preschool: "かんがえの つながりを みよう！") }
    var history: String { text("履歴を見る", preschool: "これまでを みる") }
    var details: String { text("詳しく見る", preschool: "もっと みる") }
    var reflection: String { text("振り返り", preschool: "ふりかえり") }
    var saved: String { text("保存しました", preschool: "ほぞん できたよ") }
    var finishedWriting: String { text("考えを最後まで書けました", preschool: "さいごまで かけたね!") }
}

extension AgeMode {
    var uiText: AgeModeTextProvider { AgeModeTextProvider(ageMode: self) }
}
