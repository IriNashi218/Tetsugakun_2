import Foundation

//こたえから質問
enum DisplayTextBuilder {
    static func subject(from title: String) -> String {
        var result = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let suffixes = ["とは何か？", "とは何か?", "とは何？", "とは何?", "って何？", "って何?", "って なに？", "って なに?"]
        if let suffix = suffixes.first(where: { result.hasSuffix($0) }) {
            result.removeLast(suffix.count)
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    //理由を聞く関数
    static func reasonTitle(
        themeTitle _: String,
        selectedChoice: String?,
        ageMode: AgeMode
    ) -> String {
        guard let selectedChoice, !selectedChoice.isEmpty else {
            return ageMode == .preschool
            ? "えらんだら、どうしてか かいてみよう"
            : "選んだら、理由を書いてみよう"
        }
        if ageMode == .preschool {
            return "「\(selectedChoice)」を えらんだ りゆうは？"
        }
        return "「\(selectedChoice)」を選んだ理由は？"
    }
    
    //入力案内
    static func reasonPlaceholder(selectedChoice: String?, ageMode: AgeMode) -> String {
        guard let selectedChoice, !selectedChoice.isEmpty else {
            return ageMode == .preschool ? "みじかく かいてみよう" : "短く書いてみよう"
        }
        if ageMode == .preschool {
            return "えらんだ きもちの りゆうを かいてみよう"
        }
        return "「\(selectedChoice)」を選んだ理由を、短く書いてみよう"
    }
}
