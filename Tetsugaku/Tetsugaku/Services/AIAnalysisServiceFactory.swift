import Foundation

//設定に合わせる
enum AIAnalysisServiceFactory {
    static func makeService(for provider: AIProviderType, serverURL: URL?) -> any AIAnalysisServiceProtocol {
        switch provider {
        case .mock: return MockAIAnalysisService()
        case .server: return ServerAIAnalysisService(endpointURL: serverURL)
        }
    }
}
