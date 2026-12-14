import Foundation
import Combine

//設定管理
@MainActor
final class AppSettingsStore: ObservableObject {
    @Published var ageMode: AgeMode {
        didSet { defaults.set(ageMode.rawValue, forKey: Self.ageModeKey) }
    }
    
    private let defaults: UserDefaults
    private static let ageModeKey = "selectedAgeMode"
    
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let savedValue = defaults.string(forKey: Self.ageModeKey)
        self.ageMode = AgeMode(rawValue: savedValue ?? "") ?? .juniorHigh
    }
}
