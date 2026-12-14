import Foundation
import Combine

//定義管理
@MainActor
final class DefinitionStore: ObservableObject {
    @Published private(set) var definitions: [DefinitionEntry] = []
    
    private var loadError: Error?
    private let fileURL: URL
    
    init(fileURL: URL? = nil) {
        self.fileURL = fileURL ?? Self.defaultFileURL
        loadDefinitions()
    }
    
    func addDefinition(_ definition: DefinitionEntry) throws {
        if let loadError { throw loadError }
        definitions.insert(definition, at: 0)
        
        do {
            try saveDefinitions()
        } catch {
            definitions.removeAll { $0.id == definition.id }
            throw error
        }
    }
    
    func definitions(for word: String) -> [DefinitionEntry] {
        let normalizedWord = Self.normalized(word)
        return definitions
            .filter { Self.normalized($0.word) == normalizedWord }
            .sorted { $0.updatedAt > $1.updatedAt }
    }
    
    func previousDefinition(before current: DefinitionEntry) -> DefinitionEntry? {
        definitions(for: current.word)
            .filter { $0.id != current.id && $0.updatedAt < current.updatedAt }
            .max { $0.updatedAt < $1.updatedAt }
    }
    
    func definitionsGroupedByWord() -> [String: [DefinitionEntry]] {
        let groups = Dictionary(grouping: definitions) { Self.normalized($0.word) }
        return groups.reduce(into: [:]) { result, item in
            let sorted = item.value.sorted { $0.updatedAt < $1.updatedAt }
            guard let displayWord = sorted.last?.word else { return }
            result[displayWord] = sorted
        }
    }
    
    func toggleFavorite(for definition: DefinitionEntry) throws {
        if let loadError { throw loadError }
        guard let index = definitions.firstIndex(where: { $0.id == definition.id }) else { return }
        definitions[index].isFavorite.toggle()
        do {
            try saveDefinitions()
        } catch {
            definitions[index].isFavorite.toggle()
            throw error
        }
    }
    
    private func saveDefinitions() throws {
        if let loadError { throw loadError }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(definitions)
        try data.write(to: fileURL, options: .atomic)
    }
    
    private func loadDefinitions() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            definitions = try decoder.decode([DefinitionEntry].self, from: data)
                .sorted { $0.updatedAt > $1.updatedAt }
        } catch {
            loadError = error
            definitions = []
            print("定義の読み込みに失敗しました: \(error.localizedDescription)")
        }
    }
    
    private static var defaultFileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("definition_entries.json")
    }
    
    private static func normalized(_ word: String) -> String {
        word
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .widthInsensitive], locale: .current)
    }
}
