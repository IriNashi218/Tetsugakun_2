import SwiftUI

enum QuoteTextKind {
    case directQuote
    case paraphrase
    case concept
    case representativeStory
    case attributedIdea

    func label(for ageMode: AgeMode) -> String {
        let child = ageMode == .preschool
        switch self {
        case .directQuote: return child ? "ことば" : "引用"
        case .paraphrase: return child ? "かんがえかた" : "考え方"
        case .concept: return child ? "かんがえの なまえ" : "概念"
        case .representativeStory: return child ? "おはなし" : "代表的な話"
        case .attributedIdea: return child ? "つたわる かんがえ" : "伝わる考え"
        }
    }
}

//今日の名言一つ分
struct QuoteOfTheDay: Identifiable {
    let id: String
    let quoteText: String
    let authorName: String
    let shortDescription: String
    let preschoolQuoteText: String
    let preschoolDescription: String
    let imageName: String
    let placeholderEmoji: String
    var quoteKind: QuoteTextKind = .paraphrase
    var preschoolQuoteKind: QuoteTextKind = .paraphrase
    var attribution: String? = nil
    
    func displayedQuote(for ageMode: AgeMode) -> String {
        ageMode == .preschool ? preschoolQuoteText : quoteText
    }
    
    func displayedDescription(for ageMode: AgeMode) -> String {
        ageMode == .preschool ? preschoolDescription : shortDescription
    }
    
    func displayedKind(for ageMode: AgeMode) -> QuoteTextKind {
        ageMode == .preschool ? preschoolQuoteKind : quoteKind
    }

    func formattedQuote(for ageMode: AgeMode) -> String {
        let text = displayedQuote(for: ageMode)
        let kind = displayedKind(for: ageMode)
        return kind == .directQuote ? "「\(text)」" : "\(kind.label(for: ageMode))：\(text)"
    }

    func displayedAttribution(for ageMode: AgeMode) -> String? {
        ageMode == .preschool ? nil : attribution
    }

    var imageAccentColor: Color? {
        switch imageName {
        case "sokuratesu": Color(red: 0.77, green: 0.84, blue: 0.98)
        case "kanto": Color(red: 0.88, green: 0.79, blue: 0.94)
        case "puraton": Color(red: 0.72, green: 0.87, blue: 0.93)
        case "nitye": Color(red: 0.96, green: 0.78, blue: 0.71)
        case "epikurosu": Color(red: 0.83, green: 0.91, blue: 0.72)
        case "ruso": Color(red: 0.72, green: 0.88, blue: 0.78)
        case "marukusu": Color(red: 0.94, green: 0.74, blue: 0.72)
        case "arisutoteresu": Color(red: 0.96, green: 0.86, blue: 0.66)
        case "dekaruto": Color(red: 0.74, green: 0.84, blue: 0.95)
        case "voruteru": Color(red: 0.91, green: 0.81, blue: 0.67)
        default: nil
        }
    }
}
