import Foundation
import Combine

//AI管理クラス
@MainActor
final class AISettingsStore: ObservableObject {
    @Published var providerType: AIProviderType {
        didSet { defaults.set(providerType.rawValue, forKey: Self.providerKey) }
    }
    @Published var serverURLString: String {
        didSet { defaults.set(serverURLString, forKey: Self.serverURLKey) }
    }
    
    private let defaults: UserDefaults
    private static let providerKey = "aiProviderType"
    private static let serverURLKey = "aiServerURL"
    static let defaultServerURL = "http://localhost:3000/analyze"
    
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let saved = defaults.string(forKey: Self.providerKey)
        self.providerType = AIProviderType(rawValue: saved ?? "") ?? .mock
        self.serverURLString = defaults.string(forKey: Self.serverURLKey) ?? Self.defaultServerURL
    }
    
    var serverURL: URL? { URL(string: serverURLString.trimmingCharacters(in: .whitespacesAndNewlines)) }
}
