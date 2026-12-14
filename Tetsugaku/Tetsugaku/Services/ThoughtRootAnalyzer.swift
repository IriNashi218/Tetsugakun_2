//
//  ThoughtRootAnalyzer.swift
//  Tetsugaku
//

import Foundation
import NaturalLanguage

nonisolated struct ThoughtRootAnalyzer {
    struct RootKeyword: Identifiable, Equatable {
        let id = UUID()
        let word: String
        let count: Int
    }
    
    private static let stopWords: Set<String> = [
        "こと", "もの", "ため", "よう", "それ", "これ", "あれ", "人", "自分", "何", "いつ", "どこ",
        "の", "ん", "そう", "感じ", "思う", "考える", "思い", "思っ", "おもう", "おもい", "おもっ",
        "です", "ます", "でし", "まし", "ない", "なく", "たい", "れる", "られる", "だっ", "だろう",
        "する", "なる", "ある", "いる", "できる", "いう", "って", "から", "まで", "より", "だけ",
        "でも", "けど", "ので", "なら", "たり", "どう", "なん", "とき", "そして", "だから"
    ]

    /// 名詞・形容詞と、品詞を判定できなかった日本語の単語を集計する。
    static func extractTopRoots(from texts: [String], limit: Int = 4) -> [RootKeyword] {
        let combined = texts.joined(separator: "\n")
        guard !combined.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return []
        }
        
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = combined
        
        var frequency: [String: Int] = [:]
        
        let options: NLTagger.Options = [.omitPunctuation, .omitWhitespace, .omitOther]
        tagger.enumerateTags(in: combined.startIndex..<combined.endIndex, unit: .word, scheme: .lexicalClass, options: options) { tag, tokenRange in
            let word = String(combined[tokenRange]).trimmingCharacters(in: .whitespacesAndNewlines)
            guard word.count >= 2, !stopWords.contains(word) else { return true }

            // 日本語の品詞情報がない環境でも、NLTagger の単語境界は利用できる。
            let unclassifiedJapanese = (tag == .otherWord || tag == nil)
                && word.range(of: #"[\p{Han}\p{Hiragana}\p{Katakana}]"#, options: .regularExpression) != nil
            if tag == .noun || tag == .adjective || unclassifiedJapanese {
                frequency[word, default: 0] += 1
            }
            return true
        }
        
        return frequency
            .sorted { lhs, rhs in
                if lhs.value == rhs.value { return lhs.key < rhs.key }
                return lhs.value > rhs.value
            }
            .prefix(limit)
            .map { RootKeyword(word: $0.key, count: $0.value) }
    }
}
