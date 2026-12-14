import SwiftUI

//AI疑う
struct DoubtAIView: View {
    @EnvironmentObject private var aiSettings: AISettingsStore
    let draft: ThinkingSessionDraft
    let rootAnalysisFeedback: AIAnalysisFeedback
    let differentViewsFeedback: AIAnalysisFeedback
    @State private var analysis: AIAnalysisResult
    @State private var feedback: AIAnalysisFeedback = .none
    @State private var isRetrying = false
    @State private var analysisRevision = UUID()
    
    private var theme: PhilosophyTheme { draft.theme }
    
    @State private var selectedPoints: Set<String> = []
    @State private var showExplanation = false
    
    init(
        draft: ThinkingSessionDraft, analysis: AIAnalysisResult,
        rootAnalysisFeedback: AIAnalysisFeedback, differentViewsFeedback: AIAnalysisFeedback
    ) {
        self.draft = draft
        self.rootAnalysisFeedback = rootAnalysisFeedback
        self.differentViewsFeedback = differentViewsFeedback
        _analysis = State(initialValue: analysis.preparingDoubtContent(for: draft.ageMode))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ThinkingStepProgressView(currentStep: 4, ageMode: draft.ageMode, skipsRoot: draft.isUndecided)
                
                CurrentQuestionCard(question: theme.title, ageMode: draft.ageMode)
                
                ThinkingRoleHeader(role: .doubtAI, child: child)

                if let notice = analysis.serverFallbackNotice(for: draft.ageMode) {
                    Label(notice, systemImage: "info.circle")
                        .font(.caption)
                        .seasonalSecondaryText()
                }

                
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "bubble.left.fill")
                        .font(.title2)
                        .foregroundStyle(.orange)
                    Text(analysis.generatedSuspiciousAIAnswer)
                        .font(.body.italic())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(Color.orange.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .overlay(alignment: .bottomLeading) {
                    Image(systemName: "arrowtriangle.down.fill")
                        .foregroundStyle(Color.orange.opacity(0.12))
                        .offset(x: 24, y: 11)
                }
                
                Text(child ? "AIの こたえ、どこが あやしい？" : "このAI回答、どこがあやしい？")
                    .font(.headline)
                
                ForEach(analysis.suspiciousPointOptions, id: \.self) { answer in
                    Button {
                        toggle(answer)
                    } label: {
                        HStack {
                            Image(systemName: selectedPoints.contains(answer) ? "checkmark.circle.fill" : "circle")
                            Image(systemName: optionIcon(for: answer))
                                .foregroundStyle(.orange)
                            Text(answer)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer()
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                    }
                    .buttonStyle(.bordered)
                    .tint(selectedPoints.contains(answer) ? .accentColor : .secondary)
                }
                
                if !selectedPoints.isEmpty {
                    SecondaryActionButton(
                        title: showExplanation ? copy.text("解説を閉じる", preschool: "せつめいを とじる") : copy.text("あやしい理由を見る", preschool: "あやしい りゆうを みる"),
                        iconName: showExplanation ? "chevron.up" : "book.pages"
                    ) {
                        withAnimation { showExplanation.toggle() }
                    }
                }
                
                if showExplanation && !selectedPoints.isEmpty {
                    SimpleCardView(title: copy.text("AI回答があやしい理由", preschool: "AIが あやしい りゆう"), iconName: "lightbulb.fill") {
                        Text(analysis.suspiciousExplanation)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .transition(.opacity)
                    if !draft.isUndecided {
                        AIAnalysisFeedbackView(ageMode: draft.ageMode, selection: $feedback) {
                            Task { await retryAnalysis() }
                        }
                        .disabled(isRetrying)
                    }
                    if isRetrying { ProgressView(child ? "もういちど みているよ…" : "別の例を整理しています…") }
                }
                
                PrimaryNavigationLink(title: copy.text("最後にもう一度考える", preschool: "さいごに もういちど かんがえる"), systemImage: "pencil.line") {
                    ReflectionView(
                        draft: draft,
                        suspiciousAISelectedPoints: selectedPoints.sorted(),
                        analysis: analysis,
                        rootAnalysisFeedback: rootAnalysisFeedback,
                        differentViewsFeedback: differentViewsFeedback,
                        doubtAIFeedback: feedback
                    )
                    .id(analysisRevision)
                }
                .disabled(selectedPoints.isEmpty || isRetrying)
            }
            .padding()
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(copy.text("AIの答えを疑ってみよう", preschool: "AIを うたがう"))
        .navigationBarTitleDisplayMode(.inline)
        .exitConfirmation(ageMode: draft.ageMode)
    }
    
    private var child: Bool { draft.ageMode == .preschool }
    private var copy: AgeModeTextProvider { draft.ageMode.uiText }
    private func retryAnalysis() async {
        guard !isRetrying else { return }
        isRetrying = true
        if let retried = try? await service.retryAnalysis(request: draft.analysisRequest), !retried.usedServerFallback {
            analysis = analysis.updating(.doubtAI, with: retried.preparingDoubtContent(for: draft.ageMode))
            feedback = .none
            analysisRevision = UUID()
            selectedPoints.removeAll()
            showExplanation = false
        }
        isRetrying = false
    }
    private var service: any AIAnalysisServiceProtocol { AIAnalysisServiceFactory.makeService(for: aiSettings.providerType, serverURL: aiSettings.serverURL) }
    
    private func toggle(_ point: String) {
        if selectedPoints.contains(point) {
            selectedPoints.remove(point)
            if selectedPoints.isEmpty { showExplanation = false }
        } else {
            selectedPoints.insert(point)
        }
    }
    
    private func optionIcon(for point: String) -> String {
        if point.contains("決め") || point.contains("いつも") || point.contains("必ず") { return "exclamationmark.triangle.fill" }
        if point.contains("根拠") || point.contains("理由") || point.contains("どうして") { return "doc.text.magnifyingglass" }
        if point.contains("立場") || point.contains("反対") || point.contains("ちがう") { return "person.2.fill" }
        return "questionmark.circle.fill"
    }
}
