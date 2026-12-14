import SwiftUI

//考え振り返る
struct ReflectionView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    
    let draft: ThinkingSessionDraft
    let suspiciousAISelectedPoints: [String]
    let rootAnalysisFeedback: AIAnalysisFeedback
    let differentViewsFeedback: AIAnalysisFeedback
    let doubtAIFeedback: AIAnalysisFeedback
    private let analysis: AIAnalysisResult
    @State private var feedback: AIAnalysisFeedback = .none
    
    @State private var finalThought = ""
    private enum ValueChoice { case write, notFound, exploring }
    @State private var valueChoice: ValueChoice = .notFound
    @State private var valueText = ""
    @State private var remainsUndecided = true
    @State private var changedPoint = ""
    @State private var noticedPoint = ""
    @State private var savedSession: ThinkingSession?
    @State private var showsCompletion = false
    @State private var saveErrorMessage: String?
    @State private var hasSaved = false
    @State private var showOptionalFields = false
    
    init(
        draft: ThinkingSessionDraft, suspiciousAISelectedPoints: [String], analysis: AIAnalysisResult,
        rootAnalysisFeedback: AIAnalysisFeedback, differentViewsFeedback: AIAnalysisFeedback,
        doubtAIFeedback: AIAnalysisFeedback
    ) {
        self.draft = draft
        self.suspiciousAISelectedPoints = suspiciousAISelectedPoints
        self.rootAnalysisFeedback = rootAnalysisFeedback
        self.differentViewsFeedback = differentViewsFeedback
        self.doubtAIFeedback = doubtAIFeedback
        self.analysis = analysis
    }
    
    private var theme: PhilosophyTheme { draft.theme }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ThinkingStepProgressView(currentStep: 5, ageMode: draft.ageMode, skipsRoot: draft.isUndecided)
                
                CurrentQuestionCard(question: theme.title, ageMode: draft.ageMode)
                
                ThinkingRoleHeader(role: .reflection, child: child)

                if let notice = analysis.serverFallbackNotice(for: draft.ageMode) {
                    Label(notice, systemImage: "info.circle")
                        .font(.caption)
                        .seasonalSecondaryText()
                }

                
                if draft.dialogue.isEmpty {
                    Text(theme.shakeQuestion).font(.headline)
                } else {
                    DisclosureGroup(child ? "といと こたえを みる" : "問いと自分の返答を振り返る") {
                        ForEach(draft.dialogue.indices, id: \.self) { index in
                            let turn = draft.dialogue[index]
                            VStack(alignment: .leading, spacing: 6) {
                                Text(turn.question).font(.headline)
                                if !turn.reply.isEmpty { Text(turn.reply) }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 8)
                        }
                    }
                }

                DisclosureGroup(copy.text("最初の考えを見る", preschool: "はじめを みる")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("「\(draft.firstThought)」")
                            .font(.headline)
                            .fixedSize(horizontal: false, vertical: true)
                        if !draft.reason.isEmpty {
                            Text(draft.isUndecided ? (child ? "きになること" : "気になっていたこと") : (child ? "どうして？" : "理由")).font(.caption.bold()).seasonalSecondaryText()
                            Text(draft.reason)
                                .font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.top, 8)
                }
                
                thoughtChangeFlow
                
                if draft.isUndecided {
                    Picker(child ? "いまの きもち" : "今の状態", selection: $remainsUndecided) {
                        Text(child ? "まだ かんがえちゅう" : "まだ考え中・疑問が残った").tag(true)
                        Text(child ? "かんがえが まとまった" : "考えがまとまった").tag(false)
                    }
                    .pickerStyle(.segmented)
                }
                ReflectionEditor(
                    title: draft.isUndecided ? ThinkingAnswerState.reflectionPrompt(for: draft.ageMode, stillThinking: remainsUndecided) : theme.finalQuestion,
                    placeholder: finalPlaceholder,
                    text: $finalThought
                )
                DisclosureGroup(child ? "きづいたことを かく（かかなくても いいよ）" : "気づいたことを書く（任意）", isExpanded: $showOptionalFields) {
                    VStack(spacing: 18) {
                        ReflectionEditor(
                            title: draft.isUndecided ? (child ? "かんがえてみたこと" : "考えてみたこと") : (child ? "はじめと かわったところ" : "最初と変わったところ"),
                            placeholder: child ? "かわらなくても だいじょうぶ" : "変わらなかった場合は、深まったところを書こう",
                            text: $changedPoint
                        )
                        ReflectionEditor(
                            title: child ? "きづいたこと" : "気づいたこと",
                            placeholder: child ? "きづいたことを かこう" : "新しく気づいたことや、残った疑問を書こう",
                            text: $noticedPoint
                        )
                    }
                    .padding(.top, 14)
                }
                .padding(.horizontal, 4)
                
                valueSection

                Label(draft.isUndecided ? (child ? "きめなくても、かんがえた きろくだよ。" : "答えが決まらなくても、考えた記録を残せます。") : (child ? "かんがえが そだったね。" : "考えの変化も、成長の記録です。"), systemImage: "sparkles")
                    .seasonalSecondaryText()
                
                Button {
                    saveSession()
                } label: {
                    Label(child ? "かんがえを ほぞん" : "考えを保存する", systemImage: "square.and.arrow.down")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(SeasonalPrimaryButtonStyle())
                .disabled(!canSave || hasSaved)
            }
            .padding()
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(copy.text("最後に、もう一度考えよう", preschool: "もういちど かんがえる"))
        .navigationBarTitleDisplayMode(.inline)
        .exitConfirmation(ageMode: draft.ageMode)
        .navigationDestination(isPresented: $showsCompletion) {
            if let savedSession {
                ThinkingCompleteView(session: savedSession)
            }
        }
        .alert(copy.text("保存できませんでした", preschool: "ほぞん できなかったよ"), isPresented: errorBinding) {
            Button(copy.text("OK", preschool: "わかった"), role: .cancel) {}
        } message: {
            Text(saveErrorMessage ?? "不明なエラーが発生しました。")
        }
    }
    
    private var valueReflection: ValueReflection {
        switch valueChoice {
        case .write: return .discovered(valueText.trimmed)
        case .notFound: return .notFound
        case .exploring: return .exploring
        }
    }

    private var valueSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(child ? "なにが たいせつだと おもった？" : "今回、自分が大切にしていると気づいたことは？",
                  systemImage: "leaf")
                .font(.headline)
            Picker(child ? "いまの きもち" : "大切なことについて", selection: $valueChoice) {
                Text(child ? "じぶんの ことばで かく" : "自分の言葉で残す").tag(ValueChoice.write)
                Text(ValueReflection.notFound.label(child: child)).tag(ValueChoice.notFound)
                Text(ValueReflection.exploring.label(child: child)).tag(ValueChoice.exploring)
            }
            .pickerStyle(.inline)
            if valueChoice == .write {
                ReflectionEditor(title: child ? "たいせつな こと" : "自分が見つけた価値",
                                 placeholder: child ? "じぶんの ことばで かいてね" : "一言でも、文章でもかまいません",
                                 text: $valueText)
                Text(child ? "ここに かいた ことが みになるよ" : "ここに書いた言葉が、考えの木の実になります。")
                    .font(.caption)
            } else {
                Text(child ? "まだ わからなくても のこせるよ" : "答えが出なくても、ここまでの考えをそのまま残せます。")
                    .font(.subheadline)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var canSave: Bool {
        if valueChoice == .write && valueReflection.value == nil { return false }
        return !draft.isUndecided || remainsUndecided || !finalThought.trimmed.isEmpty
    }

    private var thoughtChangeFlow: some View {
        ThoughtFlowDiagram(
            title: child ? "かんがえは どう うごいた？" : "考えの動きを見る",
            nodes: [
                .init(id: "first", title: copy.text("最初", preschool: "はじめ"), text: draft.firstThought, icon: "lightbulb", arrowLabel: child ? "みなおす" : "見直す"),
                .init(id: "notice", title: copy.text("気づき", preschool: "きづき"), text: noticedPoint.isEmpty ? copy.text("これから見つける", preschool: "これから") : noticedPoint, icon: "eye.fill", arrowLabel: draft.isUndecided ? (child ? "のこす" : "残す") : (child ? "かわる" : "移り変わる")),
                .init(id: "now", title: copy.text("今の考え", preschool: "いま"), text: finalThought.isEmpty ? copy.text("これから書く考え", preschool: "これから かくよ") : finalThought, icon: "sparkles")
            ]
        )
    }
    
    private var errorBinding: Binding<Bool> {
        Binding(get: { saveErrorMessage != nil }, set: { if !$0 { saveErrorMessage = nil } })
    }
    
    private func saveSession() {
        let now = Date()
        let session = ThinkingSession(
            themeId: theme.id,
            themeTitle: theme.title,
            themeQuestion: theme.question,
            firstThought: draft.firstThought,
            reason: draft.reason,
            confidenceLevel: draft.confidenceLevel,
            rootValueText: "",
            rootAssumptionText: "",
            missingPerspectiveText: analysis.generatedByOpenAI ? analysis.missingPerspectiveText : "",
            closeViewText: analysis.closeViewText,
            differentViewText: analysis.differentViewText,
            oppositeViewText: analysis.oppositeViewText,
            suspiciousAIAnswer: analysis.generatedSuspiciousAIAnswer,
            suspiciousAISelectedPoints: suspiciousAISelectedPoints,
            suspiciousExplanation: analysis.suspiciousExplanation,
            finalThought: finalThought.trimmed,
            changedPoint: changedPoint.trimmed,
            noticedPoint: noticedPoint.trimmed,
            createdAt: now,
            updatedAt: now,
            ageMode: draft.ageMode,
            responseType: theme.responseType,
            deepeningQuestion: draft.dialogue.last?.question,
            reflectionHint: nil,
            generatedSuspiciousAIAnswer: analysis.generatedSuspiciousAIAnswer,
            suspiciousPointOptions: analysis.suspiciousPointOptions,
            aiCautionText: analysis.aiCautionText,
            rootAnalysisFeedback: draft.isUndecided ? nil : rootAnalysisFeedback,
            differentViewsFeedback: differentViewsFeedback,
            reflectionHintFeedback: feedback,
            doubtAIFeedback: doubtAIFeedback,
            openingHook: theme.openingHook,
            selectedIntuition: draft.answerState == .choice ? draft.firstThought : "",
            intuitionChoices: theme.intuitionChoices,
            shakeQuestion: draft.dialogue.isEmpty ? theme.shakeQuestion : "",
            finalQuestion: draft.isUndecided ? ThinkingAnswerState.reflectionPrompt(for: draft.ageMode, stillThinking: remainsUndecided) : theme.finalQuestion,
            initialAnswerState: draft.answerState,
            remainsUndecided: draft.isUndecided ? remainsUndecided : (finalThought.trimmed.isEmpty && valueReflection.value == nil),
            hasUserNoticedPoint: !noticedPoint.trimmed.isEmpty,
            dialogue: draft.dialogue,
            valueReflection: valueReflection
        )
        
        do {
            try sessionStore.addSession(session)
            hasSaved = true
            savedSession = session
            showsCompletion = true
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }
    
    private var child: Bool { draft.ageMode == .preschool }
    private var copy: AgeModeTextProvider { draft.ageMode.uiText }
    private var finalPlaceholder: String {
        if draft.isUndecided {
            return remainsUndecided
                ? (child ? "かかなくても ほぞん できるよ" : "まだ言葉にできなければ、空のまま保存できます")
                : (child ? "いまの かんがえを かいてみよう" : "今まとまった考えを書いてみよう")
        }
        return child ? "まだ わからなければ かかなくても いいよ" : "今の考えや残った問いを書いてみよう（任意）"
    }
    

}

//振り返り入力
private struct ReflectionEditor: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            TextEditor(text: $text)
                .seasonalSurfacePrimaryText()
                .frame(minHeight: 120)
                .padding(8)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(alignment: .topLeading) {
                    if text.isEmpty {
                        Text(placeholder)
                            .seasonalSurfaceSecondaryText()
                            .opacity(0.72)
                            .padding(14)
                            .allowsHitTesting(false)
                    }
                }
            VoiceInputButton(text: $text)
        }
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
