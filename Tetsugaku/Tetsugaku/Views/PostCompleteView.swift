import SwiftUI

//投稿完了画面
struct PostCompleteView: View {
    @EnvironmentObject private var navigationStore: AppNavigationStore
    let post: MyPhilosophyPost
    private var child: Bool { post.ageMode == .preschool }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                ZStack {
                    Circle().fill(Color.indigo.opacity(0.12)).frame(width: 116, height: 116)
                    Image(systemName: "checkmark.bubble.fill").font(.system(size: 58)).foregroundStyle(.indigo)
                }
                Text(post.isPublic ? (child ? "ひろばに だせたよ" : "広場に出しました") : (child ? "のこせたよ" : "保存しました"))
                    .font(.title.bold())
                Text(post.isPublic
                     ? (child ? "ひろばに ならんだよ" : "この端末内の広場に追加されました。")
                     : (child ? "しまって おいたよ" : "投稿を保存しました。広場には出していません。"))
                .font(.headline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(post.themeTitle).font(.caption.bold()).foregroundStyle(.indigo)
                    Text(post.bodyText).font(.title3).lineLimit(4)
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding(18)
                .background(Color.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
                
                NavigationLink { TimelineView(showMyPosts: true, includeHidden: true) } label: {
                    Label(child ? "のこした かんがえを みる" : "保存した考えを見る", systemImage: "bubble.left.and.bubble.right.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 14)
                }.buttonStyle(.borderedProminent).seasonalAccent()
                
                NavigationLink { MyPhilosophyView() } label: {
                    Label(child ? "わたしの ほんだなへ" : "マイ哲学へ戻る", systemImage: "books.vertical.fill").frame(maxWidth: .infinity)
                }.buttonStyle(.bordered)
                
                Button { navigationStore.returnHome() } label: {
                    Label(child ? "おうちへ もどる" : "ホームへ戻る", systemImage: "house.fill").frame(maxWidth: .infinity)
                }.buttonStyle(.bordered)
            }.padding(24)
        }
        .screenBackground().navigationBarBackButtonHidden()
        .navigationTitle(child ? "のこせたよ" : "投稿完了").navigationBarTitleDisplayMode(.inline)
    }
}
