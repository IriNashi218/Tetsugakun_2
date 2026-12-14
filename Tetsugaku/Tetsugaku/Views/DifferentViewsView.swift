import SwiftUI

//違う考え見方
struct DifferentViewsView: View {
    @EnvironmentObject private var aiSettings: AISettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let draft: ThinkingSessionDraft
    let rootAnalysisFeedback: AIAnalysisFeedback
    @State private var analysis: AIAnalysisResult
    @State private var feedback: AIAnalysisFeedback = .none
    @State private var isRetrying = false
    @State private var analysisRevision = UUID()
    
    init(draft: ThinkingSessionDraft, analysis: AIAnalysisResult, rootAnalysisFeedback: AIAnalysisFeedback) {
        self.draft = draft
        self.rootAnalysisFeedback = rootAnalysisFeedback
        _analysis = State(initialValue: analysis)
    }
    
    private var theme: PhilosophyTheme { draft.theme }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ThinkingStepProgressView(currentStep: 3, ageMode: draft.ageMode, skipsRoot: draft.isUndecided)
                
                CurrentQuestionCard(question: theme.title, ageMode: draft.ageMode)
                
                ThinkingRoleHeader(role: .viewpoints, child: child)
                if draft.isUndecided {
                    Text(ThinkingAnswerState.concernPrompt(for: draft.ageMode))
                        .font(.subheadline).seasonalSecondaryText()
                    if !draft.reason.isEmpty { Text(draft.reason).font(.subheadline) }
                } else if analysis.generatedByOpenAI {
                    viewpointFlow
                }

                if let notice = analysis.serverFallbackNotice(for: draft.ageMode) {
                    Label(notice, systemImage: "info.circle")
                        .font(.caption)
                        .seasonalSecondaryText()
                }

                
                ForEach(Array(themeViewpoints.enumerated()), id: \.element.id) { index, viewpoint in
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: viewpointIcon(index))
                            .font(.title2)
                            .foregroundStyle(cardAccent(index))
                            .frame(width: 44, height: 44)
                            .background(cardAccent(index).opacity(season == .winter ? 0.20 : 0.16))
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 7) {
                            Text(viewpoint.title).font(.headline)
                            Text(viewpoint.summary)
                                .font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .seasonalSurfacePrimaryText()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(cardBackground(index))
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(cardAccent(index))
                            .frame(width: 5)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }
                
                DisclosureGroup(copy.text("くわしく見る", preschool: "もっと みる")) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label(analysis.aiCautionText, systemImage: "sparkles")
                            .font(.caption).seasonalSecondaryText()
                        if !draft.isUndecided && aiSettings.providerType == .server {
                            AIAnalysisFeedbackView(ageMode: draft.ageMode, selection: $feedback) {
                                Task { await retryAnalysis() }
                            }
                            .disabled(isRetrying)
                        }
                        if isRetrying { ProgressView(child ? "もういちど みているよ…" : "整理しています…") }
                    }
                    .padding(.top, 8)
                }
                
                PrimaryNavigationLink(title: copy.text("AIの答えも疑ってみる", preschool: "こたえを たしかめてみる"), systemImage: "exclamationmark.bubble.fill") {
                    DoubtAIView(
                        draft: draft, analysis: analysis,
                        rootAnalysisFeedback: rootAnalysisFeedback,
                        differentViewsFeedback: feedback
                    )
                    .id(analysisRevision)
                }
                .disabled(isRetrying)
            }
            .padding()
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(copy.text("別の人なら？", preschool: "べつの みかた"))
        .navigationBarTitleDisplayMode(.inline)
        .exitConfirmation(ageMode: draft.ageMode)
    }
    
    private var themeViewpoints: [Viewpoint] {
        [
            Viewpoint(title: !analysis.generatedByOpenAI ? (child ? "こんな みかた" : "こんな見方") : (child ? "あなたに ちかい みかた" : "あなたの考えに近い見方"), summary: analysis.closeViewText, colorName: "blue"),
            Viewpoint(title: !analysis.generatedByOpenAI ? (child ? "べつの みかた" : "別の見方") : (child ? "すこし ちがう みかた" : "少し違う見方"), summary: analysis.differentViewText, colorName: "orange"),
            Viewpoint(title: !analysis.generatedByOpenAI ? (child ? "もう ひとつの みかた" : "もう一つの見方") : (child ? "はんたいに ちかい みかた" : "反対に近い見方"), summary: analysis.oppositeViewText, colorName: "purple")
        ]
    }
    private var viewpointFlow: some View {
        ThoughtFlowDiagram(
            title: child ? "みかたが ひろがるよ" : "ほかの見方ものぞいてみよう",
            nodes: [
                .init(id: "mine", title: child ? "あなた" : "自分の考え", text: draft.firstThought, icon: "person.fill", arrowLabel: child ? "にている" : "近づける"),
                .init(id: "close", title: child ? "ちかい" : "近い見方", text: analysis.closeViewText, icon: "equal.circle", arrowLabel: child ? "ひろげる" : "広げる"),
                .init(id: "different", title: child ? "ちがう" : "違う見方", text: analysis.differentViewText, icon: "arrow.triangle.branch", arrowLabel: child ? "ぎゃくなら？" : "逆から見ると？"),
                .init(id: "opposite", title: child ? "はんたい" : "反対の見方", text: analysis.oppositeViewText, icon: "arrow.left.arrow.right")
            ]
        )
    }
    private var child: Bool { draft.ageMode == .preschool }
    private var copy: AgeModeTextProvider { draft.ageMode.uiText }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    
    private func retryAnalysis() async {
        guard !isRetrying else { return }
        isRetrying = true
        if let retried = try? await service.retryAnalysis(request: draft.analysisRequest), !retried.usedServerFallback {
            analysis = analysis.updating(.viewpoints, with: retried)
            feedback = .none
            analysisRevision = UUID()
        }
        isRetrying = false
    }
    private var service: any AIAnalysisServiceProtocol { AIAnalysisServiceFactory.makeService(for: aiSettings.providerType, serverURL: aiSettings.serverURL) }
    
    private func cardAccent(_ index: Int) -> Color { season.differentViewAccentColors[index] }
    private func cardBackground(_ index: Int) -> Color { season.differentViewCardBackgrounds[index] }
    private func viewpointIcon(_ index: Int) -> String {
        ["person.2.fill", "arrow.triangle.branch", "arrow.left.arrow.right.circle.fill"][index]
    }
}
