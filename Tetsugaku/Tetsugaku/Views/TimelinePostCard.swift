import SwiftUI

//投稿表示
struct TimelinePostCard: View {
    @EnvironmentObject private var postStore: MyPhilosophyPostStore
    
    private let post: MyPhilosophyPost?
    private let sample: TimelineSampleThought?
    private let connectionReason: String?
    private let childOverride: Bool?
    @State private var showsDeleteConfirmation = false
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    init(post: MyPhilosophyPost, connectionReason: String? = nil) {
        self.post = post
        sample = nil
        self.connectionReason = connectionReason
        childOverride = nil
    }
    
    init(sample: TimelineSampleThought, child: Bool, connectionReason: String? = nil) {
        post = nil
        self.sample = sample
        self.connectionReason = connectionReason
        childOverride = child
    }
    
    private var displayedPost: MyPhilosophyPost? {
        guard let post else { return nil }
        return postStore.posts.first { $0.id == post.id } ?? post
    }
    private var child: Bool { childOverride ?? (displayedPost?.ageMode == .preschool) }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let sample {
                HStack {
                    Label(child ? "かんがえかたの れい" : "いろんな考えの例", systemImage: "sparkles")
                        .font(.caption.bold()).foregroundStyle(.teal)
                    Spacer()
                    Text(sample.viewpointLabel).font(.caption.bold()).foregroundStyle(.indigo)
                }
                Text(sample.bodyText).font(.body).lineSpacing(2).lineLimit(3)
                reasonLabel(connectionReason ?? sample.displayReason)
                NavigationLink { PostDetailView(sample: sample, child: child) } label: {
                    detailLabel
                }.buttonStyle(.plain)
            } else if let displayedPost {
                postHeader(displayedPost)
                Text(displayedPost.bodyText).font(.body).lineSpacing(2).lineLimit(3)
                if let connectionReason { reasonLabel(connectionReason) }
                detailLink(displayedPost)
                visibilityButton(displayedPost)
            }
        }
        .foregroundStyle(season.surfacePrimaryTextColor)
        .padding(18)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(sample == nil ? Color.primary.opacity(0.07) : Color.teal.opacity(0.16)))
        .shadow(color: Color.black.opacity(0.05), radius: 8, y: 3)
        .alert(child ? "けす？" : "投稿を削除しますか？", isPresented: $showsDeleteConfirmation) {
            Button(child ? "やめる" : "キャンセル", role: .cancel) {}
            Button(child ? "けす" : "削除", role: .destructive) {
                if let displayedPost { try? postStore.deletePost(displayedPost) }
            }
        } message: {
            Text(child ? "けすと、ひろばから なくなるよ。" : "削除すると、広場から消えます。")
        }
    }
    
    private func postHeader(_ post: MyPhilosophyPost) -> some View {
        HStack(spacing: 10) {
            Image(systemName: post.postType == .definition ? "text.book.closed.fill" : "bubble.left.fill")
                .foregroundStyle(post.postType == .definition ? .pink : .indigo)
                .frame(width: 34, height: 34)
                .background((post.postType == .definition ? Color.pink : Color.indigo).opacity(0.1), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(child ? "わたしの とうこう" : "自分の投稿").font(.caption.bold()).foregroundStyle(.teal)
                Text(post.themeTitle).font(.headline).lineLimit(2)
                Text(post.createdAt.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(season.surfaceSecondaryTextColor)
            }
            Spacer()
            Menu {
                Button(role: .destructive) { showsDeleteConfirmation = true } label: {
                    Label(child ? "けす" : "投稿を削除", systemImage: "trash")
                }
            } label: { Image(systemName: "ellipsis").frame(width: 40, height: 40) }
        }
    }
    
    private func reasonLabel(_ text: String) -> some View {
        Label(text, systemImage: "arrow.triangle.branch").font(.caption).foregroundStyle(season.surfaceSecondaryTextColor)
    }
    
    private func detailLink(_ post: MyPhilosophyPost) -> some View {
        NavigationLink { PostDetailView(post: post) } label: {
            detailLabel
        }.buttonStyle(.plain)
    }
    
    private var detailLabel: some View {
        HStack {
            Label(child ? "くわしく みる" : "くわしく見る", systemImage: "doc.text.magnifyingglass")
            Spacer(); Image(systemName: "chevron.right")
        }
        .font(.subheadline.bold()).foregroundStyle(season.linkTextColor).padding(.horizontal, 14).frame(minHeight: 44)
        .background(season.subButtonBackgroundColor.opacity(0.70), in: RoundedRectangle(cornerRadius: 12))
    }
    
    private func visibilityButton(_ post: MyPhilosophyPost) -> some View {
        Button { try? postStore.toggleVisibility(for: post) } label: {
            Label(post.isPublic ? (child ? "ひろばから はずす" : "広場から外す") : (child ? "ひろばに だす" : "広場に出す"),
                  systemImage: post.isPublic ? "eye.slash" : "eye")
            .font(.caption.bold())
        }.buttonStyle(.plain).foregroundStyle(season.surfaceSecondaryTextColor)
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}
