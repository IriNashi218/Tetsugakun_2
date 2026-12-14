import Foundation

//AI分析設定
enum AIProviderType: String, CaseIterable, Identifiable, Codable {
    case mock
    case server
    
    var id: Self { self }
    var displayName: String {
        switch self {
        case .mock: return "用意されたヒント"
        case .server: return "サーバー"
        }
    }
}
