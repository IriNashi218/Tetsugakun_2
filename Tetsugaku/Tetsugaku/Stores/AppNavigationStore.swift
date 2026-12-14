import Foundation
import Combine

//ホーム
@MainActor
final class AppNavigationStore: ObservableObject {
    @Published private(set) var rootID = UUID()

    func returnHome() {
        rootID = UUID()
    }
}
