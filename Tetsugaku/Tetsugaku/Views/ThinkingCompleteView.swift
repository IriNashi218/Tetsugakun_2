import SwiftUI

//保存完了・考えの成長
struct ThinkingCompleteView: View {
    @EnvironmentObject private var navigationStore: AppNavigationStore
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var definitionStore: DefinitionStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    @State private var growthAppeared = false
    let session: ThinkingSession
    
    private var child: Bool { session.ageMode == .preschool }
    private var copy: AgeModeTextProvider { (session.ageMode ?? .adult).uiText }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var growth: ThoughtTreeGrowthState {
        .make(sessions: sessionStore.sessions, definitions: definitionStore.definitions, season: season)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ThinkingStepProgressView(currentStep: 6, ageMode: session.ageMode ?? .adult, skipsRoot: session.startedUndecided)
                
                CurrentQuestionCard(question: session.themeTitle, ageMode: session.ageMode ?? .adult)
                
                growthHero
                achievementRow
                
                VStack(spacing: 8) {
                    thoughtCard(copy.text("最初", preschool: "はじめ"), "「\(session.firstThought)」", .blue)
                    Image(systemName: "arrow.down").font(.caption.bold()).foregroundStyle(.green)
                    thoughtCard(copy.text("今", preschool: "いま"), session.currentThought, .purple)
                    if let reflection = session.valueReflection {
                        thoughtCard(copy.text("大切なこと", preschool: "たいせつなこと"), reflection.label(child: child), .orange)
                    }
                }
                
                VStack(spacing: 20) {
                    NavigationLink {
                        ThinkingTreeView()
                    } label: {
                        Label(copy.text("育った考えの木を見る", preschool: "そだった きを みる"), systemImage: "tree.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(SeasonalPrimaryButtonStyle())

                    Button {
                        navigationStore.returnHome()
                    } label: {
                        Label(copy.home, systemImage: "house.fill").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SeasonalSecondaryButtonStyle())
                }
                .padding(.top, 12)
                .padding(.bottom, 16)
            }
            .padding(24)
        }
        .screenBackground()
        .navigationBarBackButtonHidden()
        .navigationTitle(session.isStillThinking ? copy.text("まだ考え中として残しました", preschool: "まだ かんがえちゅうで のこしたよ") : copy.text("考えが育ちました", preschool: "かんがえが そだったね"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { withAnimation(.spring(response: 0.75, dampingFraction: 0.58)) { growthAppeared = true } }
    }
    
    private var growthHero: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill(season.buttonBackgroundColor.opacity(0.72)).frame(width: 154, height: 154)
                growthCelebrationMark
                    .scaleEffect(growthAppeared ? 1 : 0.12, anchor: .bottom)
                    .opacity(growthAppeared ? 1 : 0)
                ForEach(0..<5, id: \.self) { index in
                    Image(systemName: "sparkle")
                        .foregroundStyle(index.isMultiple(of: 2) ? Color.yellow : season.cardAccessoryColor)
                        .offset(x: CGFloat([-65, -42, 54, 70, 13][index]), y: CGFloat([-45, 62, -62, 34, -76][index]))
                        .scaleEffect(growthAppeared ? 1 : 0.1)
                        .opacity(growthAppeared ? 1 : 0)
                        .animation(.spring(response: 0.55, dampingFraction: 0.5).delay(Double(index) * 0.08), value: growthAppeared)
                }
            }
            Text(session.isStillThinking ? copy.text("問いを大事に残しました", preschool: "といを だいじに のこしたよ") : copy.text("考えの木が育ちました", preschool: "かんがえの きが そだったね"))
                .font(.title.bold())
                .multilineTextAlignment(.center)
            Text(growthMessage)
                .font(.headline)
                .foregroundStyle(season.accentTextColor)
        }
        .accessibilityElement(children: .combine)
    }
    
    @ViewBuilder private var growthCelebrationMark: some View {
        switch growth.stage {
        case .seed, .sprout:
            SeasonalSproutArtwork(season: season, appeared: growthAppeared).frame(width: 110, height: 120)
        case .fruitingTree:
            ZStack {
                Image(season.treeImageName).resizable().scaledToFit().frame(width: 118, height: 126)
                Image(season.fruitImageName).resizable().scaledToFit().frame(width: 42, height: 42).offset(x: 38, y: -24)
            }
        default:
            ZStack {
                Image(season.treeImageName).resizable().scaledToFit().frame(width: 118, height: 126)
                Image(season.leafImageName).resizable().scaledToFit().frame(width: 40, height: 40).offset(x: 42, y: -34)
            }
        }
    }
    
    private var growthMessage: String {
        if session.discoveredValue != nil {
            return copy.text("自分で見つけた価値が実になりました", preschool: "たいせつな ことが みになったよ")
        }
        if session.isStillThinking || session.valueReflection == .exploring {
            return copy.text("またこの問いに戻ってこられます", preschool: "また かんがえようね")
        }
        if session.startedUndecided { return session.progressTitle }
        if growth.totalThoughtCount == ThoughtTreeGrowthState.treeThreshold {
            return copy.text("芽が育って、\(season.japaneseName)の木になりました", preschool: "めが そだって、\(season.japaneseName)の きに なったよ")
        }
        if growth.totalThoughtCount == ThoughtTreeGrowthState.fullTreeThreshold {
            return copy.text("考えの木が大きく育ちました", preschool: "かんがえの きが おおきく なったよ")
        }
        if growth.totalThoughtCount >= ThoughtTreeGrowthState.leafyTreeThreshold {
            return copy.text("葉っぱが1枚増えました", preschool: "はっぱが 1まい ふえたよ")
        }
        return copy.text("考えの木が少し育ちました", preschool: "かんがえの きが そだったよ")
    }
    
    private var achievementRow: some View {
        HStack(spacing: 8) {
            achievement(icon: "leaf.fill", value: "+1", title: session.isStillThinking ? copy.text("記録", preschool: "きろく") : copy.text("考え", preschool: "かんがえ"), color: .green)
            achievement(icon: "lightbulb.fill", value: session.isStillThinking ? copy.text("見た", preschool: "みた") : "✓", title: session.isStillThinking ? copy.text("いろいろな見方", preschool: "いろいろな みかた") : copy.text("新しい見方", preschool: "あたらしい みかた"), color: .orange)
            achievement(icon: "books.vertical.fill", value: "\(sessionStore.sessions.count)", title: copy.text("マイ哲学", preschool: "のこした かんがえ"), color: .indigo)
        }
    }
    
    private func achievement(icon: String, value: String, title: String, color: Color) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).foregroundStyle(color)
            Text(value).font(.headline.monospacedDigit())
            Text(title).font(.caption2).seasonalSurfaceSecondaryText().lineLimit(1).minimumScaleFactor(0.72)
        }
        .seasonalSurfacePrimaryText()
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.09), in: RoundedRectangle(cornerRadius: 16))
    }
    
    private func thoughtCard(_ title: String, _ text: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.caption.bold()).foregroundStyle(color)
            Text(text).font(.subheadline).fixedSize(horizontal: false, vertical: true)
        }
        .seasonalSurfacePrimaryText()
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
}
