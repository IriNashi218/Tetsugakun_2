import Foundation

enum ServerAIAnalysisServiceError: LocalizedError {
    case notConfigured
    case invalidResponse
    case httpError(Int)
    
    var errorDescription: String? {
        switch self {
        case .notConfigured: return "server provider is not configured"
        case .invalidResponse: return "server returned an invalid response"
        case .httpError(let status): return "server returned HTTP \(status)"
        }
    }
}

//サーバー
struct ServerAIAnalysisService: AIAnalysisServiceProtocol {
    let endpointURL: URL?
    var session: URLSession = .shared
    var fallbackService: any AIAnalysisServiceProtocol = MockAIAnalysisService()
    
    func analyze(request: AIAnalysisRequest) async throws -> AIAnalysisResult {
        do {
            guard let endpointURL else { throw ServerAIAnalysisServiceError.notConfigured }
            var urlRequest = URLRequest(url: endpointURL)
            urlRequest.httpMethod = "POST"
            urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
            urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
            urlRequest.timeoutInterval = 30
            urlRequest.httpBody = try JSONEncoder().encode(request)
            
            let (data, response) = try await session.data(for: urlRequest)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw ServerAIAnalysisServiceError.invalidResponse
            }
            guard (200...299).contains(httpResponse.statusCode) else {
                throw ServerAIAnalysisServiceError.httpError(httpResponse.statusCode)
            }
            var result = try JSONDecoder().decode(AIAnalysisResult.self, from: data)
            result.generatedByOpenAI = httpResponse.value(forHTTPHeaderField: "X-Tetsugaku-Analysis-Source") == "openai"
            result.usedServerFallback = !result.generatedByOpenAI
            return result
        } catch {
            var result = try await fallbackService.analyze(request: request)
            result.usedServerFallback = true
            return result
        }
    }
}
