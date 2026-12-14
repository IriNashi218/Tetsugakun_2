//
//  PhilosophyExperienceComponents.swift
//  Tetsugaku
//


import SwiftUI

// MARK: - 問いと分類
extension PhilosophyTheme {
    var philosophyFields: [String] {
        var result: [String] = []
        func add(_ values: String...) { for value in values where !result.contains(value) { result.append(value) } }
        
        if title.contains("AI") { add("認識論", "AI倫理", "科学哲学") }
        if title.contains("SNS") || title.contains("検索") || title.contains("情報") { add("認識論", "AI倫理") }
        if title.contains("自由") { add("実存哲学", "政治哲学", "倫理学") }
        if title.contains("自分らしさ") || title.contains("生き方") { add("実存哲学", "人間論") }
        if title.contains("友達") || title.contains("うそ") || title.contains("約束") { add("倫理学", "言語哲学") }
        if title.contains("やさし") { add("倫理学", "東洋哲学") }
        if title.contains("正し") || title.contains("多数決") || title.contains("公平") || title.contains("平等") { add("倫理学", "論理学", "政治哲学") }
        if title.contains("知って") || title.contains("疑う") || title.contains("信じ") { add("認識論") }
        if title.contains("幸せ") || title.contains("心") || title.contains("ひとり") || title.contains("頑張りすぎ") { add("心の哲学", "東洋哲学", "倫理学") }
        if title.contains("ルール") { add("倫理学", "政治哲学", "東洋哲学") }
        if title.contains("言葉") || title.contains("本音") { add("言語哲学") }
        if title.contains("美し") { add("美学") }
        if category == "社会" { add("政治哲学") }
        if category == "AI・SNS" { add("AI倫理") }
        if result.isEmpty { add(category == "自分" ? "実存哲学" : "倫理学") }
        return Array(result.prefix(3))
    }
}

enum DefinitionPhilosophyFields {
    static func fields(for word: String) -> [String] {
        let normalized = word.folding(options: [.caseInsensitive, .widthInsensitive], locale: .current)
        if normalized.contains("自由") || normalized.contains("じゆう") { return ["実存哲学", "政治哲学"] }
        if normalized.contains("友達") || normalized.contains("ともだち") { return ["倫理学", "言語哲学"] }
        if normalized.contains("正し") || normalized.contains("ただし") { return ["倫理学", "論理学"] }
        if normalized.contains("やさし") { return ["倫理学", "東洋哲学"] }
        if normalized.contains("信じ") || normalized.contains("疑") || normalized.contains("しんじ") { return ["認識論"] }
        if normalized.contains("美し") || normalized.contains("きれい") { return ["美学"] }
        if normalized.contains("幸せ") || normalized.contains("こころ") { return ["心の哲学", "倫理学"] }
        if normalized.contains("ルール") || normalized.contains("公平") || normalized.contains("平等") { return ["政治哲学", "倫理学"] }
        return ["言語哲学"]
    }
}

enum PhilosophyFieldStyle {
    static func color(for field: String) -> Color {
        switch field {
        case "倫理学", "よいことを かんがえる": .pink
        case "認識論", "ほんとうかな？を かんがえる": .blue
        case "言語哲学", "ことばを かんがえる": .teal
        case "実存哲学", "じぶんを かんがえる": .purple
        case "政治哲学": .green
        case "論理学": .orange
        case "AI倫理": .red
        case "東洋哲学", "こころを みつめる": .mint
        case "科学哲学": .cyan
        case "美学": .indigo
        default: .indigo
        }
    }
    
    static func preschoolName(for field: String) -> String {
        switch field {
        case "倫理学", "政治哲学": "よいことを かんがえる"
        case "認識論", "科学哲学", "AI倫理": "ほんとうかな？を かんがえる"
        case "言語哲学": "ことばを かんがえる"
        case "実存哲学", "人間論": "じぶんを かんがえる"
        case "東洋哲学", "心の哲学": "こころを みつめる"
        default: "いろいろに かんがえる"
        }
    }
    
    static func friendlyName(for field: String) -> String {
        switch field {
        case "倫理学", "政治哲学": "よいことを考える"
        case "認識論", "科学哲学", "AI倫理": "ほんとうかな？の考え"
        case "言語哲学": "ことばの考え"
        case "実存哲学", "人間論": "自分らしさの考え"
        case "論理学": "すじみちの考え"
        case "東洋哲学", "心の哲学": "こころを見つめる"
        case "美学": "きれいを考える"
        default: "いろいろにつなげる"
        }
    }
    
    static func fruitText(for field: String) -> String {
        switch field {
        case "倫理学": "よいことについて考えた"
        case "認識論": "信じることを確かめた"
        case "言語哲学": "言葉の意味を問い直した"
        case "実存哲学": "自分の選び方を考えた"
        case "政治哲学": "みんなの暮らしを考えた"
        case "論理学": "理由と筋道を確かめた"
        case "AI倫理": "AIとの付き合い方を考えた"
        case "東洋哲学": "人や心との関わりを見つめた"
        default: "新しい見方につながった"
        }
    }
}

// MARK: - タグ
struct PhilosophyFieldTagsView: View {
    let fields: [String]
    let ageMode: AgeMode
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(fields.prefix(ageMode == .preschool ? 1 : 3), id: \.self) { field in
                    let color = PhilosophyFieldStyle.color(for: field)
                    VStack(spacing: 1) {
                        Text(ageMode == .preschool ? PhilosophyFieldStyle.preschoolName(for: field) : PhilosophyFieldStyle.friendlyName(for: field))
                            .font(.caption2.bold())
                        if ageMode != .preschool {
                            Text(field).font(.system(size: 8, weight: .medium)).opacity(0.72)
                        }
                    }
                    .foregroundStyle(color)
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .background(color.opacity(0.1)).clipShape(Capsule())
                }
            }
        }
    }
}

struct PhilosophyFruitView: View {
    let fields: [String]
    let ageMode: AgeMode
    
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(fields.prefix(2), id: \.self) { field in
                let color = PhilosophyFieldStyle.color(for: field)
                HStack(alignment: .top, spacing: 9) {
                    Circle().fill(color).frame(width: 10, height: 10).padding(.top, 4)
                    if ageMode == .preschool {
                        Text(PhilosophyFieldStyle.preschoolName(for: field)).font(.subheadline.bold())
                    } else {
                        Text(field).font(.subheadline.bold())
                        Text("：\(PhilosophyFieldStyle.fruitText(for: field))")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

// MARK: - 問いのヒント
struct PhilosophyHintView: View {
    let text: String
    let preschoolText: String
    let ageMode: AgeMode
    var thinker: String = ""
    
    var body: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: "sparkles").foregroundStyle(.purple)
            Text(ageMode == .preschool ? preschoolText : (thinker.isEmpty ? text : "\(thinker)のヒント：\(text)"))
                .font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(11)
        .background(Color.purple.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct ThinkingPromptChipsView: View {
    let prompts: [String]
    let ageMode: AgeMode
    
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(ageMode == .preschool ? "かんがえる ヒント" : "考えるヒント").font(.caption.bold()).foregroundStyle(.secondary)
            HStack(spacing: 6) {
                ForEach(prompts.prefix(3), id: \.self) { prompt in
                    Text(prompt).font(.caption.bold()).padding(.horizontal, 8).padding(.vertical, 6)
                        .background(Color.orange.opacity(0.11)).clipShape(Capsule())
                }
            }
        }
    }
}
