import SwiftUI

//考えの根っこ
struct RootAnalysisView: View {
    @EnvironmentObject private var aiSettings: AISettingsStore
    let draft: ThinkingSessionDraft
    @State private var analysis: AIAnalysisResult?
    private enum ReplyField { case first, followUp }
    @FocusState private var focusedReply: ReplyField?
    @State private var reply = ""
    @State private var nextQuestion: String?
    @State private var nextReply = ""
    @State private var nextAnalysis: AIAnalysisResult?
    @State private var asking = false
    @State private var usedLocalQuestion = false

    private var theme: PhilosophyTheme { draft.theme }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ThinkingStepProgressView(currentStep: 2, ageMode: draft.ageMode)
                
                CurrentQuestionCard(question: theme.title, ageMode: draft.ageMode)
                
                ThinkingRoleHeader(role: .root, child: child)
                
                if let analysis {
                    if let notice = analysis.serverFallbackNotice(for: draft.ageMode) {
                        Label(notice, systemImage: "info.circle")
                            .font(.caption)
                            .seasonalSecondaryText()
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(child ? "はじめの かんがえ" : "最初の考え").font(.caption.bold())
                        Text(draft.firstThought).font(.headline)
                        Text(draft.reason).seasonalSecondaryText()
                    }
                    let first = analysis.followUp(for: theme)
                    questionCard(first, field: .first, text: $reply, generated: analysis.generatedByOpenAI)
                        .disabled(asking || nextQuestion != nil)
                    if let nextQuestion {
                        questionCard(nextQuestion, field: .followUp, text: $nextReply, generated: !usedLocalQuestion)
                        if usedLocalQuestion && aiSettings.providerType == .server {
                            Text(child ? "よういした といだよ" : "用意した問いで続けられます。")
                                .font(.caption).seasonalSecondaryText()
                        }
                    } else if asking {
                        ProgressView(child ? "つぎの といを かんがえているよ" : "次の問いを考えています…")
                    } else if !trim(reply).isEmpty {
                        Button {
                            focusedReply = nil
                            Task { await askAgain(first) }
                        } label: {
                            Label(child ? "もう ひとつ きいてみる" : "もう一歩、考えてみる", systemImage: "bubble.left.and.bubble.right")
                        }
                        .buttonStyle(.bordered)
                        if aiSettings.providerType == .server {
                            Text(child ? "おすと いまの こたえも AIに おくるよ" : "押すと、今の返答も分析サーバーに送ります。")
                                .font(.caption).seasonalSecondaryText()
                        }
                    }
                    Text(child ? "まだ わからなくても つぎに すすめるよ" : "答えが浮かばなくても、そのまま次へ進めます。")
                        .font(.subheadline).seasonalSecondaryText()
                    PrimaryNavigationLink(title: copy.text("いろいろな考えを見る", preschool: "いろいろな かんがえを みる"), systemImage: "rectangle.stack.fill") {
                        DifferentViewsView(draft: withDialogue(first), analysis: nextAnalysis ?? analysis, rootAnalysisFeedback: .none)
                    }
                    .disabled(asking)
                } else {
                    ProgressView(child ? "といを かんがえているよ" : "問いを準備しています…")
                }
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(child ? "とじる" : "完了") { focusedReply = nil }
            }
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(copy.text("自分に問いかける", preschool: "じぶんに きいてみよう"))
        .navigationBarTitleDisplayMode(.inline)
        .exitConfirmation(ageMode: draft.ageMode)
        .task { await loadAnalysis() }
    }
    private var child: Bool { draft.ageMode == .preschool }
    private var copy: AgeModeTextProvider { draft.ageMode.uiText }
    
    private func questionCard(_ question: String, field: ReplyField, text: Binding<String>, generated: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(generated ? (child ? "AIからの とい" : "AIからの問い") : (child ? "かんがえてみよう" : "考えてみよう"),
                  systemImage: "questionmark.bubble")
                .font(.caption.bold())
            Text(question).font(.headline).fixedSize(horizontal: false, vertical: true)
            // 改行で回答が消えないよう、次の問いへはボタンで進む。
            TextEditor(text: text)
                .focused($focusedReply, equals: field)
                .accessibilityIdentifier(field == .first ? "deepening.reply" : "deepening.followUpReply")
                .accessibilityLabel(question)
                .foregroundStyle(Color.primary)
                .scrollContentBackground(.hidden)
                .frame(height: 120)
                .padding(8)
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                .overlay(alignment: .topLeading) {
                    if text.wrappedValue.isEmpty {
                        Text(child ? "どう おもう？" : "思い浮かんだこと（任意）")
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 13).padding(.vertical, 16)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
            VoiceInputButton(text: text, compact: true)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func trim(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func withDialogue(_ first: String) -> ThinkingSessionDraft {
        var result = draft
        result.dialogue = [ThoughtExchange(question: first, reply: trim(reply))]
        if let nextQuestion {
            result.dialogue.append(ThoughtExchange(question: nextQuestion, reply: trim(nextReply)))
        }
        return result
    }

    private func askAgain(_ first: String) async {
        guard !asking, nextQuestion == nil, !trim(reply).isEmpty else { return }
        asking = true
        defer { asking = false }
        if aiSettings.providerType == .server {
            var request = draft.analysisRequest
            request.previousExchange = ThoughtExchange(question: first, reply: trim(reply))
            if let result = try? await service.analyze(request: request), result.generatedByOpenAI {
                let question = trim(result.deepeningQuestion)
                if !question.isEmpty && question != first {
                    nextQuestion = question
                    nextAnalysis = result
                    return
                }
            }
        }
        usedLocalQuestion = true
        nextQuestion = child ? "いまの おはなしで、いちばん だいじな ところは どこかな？" : "今の答えの中で、状況が変わっても大切にしたいことは何ですか？"
    }

    private func loadAnalysis() async {
        guard analysis == nil else { return }
        guard aiSettings.providerType == .server else {
            analysis = .fallback(for: theme, ageMode: draft.ageMode)
            return
        }
        let request = draft.analysisRequest
        do {
            let result = try await service.analyze(request: request)
            if result.generatedByOpenAI {
                analysis = result
            } else {
                var prepared = AIAnalysisResult.fallback(for: theme, ageMode: draft.ageMode)
                prepared.usedServerFallback = result.usedServerFallback
                analysis = prepared
            }
        } catch {
            var prepared = AIAnalysisResult.fallback(for: theme, ageMode: draft.ageMode)
            prepared.usedServerFallback = true
            analysis = prepared
        }
    }
    
    private var service: any AIAnalysisServiceProtocol {
        AIAnalysisServiceFactory.makeService(for: aiSettings.providerType, serverURL: aiSettings.serverURL)
    }
}
