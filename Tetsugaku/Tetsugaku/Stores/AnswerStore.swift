import Foundation
import Combine

//回答よみこみ保存
@MainActor
final class AnswerStore: ObservableObject {
    @Published private(set) var answers: [PhilosophyAnswer] = []

    private let fileURL: URL

    init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? Self.defaultFileURL
        loadAnswers()
    }

    //回答追加＆JSONファイル保存
    func addAnswer(_ answer: PhilosophyAnswer) throws {
        answers.insert(answer, at: 0)

        do {
            try saveAnswers()
        } catch {
            //保存失敗→戻す
            answers.removeAll { $0.id == answer.id }
            throw error
        }
    }

    private func saveAnswers() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(answers)
        try data.write(to: fileURL, options: .atomic)
    }

    private func loadAnswers() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return
        }

        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            answers = try decoder.decode([PhilosophyAnswer].self, from: data)
                .sorted { $0.createdAt > $1.createdAt }
        } catch {
            //読み込み失敗→空の一覧から
            answers = []
            print("保存済み回答の読み込みに失敗しました: \(error.localizedDescription)")
        }
    }

    private static var defaultFileURL: URL {
        let documentsDirectory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
        return documentsDirectory.appendingPathComponent("philosophy_answers.json")
    }
}
