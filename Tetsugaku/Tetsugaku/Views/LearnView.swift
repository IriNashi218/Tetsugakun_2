import SwiftUI

//学ぶ
struct LearnView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                philosophyMap
                
                learnCard(
                    destination: PhilosopherListView(), icon: "person.3.fill", accentIndex: 0,
                    title: child ? "かんがえた ひと" : "考えた人に会う",
                    subtitle: child ? "おもしろい ひとに あおう" : "いろいろな「なぜ？」をのぞいてみよう"
                )
                learnCard(
                    destination: PhilosophyFieldsView(), icon: "circle.hexagongrid.fill", accentIndex: 1,
                    title: child ? "てつがくの いろいろ" : "考えの地図をひらく",
                    subtitle: child ? "いろいろな なぜ？を みよう" : "問いがどこへつながるか見てみよう"
                )
                learnCard(
                    destination: PhilosophyTermDictionaryView(), icon: "character.book.closed.fill", accentIndex: 2,
                    title: child ? "ことばの じてん" : "ことばをひらく",
                    subtitle: child ? "むずかしい ことばを やさしく" : "難しそうな言葉を、やさしい意味から見る"
                )
                learnCard(
                    destination: ThinkingMethodCardsView(), icon: "rectangle.stack.fill", accentIndex: 3,
                    title: child ? "かんがえる カード" : "考える技カード",
                    subtitle: child ? "かんがえる わざを つかおう" : "気になる一枚を使ってみる"
                )
                learnCard(
                    destination: QuizLessonListView(), icon: "gamecontroller.fill", accentIndex: 4,
                    title: child ? "かんがえる クイズ" : "なぜ？で遊ぶクイズ",
                    subtitle: child ? "3もんから やってみよう" : "正解だけでなく、理由も楽しむ"
                )
            }
            .padding()
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(child ? "のぞいてみる" : "考えをのぞく")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func learnCard<Destination: View>(destination: Destination, icon: String, accentIndex: Int, title: String, subtitle: String) -> some View {
        let color = season.learningAccentColor(at: accentIndex)
        return NavigationLink { destination } label: {
            HStack(spacing: 15) {
                Image(systemName: icon).font(.title2).foregroundStyle(color)
                    .frame(width: 54, height: 54).background(color.opacity(0.14)).clipShape(Circle())
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(.headline)
                    Text(subtitle).font(.subheadline).foregroundStyle(season.surfaceSecondaryTextColor).lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right.circle.fill").foregroundStyle(color.opacity(0.65))
            }
            .foregroundStyle(season.surfacePrimaryTextColor)
            .padding(16).background(season.contentCardBackgroundColor.opacity(0.96)).clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }
    
    private var philosophyMap: some View {
        VStack(spacing: 10) {
            Text(child ? "てつがく" : "哲学").font(.title2.bold()).foregroundStyle(season.learningAccentColor(at: 0))
                .frame(width: 92, height: 92).background(season.learningAccentColor(at: 0).opacity(0.14)).clipShape(Circle())
            HStack(spacing: 5) {
                ForEach(Array(mapItems.enumerated()), id: \.offset) { index, item in
                    VStack(spacing: 5) {
                        Image(systemName: item.1).foregroundStyle(season.learningAccentColor(at: index))
                        Text(item.0).font(.caption2.bold())
                    }.frame(maxWidth: .infinity)
                }
            }
        }
        .foregroundStyle(season.surfacePrimaryTextColor)
        .padding(16).background(season.contentCardBackgroundColor.opacity(0.96)).clipShape(RoundedRectangle(cornerRadius: 22))
    }
    private var mapItems: [(String, String)] {
        child
        ? [("ひと", "person.fill"), ("いろいろ", "circle.hexagongrid.fill"), ("ことば", "character.book.closed.fill"), ("カード", "rectangle.stack.fill"), ("クイズ", "gamecontroller.fill")]
        : [("哲学者", "person.fill"), ("種類", "circle.hexagongrid.fill"), ("用語", "character.book.closed.fill"), ("思考法", "rectangle.stack.fill"), ("クイズ", "gamecontroller.fill")]
    }
    
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

//今日の名言カード
private struct DailyQuoteView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            Image(systemName: "quote.bubble.fill").font(.system(size: 54)).foregroundStyle(.green)
            Text(child ? "きょうの ことば" : "今日の一言").font(.title2.bold())
            Text(SampleData.todayQuote(for: appSettings.ageMode))
                .font(.title.bold()).multilineTextAlignment(.center)
                .foregroundStyle(seasonSelection.resolvedSeason.surfacePrimaryTextColor)
                .padding(24).frame(maxWidth: .infinity)
                .background(Color.green.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: 24))
            Text(child ? "どんな ことを おもった？" : "あなたは、どんなことを思いましたか？")
                .font(.subheadline).foregroundStyle(.secondary)
            Spacer()
        }
        .padding().screenBackground()
        .seasonalAppBackground()
        .navigationTitle(child ? "きょうの ことば" : "今日の一言")
        .navigationBarTitleDisplayMode(.inline)
    }
    private var child: Bool { appSettings.ageMode == .preschool }
}
