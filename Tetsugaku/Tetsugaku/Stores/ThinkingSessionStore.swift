import Foundation
import Combine

//考え保存→使えるように
@MainActor
final class ThinkingSessionStore: ObservableObject {
    @Published private(set) var sessions: [ThinkingSession] = []
    
    private var loadError: Error?
    private let fileURL: URL
    private let legacyFileURL: URL
    
    init(fileURL: URL? = nil) {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.fileURL = fileURL ?? documents.appendingPathComponent("thinking_sessions.json")
        self.legacyFileURL = documents.appendingPathComponent("philosophy_answers.json")
        loadSessions()
    }
    
    func addSession(_ session: ThinkingSession) throws {
        if let loadError { throw loadError }
        sessions.insert(session, at: 0)
        do {
            try saveSessions()
        } catch {
            sessions.removeAll { $0.id == session.id }
            throw error
        }
    }
    
    func toggleFavorite(for session: ThinkingSession) throws {
        if let loadError { throw loadError }
        guard let index = sessions.firstIndex(where: { $0.id == session.id }) else { return }
        sessions[index].isFavorite.toggle()
        do {
            try saveSessions()
        } catch {
            sessions[index].isFavorite.toggle()
            throw error
        }
    }
    
    func sessions(for themeTitle: String) -> [ThinkingSession] {
        let normalizedTitle = Self.normalizedThemeTitle(themeTitle)
        return sessions
            .filter { Self.normalizedThemeTitle($0.themeTitle) == normalizedTitle }
            .sorted { $0.updatedAt > $1.updatedAt }
    }
    
    //同じテーマの直近の記録探す
    func previousSession(before currentSession: ThinkingSession) -> ThinkingSession? {
        sessions
            .filter {
                $0.id != currentSession.id &&
                ($0.themeId == currentSession.themeId ||
                 Self.normalizedThemeTitle($0.themeTitle) == Self.normalizedThemeTitle(currentSession.themeTitle)) &&
                $0.updatedAt < currentSession.updatedAt
            }
            .max { $0.updatedAt < $1.updatedAt }
    }
    
    //同じテーマの記録をテーマごと
    //それぞれ古い順に
    func sessionsGroupedByTheme() -> [String: [ThinkingSession]] {
        let grouped = Dictionary(grouping: sessions) {
            Self.normalizedThemeTitle($0.themeTitle)
        }
        
        return grouped.reduce(into: [:]) { result, item in
            guard let displayTitle = item.value
                .sorted(by: { $0.updatedAt > $1.updatedAt })
                .first?.themeTitle else { return }
            result[displayTitle] = item.value.sorted { $0.updatedAt < $1.updatedAt }
        }
    }
    
    private static func normalizedThemeTitle(_ title: String) -> String {
        title
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .widthInsensitive], locale: .current)
    }
    
    private func saveSessions() throws {
        if let loadError { throw loadError }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode(sessions).write(to: fileURL, options: .atomic)
    }
    
    private func loadSessions() {
        if FileManager.default.fileExists(atPath: fileURL.path) {
            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                sessions = try decoder.decode([ThinkingSession].self, from: Data(contentsOf: fileURL))
                    .sorted { $0.updatedAt > $1.updatedAt }
                return
            } catch {
                loadError = error
                print("思考セッションの読み込みに失敗しました: \(error.localizedDescription)")
            }
            return
        }
        
        migrateLegacyAnswersIfNeeded()
    }
    
    private func migrateLegacyAnswersIfNeeded() {
        guard !FileManager.default.fileExists(atPath: fileURL.path) else { return }
        guard FileManager.default.fileExists(atPath: legacyFileURL.path) else { return }
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let answers = try decoder.decode([PhilosophyAnswer].self, from: Data(contentsOf: legacyFileURL))
            sessions = answers.map(Self.makeSession)
                .sorted { $0.updatedAt > $1.updatedAt }
            if !sessions.isEmpty { try saveSessions() }
        } catch {
            loadError = error
            print("過去の回答の移行に失敗しました: \(error.localizedDescription)")
        }
    }
    
    private static func makeSession(from answer: PhilosophyAnswer) -> ThinkingSession {
        ThinkingSession(
            id: answer.id,
            themeId: UUID(),
            themeTitle: answer.themeTitle,
            themeQuestion: answer.question,
            firstThought: answer.firstPosition,
            reason: answer.firstReason,
            confidenceLevel: 3,
            rootValueText: answer.rootValueText,
            rootAssumptionText: answer.rootAssumptionText,
            missingPerspectiveText: answer.missingPerspectiveText,
            closeViewText: answer.closeViewText,
            differentViewText: answer.themeDifferentViewText,
            oppositeViewText: answer.oppositeViewText,
            suspiciousAIAnswer: answer.suspiciousAIAnswer,
            suspiciousAISelectedPoints: answer.doubtAIAnswer.isEmpty ? [] : [answer.doubtAIAnswer],
            suspiciousExplanation: answer.suspiciousExplanation,
            finalThought: answer.step4Answer,
            changedPoint: "過去の形式で保存された回答です。",
            noticedPoint: answer.suspiciousExplanation,
            createdAt: answer.createdAt,
            updatedAt: answer.createdAt,
            ageMode: nil,
            responseType: nil
        )
    }
}
