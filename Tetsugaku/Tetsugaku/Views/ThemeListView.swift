import SwiftUI

//問いテーマ選択
struct ThemeListView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    @State private var selectedCategory = "すべて"
    @State private var showsAllAges = false
    
    var body: some View {
        List {
            Section {
                NavigationLink {
                    CustomQuestionInputView()
                } label: {
                    Label(copy.text("自分で問いを作る", preschool: "じぶんで といを つくる"), systemImage: "square.and.pencil")
                        .foregroundStyle(season.cardPrimaryTextColor)
                }
            }
            Section {
                Picker(copy.text("カテゴリ", preschool: "なかま"), selection: $selectedCategory) {
                    Text(copy.text("すべて", preschool: "ぜんぶ")).tag("すべて")
                    ForEach(ThemeCatalog.categoryOrder, id: \.self) { Text($0).tag($0) }
                }
                .foregroundStyle(season.cardPrimaryTextColor)
                Toggle(copy.text("ほかの年代も表示", preschool: "ほかの ことばも みる"), isOn: $showsAllAges)
                    .foregroundStyle(season.cardPrimaryTextColor)
            } footer: {
                Text(copy.text("いまのモード：", preschool: "いまは ") + appSettings.ageMode.displayName)
            }
            ForEach(ThemeCatalog.categoryOrder, id: \.self) { category in
                if !themes(in: category).isEmpty {
                    Section(copy.text(category, preschool: "ことば")) {
                        ForEach(themes(in: category)) { theme in
                            NavigationLink {
                                OpinionInputView(theme: theme)
                            } label: {
                                ThemeCard(theme: theme)
                            }
                            .foregroundStyle(season.cardPrimaryTextColor)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .seasonalAppBackground()
        .navigationTitle(copy.chooseTheme)
        .navigationBarTitleDisplayMode(.inline)
    }
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    
    private func themes(in category: String) -> [PhilosophyTheme] {
        SampleData.themes.filter {
            (selectedCategory == "すべて" || $0.category == selectedCategory) &&
            $0.category == category && (showsAllAges || $0.ageMode == appSettings.ageMode) &&
            isAllowedForCurrentMode($0)
        }
    }
    
    private func isAllowedForCurrentMode(_ theme: PhilosophyTheme) -> Bool {
        guard appSettings.ageMode == .preschool else { return true }
        return theme.category != "AI・SNS" && !theme.title.contains("AI") && !theme.title.contains("SNS")
    }
}

//問いテーマカード
private struct ThemeCard: View {
    let theme: PhilosophyTheme
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(theme.title)
                .font(.headline)
                .foregroundStyle(season.cardPrimaryTextColor)
            
            Text(theme.shortDescription)
                .font(.subheadline)
                .foregroundStyle(season.cardSecondaryTextColor)
            
            HStack(spacing: 8) {
                PhilosophyFieldTagsView(fields: theme.philosophyFields, ageMode: theme.ageMode)
                if theme.ageMode != .preschool {
                    ThemeTag(text: theme.category, icon: "folder.fill", color: categoryColor)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }
    
    private var categoryColor: Color {
        switch theme.category {
        case "自分": .blue
        case "人間関係": .pink
        case "学校・生活": .orange
        case "AI・SNS": .purple
        case "社会": .green
        default: .teal
        }
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

private struct ThemeTag: View {
    let text: String
    let icon: String
    let color: Color
    
    var body: some View {
        Label(text, systemImage: icon)
            .font(.caption2.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(color.opacity(0.10))
            .clipShape(Capsule())
    }
}

private struct CustomQuestionInputView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    @State private var question = ""
    @State private var createdTheme: PhilosophyTheme?
    @State private var showsThinkingFlow = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(copy.prompt)
                    .font(.title2.bold())
                    .foregroundStyle(season.cardPrimaryTextColor)
                TextField(copy.placeholder, text: $question, axis: .vertical)
                    .lineLimit(3...6)
                    .font(.body)
                    .foregroundStyle(season.cardPrimaryTextColor)
                    .padding(18)
                    .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 18))
                    .accessibilityLabel(copy.prompt)

                Button {
                    guard let theme = PhilosophyTheme.customQuestion(question, ageMode: appSettings.ageMode) else { return }
                    createdTheme = theme
                    showsThinkingFlow = true
                } label: {
                    Text(copy.button)
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(SeasonalPrimaryButtonStyle())
                .disabled(question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .frame(maxWidth: 480)
            .padding(.horizontal, 24)
            .padding(.vertical, 32)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(copy.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showsThinkingFlow) {
            if let createdTheme {
                OpinionInputView(theme: createdTheme)
                    .id(createdTheme.id)
            }
        }
    }

    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var copy: (title: String, prompt: String, placeholder: String, button: String) {
        switch appSettings.ageMode {
        case .preschool:
            return ("といを つくる", "なにを かんがえたい？", "ともだちって なに？", "この といで かんがえる")
        case .elementary:
            return ("自分で問いを作る", "考えてみたいことを書こう", "友だちって何？", "この問いを考える")
        case .juniorHigh:
            return ("自分で問いを作る", "考えてみたい問いを書いてみよう", "がんばるって必要？", "この問いを考える")
        case .adult:
            return ("自分で問いを作る", "考えたい問いを入力してください", "自由とは何か？", "この問いを考える")
        }
    }
}
