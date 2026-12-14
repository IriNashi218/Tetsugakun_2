import SwiftUI

//言葉の定義
struct DefinitionDetailView: View {
    @EnvironmentObject private var definitionStore: DefinitionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @EnvironmentObject private var postStore: MyPhilosophyPostStore
    let definition: DefinitionEntry
    @State private var showsFavoriteSaveError = false
    
    private var displayedDefinition: DefinitionEntry {
        definitionStore.definitions.first(where: { $0.id == definition.id }) ?? definition
    }
    private var displayMode: AgeMode { displayedDefinition.ageMode ?? appSettings.ageMode }
    private var copy: AgeModeTextProvider { displayMode.uiText }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "text.book.closed.fill").foregroundStyle(.indigo)
                        Text(displayedDefinition.word).font(.largeTitle.bold())
                    }
                    Text(copy.text("わたしの定義", preschool: "ぼく・わたしの いみ"))
                        .font(.caption.bold()).foregroundStyle(.purple)
                    Text(displayedDefinition.revisedDefinition.isEmpty ? displayedDefinition.firstDefinition : displayedDefinition.revisedDefinition)
                        .font(.title3.bold()).textSelection(.enabled)
                    PhilosophyFieldTagsView(fields: DefinitionPhilosophyFields.fields(for: displayedDefinition.word), ageMode: displayMode)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(LinearGradient(colors: [.purple.opacity(0.14), .indigo.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 24))
                Label(displayedDefinition.updatedAt.formatted(date: copy.isPreschool ? .numeric : .long, time: copy.isPreschool ? .omitted : .shortened), systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                ThoughtFlowDiagram(
                    title: copy.text("言葉の意味のつながり", preschool: "ことばが かわった みち"),
                    nodes: [
                        .init(id: "word", title: copy.text("言葉", preschool: "ことば"), text: displayedDefinition.word, icon: "textformat", arrowLabel: copy.text("考えた", preschool: "かんがえた")),
                        .init(id: "first", title: copy.text("最初の意味", preschool: "はじめ"), text: displayedDefinition.firstDefinition, icon: "pencil", arrowLabel: copy.text("見直した", preschool: "みなおした")),
                        .init(id: "now", title: copy.text("今の意味", preschool: "いま"), text: displayedDefinition.revisedDefinition.isEmpty ? displayedDefinition.firstDefinition : displayedDefinition.revisedDefinition, icon: "checkmark.circle")
                    ],
                    footer: copy.text("言葉は、考え直すたびに自分の意味になります。", preschool: "ことばも、かんがえると かわるよ。")
                )
                
                if !displayedDefinition.selectedChoice.isEmpty {
                    detail(copy.text("選んだ考え", preschool: "えらんだ かんがえ"), displayedDefinition.selectedChoice)
                } else if !displayedDefinition.exampleText.isEmpty {
                    detail(copy.text("具体例", preschool: "たとえば？"), displayedDefinition.exampleText)
                }
                if !displayedDefinition.dialogue.isEmpty {
                    ForEach(displayedDefinition.dialogue.indices, id: \.self) { index in
                        let exchange = displayedDefinition.dialogue[index]
                        detail(exchange.question, exchange.reply)
                    }
                } else if !displayedDefinition.reasonText.isEmpty {
                    detail(copy.text("理由", preschool: "どうして？"), displayedDefinition.reasonText)
                }
                if !displayedDefinition.conflictAnswer.isEmpty {
                    detail(
                        displayedDefinition.promptQuestion.isEmpty
                        ? copy.text("ちょっと迷う問い", preschool: "ちょっと まよう とい")
                        : displayedDefinition.promptQuestion,
                        displayedDefinition.conflictAnswer
                    )
                } else if !displayedDefinition.dilemmaText.isEmpty {
                    detail(copy.text("迷う場面", preschool: "まよう とき"), displayedDefinition.dilemmaText)
                }
                if !displayedDefinition.firstDefinition.isEmpty,
                   displayedDefinition.firstDefinition != displayedDefinition.selectedChoice {
                    detail(copy.text("最初の考え", preschool: "さいしょの いみ"), displayedDefinition.firstDefinition)
                }
                detail(copy.text("年代モード", preschool: "つかった もーど"), displayedDefinition.ageMode?.displayName ?? copy.text("記録なし", preschool: "きろく なし"))
                
                Button {
                    do {
                        try definitionStore.toggleFavorite(for: displayedDefinition)
                    } catch {
                        showsFavoriteSaveError = true
                    }
                } label: {
                    Label(
                        displayedDefinition.isFavorite
                        ? copy.text("お気に入り", preschool: "おきにいり")
                        : copy.text("お気に入りにする", preschool: "おきにいりに する"),
                        systemImage: displayedDefinition.isFavorite ? "star.fill" : "star"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
                .tint(displayedDefinition.isFavorite ? .yellow : .accentColor)
                
                timelineButton
                
                if let previous = definitionStore.previousDefinition(before: displayedDefinition) {
                    NavigationLink {
                        DefinitionComparisonView(previousDefinition: previous, currentDefinition: displayedDefinition)
                    } label: {
                        Label(copy.text("前の定義と比べる", preschool: "まえの いみと くらべる"), systemImage: "arrow.left.arrow.right")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .seasonalAccent()
                }
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(copy.text("定義の記録", preschool: "ことばの きろく"))
        .navigationBarTitleDisplayMode(.inline)
        .alert(copy.text("お気に入りを保存できませんでした", preschool: "おきにいりを ほぞん できなかったよ"), isPresented: $showsFavoriteSaveError) {
            Button(copy.text("OK", preschool: "わかった"), role: .cancel) {}
        } message: {
            Text(copy.text("お気に入りの状態は変わっていません。もう一度試してください。", preschool: "おきにいりは かわっていないよ。もういちど ためしてね。"))
        }
    }
    
    private func detail(_ title: String, _ text: String, emphasized: Bool = false) -> some View {
        SectionCard(title: title) {
            Text(text.isEmpty ? copy.text("記録なし", preschool: "まだ ないよ") : text)
                .font(emphasized ? .headline : .body)
                .textSelection(.enabled)
        }
    }
    
    @ViewBuilder
    private var timelineButton: some View {
        if let post = postStore.post(forDefinitionID: displayedDefinition.id), post.isPublic {
            NavigationLink {
                PostDetailView(post: post)
            } label: {
                Label(copy.text("広場に表示中", preschool: "ひろばに でている"), systemImage: "checkmark.circle.fill")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
            .tint(.indigo)
        } else {
            NavigationLink {
                PostComposerView(definition: displayedDefinition)
            } label: {
                Label(copy.text("この定義を広場に出す", preschool: "この ことばを ひろばに だす"), systemImage: "bubble.left.and.bubble.right")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
            .tint(.indigo)
        }
    }
}
