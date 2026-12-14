import Foundation

//問いごとの回答を決める
enum QuestionResponseType: String, Codable {
    case yesNo
    case definition
    case judgment
    case valueChoice
    case experience
    case custom
    case openEnded
    case choice
    case dilemma
    
    var usesPositionOptions: Bool {
        switch self {
        case .yesNo, .judgment, .valueChoice, .custom, .choice, .dilemma: true
        case .definition, .experience, .openEnded: false
        }
    }
}
