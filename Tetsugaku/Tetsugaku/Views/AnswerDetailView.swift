import SwiftUI

//記録を見る
struct AnswerDetailView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var postStore: MyPhilosophyPostStore
    let session: ThinkingSession
    @State private var showsFavoriteSaveError = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Label(session.updatedAt.formatted(date: child ? .numeric : .long, time: child ? .omitted : .shortened), systemImage: "calendar")
                    .foregroundStyle(.secondary)
                
                DetailSection(title: copy.text("年代モード", preschool: "つかった もーど"), text: (session.ageMode ?? .adult).displayName)
                
                DetailSection(title: copy.text("テーマ", preschool: "ことば"), text: session.themeTitle)
                DetailSection(title: copy.todayQuestion, text: session.themeQuestion)
                DetailSection(title: initialThoughtTitle, text: initialThoughtText)
                if !session.reason.isEmpty {
                    DetailSection(title: copy.text(session.startedUndecided ? "気になっていたこと" : "理由", preschool: session.startedUndecided ? "きになったこと" : "どうして？"), text: session.reason)
                }
                if session.confidenceLevel > 0 {
                    DetailSection(title: copy.text("自信度", preschool: "じしん"), text: "\(session.confidenceLevel) / 5")
                }
                if let dialogue = session.dialogue {
                    ForEach(dialogue.indices, id: \.self) { index in
                        let turn = dialogue[index]
                        DetailSection(title: turn.question, text: turn.reply.isEmpty ? copy.text("返答なし", preschool: "こたえは おやすみ") : turn.reply)
                    }
                }
                if session.valueReflection == nil && !session.startedUndecided {
                    DetailSection(title: copy.text("当時の分析ヒント", preschool: "まえの ヒント"), text: session.rootValueText)
                    DetailSection(title: copy.text("前提についてのヒント", preschool: "かんがえる ヒント"), text: session.rootAssumptionText)
                }
                if !session.startedUndecided && !session.missingPerspectiveText.isEmpty {
                    DetailSection(title: copy.text("ほかの見方のヒント", preschool: "ほかの みかた"), text: session.missingPerspectiveText)
                }
                DetailSection(title: copy.text("こんな見方", preschool: "こんな みかた"), text: session.closeViewText)
                DetailSection(title: copy.text(session.startedUndecided ? "別の見方" : "少し違う考え", preschool: session.startedUndecided ? "べつの みかた" : "すこし ちがう かんがえ"), text: session.differentViewText)
                DetailSection(title: copy.text("もう一つの見方", preschool: "もう ひとつの みかた"), text: session.oppositeViewText)
                DetailSection(title: copy.text("あやしいAI回答", preschool: "ちょっと へんな こたえ"), text: session.suspiciousAIAnswer)
                DetailSection(title: copy.text("選んだあやしい点", preschool: "へんだと おもったところ"), text: session.suspiciousAISelectedPoints.joined(separator: "\n"))
                DetailSection(title: copy.text("AI回答の解説", preschool: "どうして へんなの？"), text: session.suspiciousExplanation)
                if session.startedUndecided {
                    DetailSection(title: copy.text("今の状態", preschool: "いまの きもち"), text: session.progressTitle)
                }
                DetailSection(title: copy.text(session.isStillThinking ? "残った疑問・考え中のこと" : "最後の考え／私の哲学", preschool: session.isStillThinking ? "まだ きになること" : "さいごの かんがえ"), text: session.currentThought)
                if let reflection = session.valueReflection {
                    DetailSection(title: copy.text("自分が大切にしていること", preschool: "たいせつなこと"), text: reflection.label(child: child))
                }
                if !session.shakeQuestion.isEmpty {
                    DetailSection(title: copy.text("ちょっと迷う問い", preschool: "ちょっと まよう とい"), text: session.shakeQuestion)
                }
                if !session.changedPoint.isEmpty {
                    DetailSection(title: copy.text("最初と変わったところ", preschool: "はじめと かわったところ"), text: session.changedPoint)
                }
                if session.hasNoticedPoint {
                    DetailSection(title: copy.text("気づいたこと", preschool: "きづいたこと"), text: session.noticedPoint)
                }
                if session.dialogue == nil, let question = session.deepeningQuestion, question != session.shakeQuestion {
                    DetailSection(title: copy.text("考えを深める問い", preschool: "もうすこし かんがえる こと"), text: question)
                }
                if let hint = session.reflectionHint {
                    DetailSection(title: copy.text("振り返りのヒント", preschool: "ふりかえりの ヒント"), text: hint)
                }
                if let caution = session.aiCautionText {
                    Text(caution).font(.caption).foregroundStyle(.secondary)
                }
                
                Button {
                    do {
                        try sessionStore.toggleFavorite(for: displayedSession)
                    } catch {
                        showsFavoriteSaveError = true
                    }
                } label: {
                    Label(
                        displayedSession.isFavorite
                        ? copy.text("お気に入り", preschool: "おきにいり")
                        : copy.text("お気に入りにする", preschool: "おきにいりに する"),
                        systemImage: displayedSession.isFavorite ? "star.fill" : "star"
                    )
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
                .tint(displayedSession.isFavorite ? .yellow : .accentColor)
                
                timelineButton
                
                NavigationLink {
                    ThoughtMapView(session: session)
                } label: {
                    Label(copy.thoughtMap, systemImage: "point.3.connected.trianglepath.dotted")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(copy.text("思考セッション", preschool: "かんがえた こと"))
        .navigationBarTitleDisplayMode(.inline)
        .alert(copy.text("お気に入りを保存できませんでした", preschool: "おきにいりを ほぞん できなかったよ"), isPresented: $showsFavoriteSaveError) {
            Button(copy.text("OK", preschool: "わかった"), role: .cancel) {}
        } message: {
            Text(copy.text("お気に入りの状態は変わっていません。もう一度試してください。", preschool: "おきにいりは かわっていないよ。もういちど ためしてね。"))
        }
    }
    
    private var child: Bool { session.ageMode == .preschool }
    private var copy: AgeModeTextProvider { (session.ageMode ?? .adult).uiText }
    private var initialThoughtTitle: String {
        if session.startedUndecided { return copy.text("最初の状態", preschool: "はじめの きもち") }
        return session.selectedIntuition.isEmpty
        ? copy.text("最初の考え", preschool: "はじめの かんがえ")
        : copy.text("この問いへの最初の考え", preschool: "さいしょに えらんだ きもち")
    }
    private var initialThoughtText: String {
        session.selectedIntuition.isEmpty ? session.firstThought : "「\(session.firstThought)」"
    }
    private var displayedSession: ThinkingSession {
        sessionStore.sessions.first(where: { $0.id == session.id }) ?? session
    }
    
    @ViewBuilder
    private var timelineButton: some View {
        if let post = postStore.post(forSessionID: displayedSession.id), post.isPublic {
            NavigationLink {
                PostDetailView(post: post)
            } label: {
                Label(copy.text("広場に表示中", preschool: "ひろばに でている"), systemImage: "checkmark.circle.fill")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
            .seasonalAccent()
        } else {
            NavigationLink {
                PostComposerView(session: displayedSession)
            } label: {
                Label(copy.text("広場に出す", preschool: "ひろばに だす"), systemImage: "bubble.left.and.bubble.right")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
            .seasonalAccent()
        }
    }
}

private struct DetailSection: View {
    let title: String
    let text: String
    
    var body: some View {
        SectionCard(title: title) { Text(text).textSelection(.enabled) }
    }
}
