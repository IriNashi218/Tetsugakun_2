import Foundation

//年齢
enum AgeMode: String, CaseIterable, Identifiable, Codable {
    case preschool
    case elementary
    case juniorHigh
    case adult
    
    var id: Self { self }
    
    //年齢モード名
    var displayName: String {
        switch self {
        case .preschool: "ちいさいこ"
        case .elementary: "小学生"
        case .juniorHigh: "中学生"
        case .adult: "高校生以上・大人"
        }
    }
    
    init(ageGroup: String) {
        switch ageGroup {
        case "ちいさいこ": self = .preschool
        case "小学生": self = .elementary
        case "中学生": self = .juniorHigh
        default: self = .adult
        }
    }
}
