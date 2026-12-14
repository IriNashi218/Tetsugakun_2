import SwiftUI

//保存完了画面
struct DefinitionCompleteView: View {
    @EnvironmentObject private var definitionStore: DefinitionStore
    @EnvironmentObject private var navigationStore: AppNavigationStore
    let definition: DefinitionEntry
    
    private var copy: AgeModeTextProvider { (definition.ageMode ?? .adult).uiText }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ZStack {
                    Circle().fill(Color.purple.opacity(0.13)).frame(width: 116, height: 116)
                    Image(systemName: "sparkles.rectangle.stack.fill").font(.system(size: 56)).foregroundStyle(.purple)
                }
                
                Text(copy.text("ことばの意味が深まりました", preschool: "ことばを かんがえたね"))
                    .font(.title.bold()).multilineTextAlignment(.center)
                Text(copy.text("自分だけの定義", preschool: "ぼく・わたしの いみ")).font(.headline).foregroundStyle(.secondary)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(definition.word)\(copy.isPreschool ? "って、" : "とは、")")
                        .font(.headline).foregroundStyle(.secondary)
                    Text(definition.revisedDefinition)
                        .font(.title2.bold())
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(22)
                .background(LinearGradient(colors: [.purple.opacity(0.16), .indigo.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 24))
                
                SimpleCardView(title: copy.text("今日の気づき", preschool: "きょう きづいたこと"), iconName: "lightbulb.fill") {
                    Text(todayInsight)
                }
                
                SimpleCardView(title: copy.text("今回育った哲学の実", preschool: "そだった かんがえの み"), iconName: "circle.fill") {
                    PhilosophyFruitView(
                        fields: DefinitionPhilosophyFields.fields(for: definition.word),
                        ageMode: definition.ageMode ?? .adult
                    )
                }
                PhilosophyHintView(
                    text: "言葉を問い直すことも哲学です。", preschoolText: "ことばを かんがえるのも てつがくだよ。",
                    ageMode: definition.ageMode ?? .adult
                )
                
                SimpleCardView(title: copy.text("次に考えたいことば", preschool: "つぎの ことば"), iconName: "arrow.right.circle.fill") {
                    HStack {
                        ForEach(nextWords, id: \.self) { word in
                            Text(word).font(.subheadline.bold()).padding(.horizontal, 11).padding(.vertical, 7)
                                .background(Color.purple.opacity(0.1)).clipShape(Capsule())
                        }
                    }
                }
                
                Button {
                    navigationStore.returnHome()
                } label: {
                    Label(copy.home, systemImage: "house.fill").frame(maxWidth: .infinity).padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                
                NavigationLink {
                    PostComposerView(definition: displayedDefinition)
                } label: {
                    Label(copy.text("この定義を広場に出す", preschool: "この ことばを ひろばに だす"), systemImage: "paperplane.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .seasonalAccent()
                
                NavigationLink {
                    DefinitionWordHistoryView(word: definition.word, definitions: definitionStore.definitions(for: definition.word))
                } label: {
                    Label(copy.text("ことばの履歴を見る", preschool: "これまでを みる"), systemImage: "clock.arrow.circlepath")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                
                NavigationLink { DefinitionLabView() } label: {
                    Label(copy.text("もう一つ考える", preschool: "もう ひとつ かんがえる"), systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                
                Button {
                    try? definitionStore.toggleFavorite(for: displayedDefinition)
                } label: {
                    Label(
                        displayedDefinition.isFavorite
                        ? copy.text("お気に入り", preschool: "おきにいり")
                        : copy.text("お気に入りにする", preschool: "おきにいりに する"),
                        systemImage: displayedDefinition.isFavorite ? "star.fill" : "star"
                    ).frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered).tint(.yellow)
            }
            .padding(24)
        }
        .screenBackground()
        .navigationBarBackButtonHidden()
        .navigationTitle(copy.text("定義カード", preschool: "いみの かーど"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var displayedDefinition: DefinitionEntry {
        definitionStore.definitions.first { $0.id == definition.id } ?? definition
    }
    private var todayInsight: String {
        let insight = definition.conflictAnswer.isEmpty ? definition.reasonText : definition.conflictAnswer
        return insight.isEmpty
        ? copy.text("ことばを自分の言葉で考え直せました。", preschool: "じぶんの ことばで かんがえたよ。")
        : insight
    }
    private var nextWords: [String] {
        let words = copy.isPreschool ? ["ともだち", "やさしさ", "ほんとう", "ルール"] : ["自由", "友達", "正しさ", "やさしさ", "勇気"]
        return Array(words.filter { $0 != definition.word }.prefix(3))
    }
}
