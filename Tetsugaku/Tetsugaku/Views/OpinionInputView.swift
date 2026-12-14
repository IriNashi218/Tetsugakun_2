import SwiftUI

//問い最初
struct OpinionInputView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let theme: PhilosophyTheme
    
    @State private var showsChoices = false
    @State private var choice: String?
    @State private var directThought = ""
    @State private var selectedAnswerState: ThinkingAnswerState = .choice
    @State private var reason = ""
    @State private var concern = ""
    @FocusState private var focusedInput: InputField?
    
    private enum InputField { case firstThought, reason }
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ThinkingStepProgressView(currentStep: 1, ageMode: appSettings.ageMode, skipsRoot: isUndecided)
                    
                    CurrentQuestionCard(question: theme.title, ageMode: appSettings.ageMode)
                    
                    ThinkingRoleHeader(role: .firstThought, child: child)
                    if !child && !theme.intuitionChoices.isEmpty {
                        Button {
                            showsChoices.toggle()
                            choice = nil
                            selectedAnswerState = showsChoices ? .choice : .freeInput
                            focusedInput = nil
                        } label: {
                            Label(showsChoices ? "自分の言葉で書く" : "ヒントを見る（考え方の例）",
                                  systemImage: showsChoices ? "pencil" : "lightbulb")
                        }
                        .buttonStyle(.bordered)
                    }
                    if usesDirectInput {
                        Picker(child ? "どう かんがえる？" : "考えの状態", selection: Binding(
                            get: { isUndecided ? ThinkingAnswerState.undecided : .freeInput },
                            set: { selectedAnswerState = $0 }
                        )) {
                            Text(child ? "じぶんの かんがえを かく" : "自分の考えを書く").tag(ThinkingAnswerState.freeInput)
                            Text(ThinkingAnswerState.undecidedLabel(for: appSettings.ageMode)).tag(ThinkingAnswerState.undecided)
                        }
                        .pickerStyle(.inline)
                        if !isUndecided {
                            inputEditor(
                                title: child ? "いまの かんがえは？" : "まず、どう思いましたか？",
                                placeholder: openEndedPlaceholder,
                                text: $directThought,
                                field: .firstThought
                            )
                        }
                    } else {
                        Text(theme.intuitionQuestion)
                            .font(.headline)
                            .seasonalPrimaryText()

                        VStack(spacing: 10) {
                            ForEach(answerOptions, id: \.self) { option in
                                Button {
                                    choice = option
                                    selectedAnswerState = option == ThinkingAnswerState.otherLabel(for: appSettings.ageMode)
                                        ? .freeInput : ThinkingAnswerState.isUndecidedOption(option) ? .undecided : .choice
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: choice == option ? "checkmark.circle.fill" : "circle")
                                            .font(.title3)
                                        Text(option)
                                            .font(.headline)
                                            .multilineTextAlignment(.leading)
                                            .fixedSize(horizontal: false, vertical: true)
                                        Spacer()
                                    }
                                    .foregroundStyle(choice == option ? season.selectedTextColor : season.surfacePrimaryTextColor)
                                    .padding()
                                    .background(choice == option ? season.choiceChipSelectedBackgroundColor : season.choiceChipBackgroundColor)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(choice == option ? season.buttonTextColor.opacity(0.28) : Color.clear, lineWidth: 2)
                                    }
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    if !usesDirectInput && selectedAnswerState == .freeInput {
                        inputEditor(
                            title: child ? "あなたの かんがえは？" : "自分の考えを書いてみよう",
                            placeholder: openEndedPlaceholder,
                            text: $directThought,
                            field: .firstThought
                        )
                        .id(InputField.firstThought)
                    }

                    if let choice, selectedAnswerState == .choice {
                        Label("「\(choice)」", systemImage: "checkmark.circle.fill")
                            .font(.subheadline.bold())
                            .foregroundStyle(season.buttonTextColor)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(season.subButtonBackgroundColor.opacity(0.86), in: Capsule())
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    if !firstThought.isEmpty {
                        Label(isUndecided ? (child ? "きになること" : "気になること・知りたいこと") : (child ? "りゆう・きもち" : "理由・気持ち"), systemImage: ThinkingRole.reason.icon)
                            .font(.headline)
                            .foregroundStyle(reasonLabelColor)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(reasonLabelColor.opacity(season == .winter ? 0.22 : 0.11), in: Capsule())
                            .accessibilityAddTraits(.isHeader)
                        inputEditor(
                            title: reasonTitle,
                            placeholder: reasonPlaceholder,
                            text: isUndecided ? $concern : $reason,
                            field: .reason
                        )
                        .id(InputField.reason)
                        if !isUndecided {
                            DisclosureGroup(child ? "りゆうの ヒント" : "理由が浮かばないとき") {
                                reasonQuickChoices
                            }
                        }
                    }
                    
                    Color.clear.frame(height: 8)
                }
                .padding()
            }
            .onChange(of: choice) { _, newChoice in
                guard newChoice != nil else { return }
                let field: InputField = selectedAnswerState == .freeInput ? .firstThought : .reason
                withAnimation { proxy.scrollTo(field, anchor: .center) }
                focusedInput = isUndecided ? nil : field
            }
        }
        .screenBackground()
        .onChange(of: selectedAnswerState) { _, _ in
            if usesDirectInput { focusedInput = nil }
        }
        .safeAreaInset(edge: .bottom) {
            nextButton
                .padding(.horizontal)
                .padding(.vertical, 10)
                .background(Color.clear)
        }
        .seasonalAppBackground()
        .navigationTitle(child ? "といを かんがえる" : "問いを考える")
        .navigationBarTitleDisplayMode(.inline)
        .exitConfirmation(ageMode: appSettings.ageMode)
    }
    
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var reasonLabelColor: Color {
        season == .winter ? season.linkTextColor : ThinkingRole.reason.color
    }
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private var canContinue: Bool {
        isUndecided || (!firstThought.isEmpty && !reason.trimmed.isEmpty)
    }
    
    private var usesDirectInput: Bool {
        theme.intuitionChoices.isEmpty || (!child && !showsChoices)
    }
    
    private var firstThought: String {
        if isUndecided { return ThinkingAnswerState.undecidedLabel(for: appSettings.ageMode) }
        return usesDirectInput || selectedAnswerState == .freeInput ? directThought.trimmed : choice ?? ""
    }
    
    private var isUndecided: Bool { selectedAnswerState == .undecided }
    private var answerOptions: [String] {
        var options = theme.intuitionChoices.filter {
            !ThinkingAnswerState.isUndecidedOption($0) && $0 != ThinkingAnswerState.otherLabel(for: appSettings.ageMode)
        }
        options.append(ThinkingAnswerState.undecidedLabel(for: appSettings.ageMode))
        options.append(ThinkingAnswerState.otherLabel(for: appSettings.ageMode))
        return options
    }
    private var draft: ThinkingSessionDraft {
        ThinkingSessionDraft(
            theme: theme, ageMode: appSettings.ageMode, firstThought: firstThought,
            reason: isUndecided ? concern.trimmed : reason.trimmed, confidenceLevel: isUndecided ? 0 : 3,
            answerState: isUndecided ? .undecided : usesDirectInput ? .freeInput : selectedAnswerState
        )
    }

    private var reasonTitle: String {
        isUndecided ? ThinkingAnswerState.concernPrompt(for: appSettings.ageMode) : theme.reasonQuestion
    }

    private var openEndedPlaceholder: String {
        child
        ? "おもいついたことを かいてみよう"
        : "「\(theme.title)」について、思いついたことを一つ書いてみよう"
    }
    
    private var reasonPlaceholder: String {
        if isUndecided { return child ? "かかなくても いいよ" : "思いつかなければ、空のまま進めます" }
        return child
        ? "なんとなくでも いいよ。すこし かいてみよう"
        : "なんとなく、でもOK。少しだけ書いてみよう"
    }
    
    private var reasonChoices: [String] {
        child
        ? ["そう おもったことが あるから", "だれかに きいたから", "なんとなく そう おもう"]
        : ["自分もそう感じたことがあるから", "身近な人の話を聞いたから", "まだ理由をうまく言えない"]
    }
    
    private var reasonQuickChoices: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(child ? "ちかい きもちを えらんでも いいよ" : "近い気持ちを選んでもOK")
                .font(.caption)
                .seasonalSecondaryText()
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: child ? 96 : 124), spacing: 8)], spacing: 8) {
                ForEach(reasonChoices, id: \.self) { option in
                    Button {
                        reason = option
                        focusedInput = nil
                    } label: {
                        HStack(spacing: 6) {
                            if reason.trimmed == option {
                                Image(systemName: "checkmark.circle.fill")
                            }
                            Text(option)
                                .lineLimit(2)
                                .minimumScaleFactor(0.85)
                        }
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .padding(.horizontal, 10)
                        .foregroundStyle(reason.trimmed == option ? season.selectedTextColor : season.buttonTextColor)
                        .background(
                            reason.trimmed == option
                            ? season.choiceChipSelectedBackgroundColor
                            : season.choiceChipBackgroundColor,
                            in: Capsule()
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    @ViewBuilder
    private func inputEditor(title: String, placeholder: String, text: Binding<String>, field: InputField) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .seasonalPrimaryText()
            TextEditor(text: text)
                .seasonalSurfacePrimaryText()
                .frame(minHeight: 88, maxHeight: 112)
                .padding(8)
                .background(season.inputBackgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(season.cardAccessoryColor.opacity(0.22), lineWidth: 1)
                }
                .autocorrectionDisabled(true)
                .textInputAutocapitalization(.never)
                .textContentType(nil)
                .focused($focusedInput, equals: field)
                .overlay(alignment: .topLeading) {
                    if text.wrappedValue.isEmpty {
                        Text(placeholder).seasonalSurfaceSecondaryText().opacity(0.72).padding(14).allowsHitTesting(false)
                    }
                }
            VoiceInputButton(text: text, compact: true)
        }
    }
    
    private var nextButton: some View {
        PrimaryNavigationLink(title: copy.next, systemImage: "arrow.right") {
            if isUndecided {
                DifferentViewsView(draft: draft, analysis: .undecided(for: theme, ageMode: draft.ageMode), rootAnalysisFeedback: .none)
            } else {
                RootAnalysisView(draft: draft)
            }
        }
        .disabled(!canContinue)
    }

}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
