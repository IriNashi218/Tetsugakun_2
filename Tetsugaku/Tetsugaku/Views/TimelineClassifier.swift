import Foundation

//投稿違い分類
struct TimelineClassifier {
    let samples: [TimelineSampleThought]
    let posts: [MyPhilosophyPost]
    let child: Bool
    
    func allThoughts(for monthlyTheme: PhilosophyTheme) -> [TimelineSampleThought] {
        uniqueSamples(samples.filter { $0.themeTitle == monthlyTheme.title })
    }
    
    func nearbyThoughts(basedOn reference: MyPhilosophyPost?) -> [TimelineSampleThought] {
        guard let reference else { return Array(uniqueSamples(samples).prefix(2)) }
        let referenceType = TimelineViewpointType.infer(from: reference.bodyText)
        return uniqueSamples(samples.filter { sample in
            guard sample.themeTitle == reference.themeTitle else { return false }
            let sharesRoot = !Set(sample.rootKeywords).isDisjoint(with: reference.rootKeywords)
            let sharesField = !Set(sample.philosophyFields).isDisjoint(with: reference.philosophyFields)
            return sample.viewpointType.isNear(referenceType) || (sharesRoot && sharesField)
        })
    }
    
    func differentThoughts(basedOn reference: MyPhilosophyPost?) -> [TimelineSampleThought] {
        guard let reference else { return Array(uniqueSamples(samples).dropFirst(2)) }
        let nearbyIDs = Set(nearbyThoughts(basedOn: reference).map(\.id))
        let referenceType = TimelineViewpointType.infer(from: reference.bodyText)
        return uniqueSamples(samples.filter { sample in
            guard sample.themeTitle == reference.themeTitle, !nearbyIDs.contains(sample.id) else { return false }
            let differentType = !sample.viewpointType.isNear(referenceType)
            let differentRoots = Set(sample.rootKeywords) != Set(reference.rootKeywords)
            let differentFields = Set(sample.philosophyFields) != Set(reference.philosophyFields)
            return differentType || differentRoots || differentFields
        })
    }
    
    func philosopherViews(for theme: PhilosophyTheme) -> [TimelinePhilosopherView] {
        TimelineSampleThoughts.philosopherViews(for: theme, child: child)
    }
    
    func myPosts(for theme: PhilosophyTheme? = nil) -> [MyPhilosophyPost] {
        let filtered = theme.map { selected in posts.filter { $0.themeTitle == selected.title } } ?? posts
        return uniquePosts(filtered).sorted { $0.createdAt > $1.createdAt }
    }
    
    func nearbyPosts(basedOn reference: MyPhilosophyPost, excluding postID: UUID? = nil) -> [MyPhilosophyPost] {
        let referenceType = TimelineViewpointType.infer(from: reference.bodyText)
        return uniquePosts(posts.filter { post in
            guard post.id != postID, post.themeTitle == reference.themeTitle else { return false }
            let sharesRoot = !Set(post.rootKeywords).isDisjoint(with: reference.rootKeywords)
            let sharesField = !Set(post.philosophyFields).isDisjoint(with: reference.philosophyFields)
            let nearType = TimelineViewpointType.infer(from: post.bodyText).isNear(referenceType)
            return nearType || sharesRoot || sharesField
        }).sorted { $0.createdAt > $1.createdAt }
    }
    
    func differentPosts(
        basedOn reference: MyPhilosophyPost,
        excluding postID: UUID? = nil,
        nearbyPostIDs: Set<UUID> = []
    ) -> [MyPhilosophyPost] {
        let referenceType = TimelineViewpointType.infer(from: reference.bodyText)
        return uniquePosts(posts.filter { post in
            guard post.id != postID,
                  !nearbyPostIDs.contains(post.id),
                  post.themeTitle == reference.themeTitle else { return false }
            let differentType = !TimelineViewpointType.infer(from: post.bodyText).isNear(referenceType)
            let differentRoots = Set(post.rootKeywords) != Set(reference.rootKeywords)
            let differentFields = Set(post.philosophyFields) != Set(reference.philosophyFields)
            return differentType || differentRoots || differentFields
        }).sorted { $0.createdAt > $1.createdAt }
    }
    
    func similarityReason(for sample: TimelineSampleThought, basedOn reference: MyPhilosophyPost?) -> String {
        guard let reference else { return child ? "ちかい かんがえ" : "近い考え" }
        if sample.viewpointType.isNear(TimelineViewpointType.infer(from: reference.bodyText)) {
            return child ? "ちかい みかた" : "近い見方"
        }
        if let root = Set(sample.rootKeywords).intersection(reference.rootKeywords).sorted().first {
            return child ? "おなじ ねっこ：\(root)" : "同じ根っこ：\(root)"
        }
        if let field = Set(sample.philosophyFields).intersection(reference.philosophyFields).sorted().first {
            return child ? "おなじ てつがく：\(field)" : "同じ哲学：\(field)"
        }
        return child ? "ちかい みかた" : "近い見方"
    }
    
    func differenceReason(for sample: TimelineSampleThought, basedOn reference: MyPhilosophyPost?) -> String {
        guard let reference else { return sample.displayReason }
        if !sample.viewpointType.isNear(TimelineViewpointType.infer(from: reference.bodyText)) {
            return child ? "ちがう たちばから みる" : "違う立場から見る"
        }
        if let root = sample.rootKeywords.first(where: { !reference.rootKeywords.contains($0) }) {
            return child ? "ちがう ねっこ：\(root)" : "違う根っこ：\(root)"
        }
        if let field = sample.philosophyFields.first(where: { !reference.philosophyFields.contains($0) }) {
            return child ? "べつの てつがく：\(field)" : "別の哲学：\(field)"
        }
        return child ? "おなじ といの べつの かんがえ" : "同じ問いの別の考え"
    }
    
    private func uniqueSamples(_ values: [TimelineSampleThought]) -> [TimelineSampleThought] {
        var seen = Set<String>()
        return values.filter { seen.insert($0.id).inserted }
    }
    
    private func uniquePosts(_ values: [MyPhilosophyPost]) -> [MyPhilosophyPost] {
        var seen = Set<String>()
        return values.filter { post in
            let key: String
            if let id = post.sourceSessionId { key = "session:\(id)" }
            else if let id = post.sourceDefinitionId { key = "definition:\(id)" }
            else { key = "post:\(post.id)" }
            return seen.insert(key).inserted
        }
    }
}
