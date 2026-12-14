import SwiftUI

//定義作成
struct DefinitionLabView: View {
    @EnvironmentObject private var definitionStore: DefinitionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    @State private var word = ""
    @State private var showsHints = false
    @State private var firstDefinition = ""
    @State private var selectedChoice = ""
    @EnvironmentObject private var aiSettings: AISettingsStore
    @State private var dialogue = DefinitionDialogue(word: "", answer: "", ageMode: .adult, undecided: false)
    @State private var askingAgain = false
    @State private var originalQuestion: DefinitionDialogue.Question?
    @State private var conflictAnswer = ""
    @State private var revisedDefinition = ""
    @State private var currentStep = 1
    @State private var savedDefinition: DefinitionEntry?
    @State private var showsCompletion = false
    @State private var errorMessage: String?
    
    private var suggestedWords: [String] {
        (child ? DefinitionPromptCatalog.preschoolPrompts : DefinitionPromptCatalog.standardPrompts).map(\.word)
    }

    private var firstAnswer: String {
        selectedChoice.isEmpty ? firstDefinition.trimmed : selectedChoice
    }

    private var prompt: DefinitionPrompt {
        DefinitionPromptCatalog.prompt(for: word.trimmed, ageMode: appSettings.ageMode)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Text("\(currentStep) / 5")
                        .font(.caption.bold()).foregroundStyle(.tint)
                    ProgressView(value: Double(currentStep), total: 5)
                }
                
                if currentStep > 1 { selectedWordCard }
                stepContent
                if currentStep == 2 && aiSettings.providerType == .server {
                    Text(copy.text("「次へ」で言葉と最初の答えを分析サーバーに送り、AIが問いを考えます。", preschool: "つぎへ すすむと、ことばと こたえを AIに おくるよ。"))
                        .font(.caption)
                }
                navigationButtons
            }
            .padding()
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(copy.text("ことばの定義ラボ", preschool: "ことばを かんがえる"))
        .navigationBarTitleDisplayMode(.inline)
        .exitConfirmation(ageMode: appSettings.ageMode)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink { DefinitionHistoryView() } label: { Image(systemName: "clock.arrow.circlepath") }
                    .accessibilityLabel(copy.text("保存した定義", preschool: "これまでの いみ"))
            }
        }
        .navigationDestination(isPresented: $showsCompletion) {
            if let savedDefinition { DefinitionCompleteView(definition: savedDefinition) }
        }
        .alert(copy.text("保存できませんでした", preschool: "ほぞん できなかったよ"), isPresented: errorBinding) {
            Button(copy.text("OK", preschool: "わかった"), role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
        .onChange(of: word.trimmed) { _, _ in clearAnswers() }
        .onChange(of: appSettings.ageMode) { _, _ in resetForAgeMode() }
    }
    
    private var wordStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(copy.text("考えたい言葉を選ぶか、入力しよう", preschool: "ことばを えらぶか、かいてみよう"), systemImage: "text.book.closed.fill")
                .font(.title3.bold())
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 8)], spacing: 8) {
                ForEach(suggestedWords, id: \.self) { item in
                    Button {
                        word = item
                    } label: {
                        Text(item)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(word == item ? season.selectedTextColor : season.surfacePrimaryTextColor)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 36)
                            .background(
                                word == item ? season.choiceChipSelectedBackgroundColor : season.choiceChipBackgroundColor,
                                in: Capsule()
                            )
                            .overlay {
                                Capsule().stroke(season.buttonTextColor.opacity(word == item ? 0.22 : 0.08), lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            TextField(copy.text("自分で入力", preschool: "じぶんで いれる"), text: $word)
                .textFieldStyle(.plain)
                .foregroundStyle(season.surfacePrimaryTextColor)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(season.inputBackgroundColor, in: RoundedRectangle(cornerRadius: 12))
                .overlay { RoundedRectangle(cornerRadius: 12).stroke(season.buttonTextColor.opacity(0.10)) }
        }
        .padding()
        .foregroundStyle(season.surfacePrimaryTextColor)
        .background(season.contentCardBackgroundColor.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    private var selectedWordCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "text.book.closed.fill")
                .font(.title2).foregroundStyle(season.buttonTextColor)
                .frame(width: 48, height: 48)
                .background(season.subButtonBackgroundColor).clipShape(Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(copy.text("いま考えていることば", preschool: "いまの ことば"))
                    .font(.caption).foregroundStyle(season.surfaceSecondaryTextColor)
                Text(prompt.word).font(.title2.bold()).lineLimit(1)
            }
            Spacer()
            Button(copy.text("変更", preschool: "かえる")) {
                withAnimation { currentStep = 1 }
            }
            .font(.caption.bold()).buttonStyle(SeasonalSecondaryButtonStyle())
        }
        .padding(14)
        .foregroundStyle(season.surfacePrimaryTextColor)
        .background(season.contentCardBackgroundColor.opacity(0.90))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case 1:
            wordStep
        case 2:
            firstAnswerStep
        case 3:
            dialogueStep
                .task(id: askingAgain) { await loadQuestion() }
        case 4:
            inputCard(
                question: prompt.conflictQuestion,
                placeholder: child ? "\(prompt.word)の ことを かんがえてみよう" : "思い浮かんだことを自由に書いてみよう",
                text: $conflictAnswer,
                icon: "arrow.left.arrow.right"
            )
        default:
            inputCard(
                question: prompt.finalQuestion,
                placeholder: child ? "\(prompt.word)って どんな こと？" : "\(prompt.word)とは何か、自分の言葉で書こう",
                text: $revisedDefinition,
                icon: "pencil.and.outline",
                hint: prompt.hintText
            )
        }
    }
    
    private var dialogueStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(copy.text("あなたの最初の答え", preschool: "はじめの こたえ")).font(.caption.bold())
            Text(dialogue.answer).fixedSize(horizontal: false, vertical: true)
            if let first = dialogue.first {
                dialogueCard(first, text: $dialogue.reply, optional: dialogue.undecided)
                    .disabled(askingAgain || dialogue.followUp != nil)
                if !askingAgain && dialogue.followUp == nil && dialogue.reply.trimmed.isEmpty {
                    if let originalQuestion {
                        Button(copy.text("AIの問いに戻す", preschool: "もとの といに もどす")) {
                            dialogue.first = originalQuestion
                            self.originalQuestion = nil
                        }
                    } else if first.generated && first.text != dialogue.simpleQuestion.text {
                        Button(copy.text("もっとやさしい問いにする", preschool: "もっと かんたんに")) {
                            originalQuestion = first
                            dialogue.first = dialogue.simpleQuestion
                        }
                    }
                }
                if let followUp = dialogue.followUp {
                    dialogueCard(followUp, text: $dialogue.furtherReply, optional: true)
                } else if !askingAgain && !dialogue.reply.trimmed.isEmpty {
                    Button(copy.text("もう一問、深める", preschool: "もうひとつ きく")) {
                        askingAgain = true
                    }
                    .buttonStyle(SeasonalSecondaryButtonStyle())
                    if aiSettings.providerType == .server {
                        Text(copy.text("押すと、今の質問と返答も分析サーバーに送ります。", preschool: "おすと、いまの おはなしも AIに おくるよ。"))
                            .font(.caption)
                    }
                }
            }
            if dialogue.first == nil || askingAgain {
                ProgressView(copy.text("問いを考えています", preschool: "かんがえているよ"))
            }
        }
    }

    private func dialogueCard(_ question: DefinitionDialogue.Question, text: Binding<String>, optional: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if question.generated {
                Label(copy.text("AIからの問い", preschool: "AIからの とい"), systemImage: "sparkles")
                    .font(.caption.bold())
            } else if aiSettings.providerType == .server && !(originalQuestion != nil && question.text == dialogue.first?.text) {
                Text(copy.text("AIの問いを取得できなかったので、用意した問いを表示しています。", preschool: "よういした といで かんがえてみよう。"))
                    .font(.caption)
            }
            inputFields(
                question: question.text,
                placeholder: optional ? copy.text("一言でも、空欄でも大丈夫です（任意）", preschool: "かかなくても いいよ")
                    : copy.text("一言でも、想像したことでも大丈夫です", preschool: "ひとことでも いいよ"),
                text: text, icon: "questionmark.bubble.fill"
            )
        }
        .padding()
        .foregroundStyle(season.surfacePrimaryTextColor)
        .background(season.contentCardBackgroundColor.opacity(0.94), in: RoundedRectangle(cornerRadius: 18))
    }

    private func loadQuestion() async {
        let followUp = askingAgain
        guard followUp || dialogue.first == nil else { return }
        let snapshot = dialogue
        var result: AIAnalysisResult?
        if aiSettings.providerType == .server {
            let service = AIAnalysisServiceFactory.makeService(for: .server, serverURL: aiSettings.serverURL)
            result = try? await service.analyze(request: snapshot.request)
        }
        guard !Task.isCancelled, currentStep == 3, snapshot.answer == dialogue.answer else { return }
        let question = snapshot.question(from: result)
        if followUp {
            dialogue.followUp = question
            askingAgain = false
        } else {
            dialogue.first = question
        }
    }

    private var firstAnswerStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            if selectedChoice.isEmpty && !showsHints {
                inputFields(
                    question: prompt.firstQuestion,
                    placeholder: child ? "おもいついたことを かいてね" : "思い浮かんだ場面や気持ちから書いても大丈夫です",
                    text: $firstDefinition,
                    icon: "pencil",
                    hint: prompt.choices.isEmpty ? prompt.openingQuestion : nil
                )
            } else {
                Label(prompt.firstQuestion, systemImage: "questionmark.bubble.fill")
                    .font(.title3.bold())
            }
            if !prompt.choices.isEmpty || !selectedChoice.isEmpty {
                Button {
                    showsHints = !showsHints && selectedChoice.isEmpty
                    selectedChoice = ""
                } label: {
                    if showsHints || !selectedChoice.isEmpty {
                        Label(copy.text("自分の言葉で書く", preschool: "じぶんで かく"), systemImage: "pencil")
                    } else {
                        Label(copy.text("ヒントを見る（考え方の例）", preschool: "ヒントを みる"), systemImage: "lightbulb")
                    }
                }
                .buttonStyle(SeasonalSecondaryButtonStyle())
            }
            ForEach((showsHints ? prompt.choices : []) + [prompt.undecided], id: \.self) { choice in
                Button {
                    selectedChoice = selectedChoice == choice ? "" : choice
                } label: {
                    HStack {
                        Image(systemName: selectedChoice == choice ? "checkmark.circle.fill" : "circle")
                        Text(choice).multilineTextAlignment(.leading)
                        Spacer()
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(selectedChoice == choice ? season.selectedTextColor : season.surfacePrimaryTextColor)
                    .background(
                        selectedChoice == choice ? season.choiceChipSelectedBackgroundColor : season.choiceChipBackgroundColor,
                        in: RoundedRectangle(cornerRadius: 12)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .foregroundStyle(season.surfacePrimaryTextColor)
        .background(season.contentCardBackgroundColor.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    private func inputCard(
        question: String,
        placeholder: String,
        text: Binding<String>,
        icon: String,
        hint: String? = nil
    ) -> some View {
        inputFields(question: question, placeholder: placeholder, text: text, icon: icon, hint: hint)
            .padding()
            .foregroundStyle(season.surfacePrimaryTextColor)
            .background(season.contentCardBackgroundColor.opacity(0.94))
            .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func inputFields(
        question: String,
        placeholder: String,
        text: Binding<String>,
        icon: String,
        hint: String? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(question, systemImage: icon).font(.title3.bold())
            TextEditor(text: text)
                .frame(minHeight: 180)
                .padding(8)
                .foregroundStyle(season.surfacePrimaryTextColor)
                .scrollContentBackground(.hidden)
                .background(season.inputBackgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(alignment: .topLeading) {
                    if text.wrappedValue.isEmpty {
                        Text(placeholder).font(.subheadline).foregroundStyle(season.surfaceSecondaryTextColor.opacity(0.72))
                            .padding(14).allowsHitTesting(false)
                    }
                }
            VoiceInputButton(text: text)
            if let hint {
                DisclosureGroup(copy.text("ヒントを見る", preschool: "ヒントを みる")) {
                    Label(hint, systemImage: "lightbulb.fill")
                        .font(.caption).foregroundStyle(season.surfaceSecondaryTextColor).padding(.top, 6)
                }
                .font(.caption.bold())
            }
        }
    }

    private var navigationButtons: some View {
        HStack(spacing: 12) {
            if currentStep > 1 {
                Button { withAnimation { currentStep -= 1 } } label: {
                    Label(copy.text("戻る", preschool: "もどる"), systemImage: "chevron.left").frame(maxWidth: .infinity)
                }
                .buttonStyle(SeasonalSecondaryButtonStyle())
            }
            if currentStep < 5 {
                Button {
                    if currentStep == 2 && (dialogue.answer != firstAnswer || dialogue.undecided != (selectedChoice == prompt.undecided)) {
                        dialogue = DefinitionDialogue(word: prompt.word, answer: firstAnswer, ageMode: appSettings.ageMode,
                                                      undecided: selectedChoice == prompt.undecided)
                        askingAgain = false
                        originalQuestion = nil
                    }
                    withAnimation { currentStep += 1 }
                } label: {
                    Label(copy.next, systemImage: "chevron.right").frame(maxWidth: .infinity)
                }
                .buttonStyle(SeasonalPrimaryButtonStyle())
                .disabled(!canAdvance)
            } else {
                Button(action: saveDefinition) {
                    Label(copy.text("この定義を保存する", preschool: "ことばを ほぞん"), systemImage: "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SeasonalPrimaryButtonStyle())
                .disabled(revisedDefinition.trimmed.isEmpty)
            }
        }
    }
    
    private var canAdvance: Bool {
        switch currentStep {
        case 1: !prompt.word.isEmpty
        case 2: !firstAnswer.isEmpty && (!showsHints || !selectedChoice.isEmpty)
        case 3: dialogue.first != nil && !askingAgain && (dialogue.undecided || !dialogue.reply.trimmed.isEmpty)
        case 4: !conflictAnswer.trimmed.isEmpty
        default: !revisedDefinition.trimmed.isEmpty
        }
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    
    private func saveDefinition() {
        let now = Date()
        let entry = DefinitionEntry(
            word: prompt.word,
            firstDefinition: firstAnswer,
            exampleText: selectedChoice,
            dilemmaText: conflictAnswer.trimmed,
            revisedDefinition: revisedDefinition.trimmed,
            selectedChoice: selectedChoice,
            reasonText: dialogue.reply.trimmed,
            dialogue: dialogue.exchanges,
            promptQuestion: prompt.conflictQuestion,
            conflictAnswer: conflictAnswer.trimmed,
            ageMode: appSettings.ageMode,
            createdAt: now,
            updatedAt: now
        )
        do {
            try definitionStore.addDefinition(entry)
            savedDefinition = entry
            showsCompletion = true
            clearAnswers()
            currentStep = 1
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func clearAnswers() {
        showsHints = child && !prompt.choices.isEmpty
        firstDefinition = ""
        selectedChoice = ""
        originalQuestion = nil
        dialogue = DefinitionDialogue(word: "", answer: "", ageMode: appSettings.ageMode, undecided: false)
        askingAgain = false
        conflictAnswer = ""
        revisedDefinition = ""
    }
    
    private func resetForAgeMode() {
        word = ""
        clearAnswers()
        currentStep = 1
    }
    
    private var errorBinding: Binding<Bool> {
        Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
    }
    private var child: Bool { appSettings.ageMode == .preschool }
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
