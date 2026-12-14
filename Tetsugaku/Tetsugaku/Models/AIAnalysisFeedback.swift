import Foundation

//ヒント反応
enum AIAnalysisFeedback: String, Codable {
    case helpful
    case notQuite
    case retryRequested
    case none
    
    func displayName(for ageMode: AgeMode) -> String {
        let child = ageMode == .preschool
        switch self {
        case .helpful: return child ? "わかった" : "なるほど"
        case .notQuite: return child ? "ちょっと ちがう" : "少し違う"
        case .retryRequested: return child ? "もういちど" : "もう一度見たい"
        case .none: return ""
        }
    }
}
