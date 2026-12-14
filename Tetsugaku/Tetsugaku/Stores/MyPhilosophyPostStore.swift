import Foundation
import Combine

//広場
@MainActor
final class MyPhilosophyPostStore: ObservableObject {
    @Published private(set) var posts: [MyPhilosophyPost] = []
    private var loadError: Error?
    private let fileURL: URL
    
    init(fileURL: URL? = nil) {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.fileURL = fileURL ?? documents.appendingPathComponent("my_philosophy_posts.json")
        load()
    }
    
    var visiblePosts: [MyPhilosophyPost] { posts.filter(\.isPublic) }
    var myPosts: [MyPhilosophyPost] { posts }
    
    func post(forSessionID id: UUID) -> MyPhilosophyPost? {
        posts.first { $0.sourceSessionId == id }
    }
    
    func post(forDefinitionID id: UUID) -> MyPhilosophyPost? {
        posts.first { $0.sourceDefinitionId == id }
    }
    
    func addPost(_ post: MyPhilosophyPost) throws {
        _ = try upsertPost(post)
    }
    
    //重複防止
    @discardableResult
    func upsertPost(_ post: MyPhilosophyPost) throws -> MyPhilosophyPost {
        if let loadError { throw loadError }
        if let index = matchingSourceIndex(for: post) {
            let old = posts[index]
            let updated = MyPhilosophyPost(
                id: old.id,
                sourceSessionId: post.sourceSessionId,
                sourceDefinitionId: post.sourceDefinitionId,
                postType: post.postType,
                themeTitle: post.themeTitle,
                bodyText: post.bodyText,
                rootKeywords: post.rootKeywords,
                philosophyFields: post.philosophyFields,
                ageMode: post.ageMode,
                isPublic: post.isPublic,
                createdAt: old.createdAt,
                monthKey: old.monthKey,
                reactions: old.reactions
            )
            posts[index] = updated
            try persistOrRollback { self.posts[index] = old }
            return updated
        }
        
        posts.insert(post, at: 0)
        try persistOrRollback { self.posts.removeAll { $0.id == post.id } }
        return post
    }
    
    func toggleReaction(_ reaction: MyPhilosophyReaction, for post: MyPhilosophyPost) throws {
        if let loadError { throw loadError }
        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
        let old = posts[index].reactions
        if posts[index].reactions.contains(reaction) {
            posts[index].reactions.removeAll { $0 == reaction }
        } else {
            posts[index].reactions.append(reaction)
        }
        try persistOrRollback { self.posts[index].reactions = old }
    }
    
    func toggleVisibility(for post: MyPhilosophyPost) throws {
        if let loadError { throw loadError }
        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
        posts[index].isPublic.toggle()
        try persistOrRollback { self.posts[index].isPublic.toggle() }
    }
    
    func deletePost(_ post: MyPhilosophyPost) throws {
        if let loadError { throw loadError }
        guard let index = posts.firstIndex(where: { $0.id == post.id }) else { return }
        let removed = posts.remove(at: index)
        try persistOrRollback { self.posts.insert(removed, at: index) }
    }
    
    private func persistOrRollback(_ rollback: () -> Void) throws {
        do { try save() } catch { rollback(); throw error }
    }
    
    private func matchingSourceIndex(for post: MyPhilosophyPost) -> Int? {
        if let id = post.sourceSessionId {
            return posts.firstIndex { $0.sourceSessionId == id }
        }
        if let id = post.sourceDefinitionId {
            return posts.firstIndex { $0.sourceDefinitionId == id }
        }
        return nil
    }
    
    private func save() throws {
        if let loadError { throw loadError }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode(posts).write(to: fileURL, options: .atomic)
    }
    
    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            posts = try decoder.decode([MyPhilosophyPost].self, from: Data(contentsOf: fileURL))
                .sorted { $0.createdAt > $1.createdAt }
        } catch {
            loadError = error
            print("タイムラインの読み込みに失敗しました: \(error.localizedDescription)")
        }
    }
}
