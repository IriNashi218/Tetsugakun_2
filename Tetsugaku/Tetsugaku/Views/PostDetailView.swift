import SwiftUI

//投稿見る
struct PostDetailView: View {
    @EnvironmentObject private var postStore: MyPhilosophyPostStore
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var definitionStore: DefinitionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @Environment(\.dismiss) private var dismiss
    
    private let post: MyPhilosophyPost?
    private let sample: TimelineSampleThought?
    private let childOverride: Bool?
    
    init(post: MyPhilosophyPost) {
        self.post = post
        sample = nil
        childOverride = nil
    }
    
    init(sample: TimelineSampleThought, child: Bool) {
        post = nil
        self.sample = sample
        childOverride = child
    }
    
    private var displayedPost: MyPhilosophyPost? {
        guard let post else { return nil }
        return postStore.posts.first { $0.id == post.id } ?? post
    }
    private var child: Bool { childOverride ?? (displayedPost?.ageMode == .preschool) }
    private var monthlyTheme: PhilosophyTheme { MonthlyThemeProvider.theme(for: appSettings.ageMode) }
    private var themeTitle: String { displayedPost?.themeTitle ?? sample?.themeTitle ?? monthlyTheme.title }
    private var relatedTheme: PhilosophyTheme {
        SampleData.themes.first {
            $0.title == themeTitle && $0.ageMode == (child ? .preschool : appSettings.ageMode)
        } ?? SampleData.themes.first { $0.title == themeTitle } ?? monthlyTheme
    }
    private var bodyText: String { displayedPost?.bodyText ?? sample?.bodyText ?? "" }
    private var roots: [String] { displayedPost?.rootKeywords ?? sample?.rootKeywords ?? [] }
    private var fields: [String] { displayedPost?.philosophyFields ?? sample?.philosophyFields ?? [] }
    private var viewpointType: TimelineViewpointType {
        sample?.viewpointType ?? TimelineViewpointType.infer(from: bodyText)
    }
    private var viewpointLabel: String {
        if let sample { return sample.viewpointLabel }
        switch viewpointType {
        case .supportive: return child ? "たいせつにする みかた" : "大切にする見方"
        case .critical: return child ? "ほんとうかな？の みかた" : "問い直す見方"
        case .balanced: return child ? "りょうほうを みる" : "両方を比べる見方"
        case .depthFocused: return child ? "ふかく みる" : "深さを大切にする見方"
        case .question: return child ? "といを もつ" : "問いを持つ見方"
        }
    }
    private var referencePost: MyPhilosophyPost {
        displayedPost ?? MyPhilosophyPost(
            postType: .thinkingSession,
            themeTitle: themeTitle,
            bodyText: bodyText,
            rootKeywords: roots,
            philosophyFields: fields,
            ageMode: child ? .preschool : appSettings.ageMode,
            isPublic: false
        )
    }
    private var classifier: TimelineClassifier {
        TimelineClassifier(
            samples: TimelineSampleThoughts.thoughts(for: relatedTheme, child: child),
            posts: postStore.visiblePosts,
            child: child
        )
    }
    
    private var nearbySamples: [TimelineSampleThought] {
        Array(classifier.nearbyThoughts(basedOn: referencePost).filter { $0.id != sample?.id }.prefix(3))
    }
    private var nearbyPosts: [MyPhilosophyPost] {
        Array(classifier.nearbyPosts(basedOn: referencePost, excluding: displayedPost?.id).prefix(3))
    }
    private var differentSamples: [TimelineSampleThought] {
        Array(classifier.differentThoughts(basedOn: referencePost).filter { $0.id != sample?.id }.prefix(3))
    }
    private var differentPosts: [MyPhilosophyPost] {
        let nearbyIDs = Set(nearbyPosts.map(\.id))
        return Array(classifier.differentPosts(
            basedOn: referencePost,
            excluding: displayedPost?.id,
            nearbyPostIDs: nearbyIDs
        ).prefix(3))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                rootSection
                relatedSection(
                    title: child ? "ちかい かんがえ" : "近い考え",
                    icon: "arrow.triangle.branch",
                    samples: nearbySamples,
                    posts: nearbyPosts,
                    emptyText: child ? "ちかい かんがえは まだ ないよ。" : "近い考えはまだありません。",
                    isDifferent: false
                )
                relatedSection(
                    title: child ? "ちがう みかた" : "違う見方",
                    icon: "arrow.left.and.right",
                    samples: differentSamples,
                    posts: differentPosts,
                    emptyText: child ? "ちがう みかたは まだ すくないよ。" : "違う見方はまだ少ないです。",
                    isDifferent: true
                )
                philosopherSection
                if let displayedPost { reactionSection(displayedPost) }
                sourceLink
                rethinkButton
                Button(child ? "こんげつの ひろばへ もどる" : "今月のテーマ広場へ戻る") { dismiss() }
                    .frame(maxWidth: .infinity).buttonStyle(.bordered)
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(child ? "かんがえを ひろげる" : "考えを広げる")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(sample == nil ? (child ? "わたしの とうこう" : "自分の投稿") : (child ? "かんがえかたの れい" : "いろんな考えの例"),
                  systemImage: sample == nil ? "person.crop.circle.fill" : "sparkles")
            .font(.caption.bold()).foregroundStyle(sample == nil ? .teal : .purple)
            Text(themeTitle).font(.title2.bold())
            Text(bodyText).font(.title3).lineSpacing(4).textSelection(.enabled)
            HStack(spacing: 8) {
                Label(viewpointLabel, systemImage: "eye.fill")
                    .font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Color.indigo.opacity(0.1), in: Capsule())
            }
            tagRow(child ? "てつがく" : "哲学分野", values: fields, color: .indigo)
            Label(child ? "そとには でないよ" : "この内容は外には公開されません", systemImage: "iphone")
                .font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(18)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.indigo.opacity(0.1)))
    }
    
    private var rootSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(child ? "この かんがえの ねっこ" : "この考えの根っこ", systemImage: "tree.fill")
                .font(.headline).foregroundStyle(.brown)
            if roots.isEmpty {
                Text(child ? "まだ ねっこは みつかっていないよ" : "まだ根っこは見つかっていません")
                    .font(.subheadline).foregroundStyle(.secondary)
            } else {
                tagRow("", values: roots, color: .brown)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .background(Color.brown.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
    }
    
    private func relatedSection(
        title: String,
        icon: String,
        samples: [TimelineSampleThought],
        posts: [MyPhilosophyPost],
        emptyText: String,
        isDifferent: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon).font(.headline)
            if samples.isEmpty && posts.isEmpty {
                Text(emptyText).font(.subheadline).foregroundStyle(.secondary)
            } else {
                ForEach(samples) { item in
                    NavigationLink { PostDetailView(sample: item, child: child) } label: {
                        relatedRow(
                            body: item.bodyText,
                            label: isDifferent
                            ? classifier.differenceReason(for: item, basedOn: referencePost)
                            : classifier.similarityReason(for: item, basedOn: referencePost),
                            isSample: true
                        )
                    }.buttonStyle(.plain)
                }
                ForEach(posts) { item in
                    NavigationLink { PostDetailView(post: item) } label: {
                        relatedRow(
                            body: item.bodyText,
                            label: isDifferent ? (child ? "べつの ねっこから みる" : "別の根っこから見る") : (child ? "ちかい みかた" : "近い見方"),
                            isSample: false
                        )
                    }.buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func relatedRow(body: String, label: String, isSample: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(isSample ? (child ? "かんがえかたの れい" : "いろんな考えの例") : (child ? "わたしの とうこう" : "自分の投稿"))
                    .font(.caption2.bold()).foregroundStyle(isSample ? .purple : .teal)
                Spacer(); Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
            }
            Text(body).font(.subheadline).lineLimit(3)
            Label(label, systemImage: "arrow.triangle.branch").font(.caption).foregroundStyle(.secondary)
        }
        .padding(14).background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
    
    private var philosopherSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(child ? "かんがえた ひとなら？" : "哲学者ならどう見る？", systemImage: "person.crop.square.filled.and.at.rectangle")
                .font(.headline)
            ForEach(classifier.philosopherViews(for: relatedTheme)) { item in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: item.iconName).foregroundStyle(.purple).frame(width: 34, height: 34)
                        .background(Color.purple.opacity(0.1), in: Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.name).font(.subheadline.bold())
                        Text(item.text).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(16).background(Color.purple.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
    }
    
    private func reactionSection(_ post: MyPhilosophyPost) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(child ? "どう おもった？" : "この考えをどう見た？").font(.headline)
            Text(child ? "すうじは くらべないよ" : "数を競わず、考えの受け取り方だけを残します。")
                .font(.caption).foregroundStyle(.secondary)
            ForEach(MyPhilosophyReaction.allCases) { reaction in
                let selected = post.reactions.contains(reaction)
                Button { try? postStore.toggleReaction(reaction, for: post) } label: {
                    HStack {
                        Text("\(reaction.emoji) \(reaction.title(preschool: child))")
                        Spacer(); Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    }
                    .padding(10).background(selected ? Color.green.opacity(0.13) : Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 13))
                }.buttonStyle(.plain)
            }
        }
    }
    
    @ViewBuilder private var sourceLink: some View {
        if let post = displayedPost,
           let id = post.sourceSessionId,
           let session = sessionStore.sessions.first(where: { $0.id == id }) {
            NavigationLink { AnswerDetailView(session: session) } label: {
                Label(child ? "もとの かんがえを みる" : "元の考えを見る", systemImage: "doc.text.magnifyingglass").frame(maxWidth: .infinity)
            }.buttonStyle(.bordered)
        } else if let post = displayedPost,
                  let id = post.sourceDefinitionId,
                  let definition = definitionStore.definitions.first(where: { $0.id == id }) {
            NavigationLink { DefinitionDetailView(definition: definition) } label: {
                Label(child ? "もとの ことばを みる" : "元の定義を見る", systemImage: "doc.text.magnifyingglass").frame(maxWidth: .infinity)
            }.buttonStyle(.bordered)
        }
    }
    
    private var rethinkButton: some View {
        NavigationLink { OpinionInputView(theme: relatedTheme) } label: {
            Label(child ? "もういちど この テーマを かんがえる" : "もう一度このテーマを考える", systemImage: "arrow.clockwise.circle.fill")
                .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 13)
        }.buttonStyle(.borderedProminent).seasonalAccent()
    }
    
    @ViewBuilder private func tagRow(_ title: String, values: [String], color: Color) -> some View {
        if !values.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                if !title.isEmpty { Text(title).font(.caption.bold()).foregroundStyle(.secondary) }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(values, id: \.self) {
                            Text($0).font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 6)
                                .background(color.opacity(0.1), in: Capsule())
                        }
                    }
                }
            }
        }
    }
}
