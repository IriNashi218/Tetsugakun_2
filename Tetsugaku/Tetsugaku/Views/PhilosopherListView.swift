import SwiftUI

//哲学者
struct PhilosopherListView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    private var displayedPhilosophers: [Philosopher] {
        SampleData.philosophers
    }
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                SimpleHeaderView(
                    title: child ? "かんがえた ひと" : "哲学者に会おう",
                    subtitle: child ? "どんな ことを かんがえたのかな？" : "おもしろい人から、気軽にのぞいてみよう"
                )
                
                ForEach(Array(displayedPhilosophers.enumerated()), id: \.element.id) { index, philosopher in
                    NavigationLink {
                        PhilosopherDetailView(philosopher: philosopher)
                    } label: {
                        philosopherCard(philosopher, color: cardColors[index % cardColors.count])
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(child ? "かんがえた ひと" : "哲学者に会おう")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func philosopherCard(_ philosopher: Philosopher, color: Color) -> some View {
        SeasonalSpeechBubble(fallbackColor: Color(.secondarySystemBackground)) {
            HStack(spacing: 15) {
                philosopherPortrait(philosopher, size: 62, color: color)
                VStack(alignment: .leading, spacing: 5) {
                    Text(philosopher.name).font(.headline)
                    Text(child ? preschoolSummary(for: philosopher) : "「\(philosopher.catchphrase)」")
                        .font(.subheadline.bold())
                        .fixedSize(horizontal: false, vertical: true)
                    if !child {
                        Text(philosopher.shortSummary)
                            .font(.caption)
                            .foregroundStyle(season.speechBubbleSecondaryTextColor)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right.circle.fill").opacity(0.72)
            }
        }
    }
    
    private func preschoolSummary(for philosopher: Philosopher) -> String {
        switch philosopher.name {
        case "ヴォルテール": "ちがう かんがえを たいせつにした ひと"
        case "サルトル": "じぶんを じぶんで つくると かんがえた ひと"
        case "荀子": "まなんで かわれると かんがえた ひと"
        case "荘子": "みかたを かえて かんがえた ひと"
        case "孔子": "まなんで、じぶんでも かんがえた ひと"
        case "西田幾多郎": "そのままの けいけんを だいじにした ひと"
        case "ウィリアム・ジェームズ": "やって たしかめることを だいじにした ひと"
        case "フーコー": "「ふつう」って なに？と かんがえた ひと"
        case "ヘーゲル": "ちがう かんがえの さきを みた ひと"
        case "ピタゴラス": "かずの ひみつを かんがえた ひと"
        case "プロタゴラス": "ひとによって みえかたが ちがうと かんがえた ひと"
        case "ベーコン": "みて、ためして、たしかめた ひと"
        case "ベンサム": "みんなの しあわせを かんがえた ひと"
        case "ハーバーマス": "おはなしで わかりあおうとした ひと"
        case "ハイデガー": "「いきてるって なに？」を かんがえた ひと"
        case "キケロ": "じゆうと おやくそくを かんがえた ひと"
        case "ソクラテス": "ほんとうかな？って きいた ひと"
        case "カント": "ひとを たいせつにした ひと"
        case "プラトン": "みえるものの おくを かんがえた ひと"
        case "ニーチェ": "じぶんの かちを つくった ひと"
        case "エピクロス": "ちいさな しあわせを みつけた ひと"
        case "ルソー": "じゆうと おやくそくを かんがえた ひと"
        case "マルクス": "みんなの くらしを みつめた ひと"
        case "アリストテレス": "よく みて かんがえた ひと"
        case "デカルト": "ほんとうかな？から はじめた ひと"
        default: "ちがう かんがえを たいせつにした ひと"
        }
    }
    
    @ViewBuilder
    private func philosopherPortrait(_ philosopher: Philosopher, size: CGFloat, color: Color) -> some View {
        if !philosopher.imageName.isEmpty {
            Image(philosopher.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(Circle().stroke(color.opacity(0.22), lineWidth: 2))
        } else {
            Image(systemName: philosopher.symbol)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: size, height: size)
                .background(color.opacity(0.14))
                .clipShape(Circle())
        }
    }
    
    private let cardColors: [Color] = [.purple, .blue, .orange, .pink, .indigo]
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

//哲学者関連
struct PhilosopherDetailView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let philosopher: Philosopher
    
    private var relatedThemes: [PhilosophyTheme] {
        if child {
            let keywords: [String]
            switch philosopher.name {
            case "西田幾多郎": keywords = ["ともだち", "ありがとう"]
            case "荘子": keywords = ["ともだち", "うそ"]
            case "荀子": keywords = ["きまり", "やさしい"]
            case "サルトル": keywords = ["じゆう", "いや"]
            case "ウィリアム・ジェームズ": keywords = ["きまり", "うそ"]
            case "フーコー": keywords = ["きまり", "じゅんばん"]
            case "ヘーゲル": keywords = ["ともだち", "うそ"]
            case "ピタゴラス": keywords = ["じゅんばん", "ありがとう"]
            case "プロタゴラス": keywords = ["ともだち", "やさしい"]
            case "ベーコン": keywords = ["きまり", "うそ"]
            case "ベンサム": keywords = ["じゅんばん", "ひとりじめ", "やさしい"]
            case "ハーバーマス": keywords = ["ともだち", "いや", "うそ"]
            case "ハイデガー": keywords = ["じゆう", "ともだち"]
            case "キケロ": keywords = ["じゆう", "きまり", "ともだち"]
            case "ソクラテス": keywords = ["ほんとう", "うそ", "きまり"]
            case "孔子": keywords = ["やさしい", "きまり", "ありがとう"]
            default: keywords = ["ひとり", "いや", "じゆう"]
            }
            return keywords.compactMap { keyword in
                SampleData.themes.first { $0.ageMode == .preschool && $0.title.contains(keyword) }
            }
        }
        return philosopher.relatedThemeTitles.compactMap { title in
            SampleData.themes.first { $0.title == title }
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                portrait
                mainThoughtCard
                miniDiagram
                questionCard
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 22)
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(philosopher.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var portrait: some View {
        Group {
            if !philosopher.imageName.isEmpty {
                Image(philosopher.imageName)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: philosopher.symbol)
                    .resizable()
                    .scaledToFit()
                    .padding(30)
                    .foregroundStyle(season.cardAccessoryColor)
            }
        }
        .frame(width: 118, height: 118)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(season.cardAccessoryColor.opacity(0.25)))
        .shadow(color: season.cardAccessoryColor.opacity(0.12), radius: 10, y: 5)
    }
    
    private var mainThoughtCard: some View {
        VStack(spacing: 10) {
            if philosopher.isFamousWordsSummary {
                Text(child ? "かんがえかたの まとめ" : "考え方の要約（アプリ）")
                    .font(.caption.bold())
                    .foregroundStyle(season.cardSecondaryTextColor)
            }
            if philosopher.isPythagoreanSaying {
                Text(child ? "ピタゴラスの なかまたちの かんがえとして つたわる ことば" : "ピタゴラス派の考えとして伝わる言葉")
                    .font(.caption.bold())
                    .foregroundStyle(season.cardSecondaryTextColor)
            }
            if philosopher.isConceptName || philosopher.isRepresentativeStory {
                Text(philosopher.isConceptName ? (child ? "かんがえかたの なまえ" : "概念名") : (child ? "だいひょうてきな おはなし" : "代表的な話・考え"))
                    .font(.caption.bold())
                    .foregroundStyle(season.cardSecondaryTextColor)
            }
            Text(philosopher.isFamousWordsSummary || philosopher.isConceptName || philosopher.isRepresentativeStory ? philosopher.famousWords : "「\(philosopher.famousWords)」")
                .font(.title2.bold())
                .foregroundStyle(season.cardPrimaryTextColor)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(child ? preschoolWordsMeaning : philosopher.famousWordsMeaning)
                .font(.subheadline)
                .foregroundStyle(season.cardSecondaryTextColor)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 18)
        .padding(.vertical, 22)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(season.cardAccessoryColor.opacity(0.22)))
        .shadow(color: .black.opacity(0.07), radius: 12, y: 5)
    }
    
    private var miniDiagram: some View {
        let layout = diagramSteps.count > 3
            ? AnyLayout(VStackLayout(spacing: 6))
            : AnyLayout(HStackLayout(spacing: 6))
        return layout {
            ForEach(Array(diagramSteps.enumerated()), id: \.offset) { index, step in
                Text(step)
                    .font(.caption.bold())
                    .foregroundStyle(season.cardPrimaryTextColor)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .padding(.horizontal, 6)
                    .background(season.subButtonBackgroundColor, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                if index < diagramSteps.count - 1 {
                    Image(systemName: diagramSteps.count > 3 ? "arrow.down" : "arrow.right")
                        .font(.caption.bold())
                        .foregroundStyle(season.cardAccessoryColor)
                        .accessibilityHidden(true)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(diagramSteps.joined(separator: "、次に、"))
    }
    
    private var questionCard: some View {
        VStack(spacing: 14) {
            Label(child ? "ひとつ かんがえてみよう" : "ひとつ、考えてみよう", systemImage: "questionmark.bubble.fill")
                .font(.caption.bold())
                .foregroundStyle(season.cardAccessoryColor)
            Text(primaryTheme.title)
                .font(.headline)
                .foregroundStyle(season.cardPrimaryTextColor)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            NavigationLink { OpinionInputView(theme: primaryTheme) } label: {
                Label(child ? "この といで かんがえる" : "この問いで考える", systemImage: "pencil.and.outline")
                    .font(.headline)
                    .foregroundStyle(season.buttonTextColor)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(season.buttonBackgroundColor, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
            
            if let question = philosopher.questionToConsider(for: appSettings.ageMode) {
                NavigationLink {
                    PhilosopherQuestionView(philosopher: philosopher, question: question)
                } label: {
                    Label(child ? "このひとから といを もらう" : "この哲学者から問いをもらう", systemImage: "questionmark.bubble")
                        .font(.subheadline.bold())
                        .foregroundStyle(season.subButtonTextColor)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .padding(.vertical, 6)
                        .background(season.subButtonBackgroundColor, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }

            NavigationLink { PhilosopherProfileView(philosopher: philosopher) } label: {
                Label(child ? "このひとを もっと しる" : "この人をもっと知る", systemImage: "person.text.rectangle")
                    .font(.subheadline.bold())
                    .foregroundStyle(season.subButtonTextColor)
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(season.subButtonBackgroundColor, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(season.cardAccessoryColor.opacity(0.24), lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
    
    private var diagramSteps: [String] {
        switch philosopher.name {
        case "西田幾多郎", "孔子", "荘子", "荀子", "サルトル":
            return philosopher.diagramSteps
        case "ウィリアム・ジェームズ", "フーコー", "ヘーゲル", "ピタゴラス", "プロタゴラス":
            return philosopher.diagramSteps
        case "ベーコン", "ベンサム", "ハーバーマス", "ハイデガー", "キケロ":
            return philosopher.diagramSteps
        default:
            return Array(philosopher.diagramSteps.prefix(3))
        }
    }
    
    private var primaryTheme: PhilosophyTheme {
        relatedThemes.first ?? MonthlyThemeProvider.theme(for: appSettings.ageMode)
    }
    
    private var preschoolWordsMeaning: String {
        switch philosopher.name {
        case "サルトル": "じぶんが えらんだことの つみかさねで、じぶんに なっていくよ。"
        case "荀子": "まなんで つづけると、すこしずつ かわっていけるよ。"
        case "荘子": "みかたを かえると、ちがって みえるかも。"
        case "西田幾多郎": "「これなに？」って かんがえるまえの、みた・きいたを だいじにしたよ。"
        case "ウィリアム・ジェームズ": "ほんとうかな？と おもったら、やって たしかめてみよう。"
        case "フーコー": "「それって ほんとうに いいの？」って かんがえることも だいじ。"
        case "ヘーゲル": "あとから ふりかえると、わかることも あるよ。"
        case "ピタゴラス": "せかいには、かずの ひみつが かくれているかも。"
        case "プロタゴラス": "おなじものでも、ひとによって ちがって みえることが あるよ。"
        case "ベーコン": "しったことを つかうと、できることが ふえるよ。"
        case "ベンサム": "みんなが うれしくなるには、どうしたら いいかな？"
        case "ハーバーマス": "かったり まけたりより、おはなしして わかりあおう。"
        case "ハイデガー": "ことばで、せかいや じぶんのことを かんがえられるよ。"
        case "キケロ": "じゆうに すごすためにも、おやくそくは だいじなんだね。"
        case "ソクラテス": "しらないことに きづくと、もっと まなべるよ。"
        case "カント": "ひとの こたえに まかせず、じぶんでも かんがえてみよう。"
        case "プラトン": "「ふしぎだな」「どうして？」が、かんがえる はじまりだよ。"
        case "ニーチェ": "みんなの「ただしい」が ゆらぐこともある。なにを たいせつにするか、じぶんで かんがえよう。"
        case "エピクロス": "たくさん なくても、いま あるもので まんぞくできると、ゆたかな きもちに なれるよ。"
        case "ルソー": "ひとは うまれつき、じぶんで えらんで いきる じゆうが あるんだ。"
        case "マルクス": "むかしの ひとたちは、せかいが どう なっているかを かんがえてきたんだ。"
        case "アリストテレス": "ひとは、ほかの ひとと かかわりながら いきているんだ。"
        case "デカルト": "なにもかも うたがっても、いま かんがえている じぶんは いるんだ。"
        case "ヴォルテール": "じぶんと ちがう かんがえの ひとも、たいせつにしよう。"
        case "孔子": "おしえてもらったら、じぶんでも かんがえてみよう。"
        default: "きもちも すこしずつ かわっていくよ。"
        }
    }
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

private struct PhilosopherProfileView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    let philosopher: Philosopher
    
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                portrait
                
                Text(philosopher.shortSummary)
                    .font(.title3.bold())
                    .foregroundStyle(season.primaryTextColor)
                    .multilineTextAlignment(.center)
                
                profileCard(
                    title: child ? "どんな ひと？" : "どんな人？",
                    text: philosopher.personDescription,
                    icon: "person.fill"
                )
                
                profileCard(
                    title: child ? "おもしろい おはなし" : "ちょっと面白い話",
                    text: philosopher.funEpisode,
                    icon: "sparkles"
                )

                profileCard(
                    title: child ? "AIや SNSとの つながり" : "AI・SNSとのつながり",
                    text: philosopher.aiAndSNSConnection,
                    icon: "bubble.left.and.bubble.right"
                )
            }
            .padding(18)
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(philosopher.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var portrait: some View {
        Group {
            if !philosopher.imageName.isEmpty {
                Image(philosopher.imageName)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: philosopher.symbol)
                    .resizable()
                    .scaledToFit()
                    .padding(34)
                    .foregroundStyle(season.cardAccessoryColor)
            }
        }
        .frame(width: 148, height: 148)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 34, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous).stroke(season.cardAccessoryColor.opacity(0.24)))
    }
    
    private func profileCard(title: String, text: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(season.cardAccessoryColor)
            Text(text)
                .font(.body)
                .foregroundStyle(season.cardPrimaryTextColor)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(17)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(season.cardAccessoryColor.opacity(0.18)))
    }
}

private struct PhilosopherQuestionView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let philosopher: Philosopher
    let question: String
    @State private var theme: PhilosophyTheme?
    @State private var showsThinkingFlow = false

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Text(philosopher.name)
                    .font(.title3.bold())
                    .foregroundStyle(season.cardSecondaryTextColor)
                Text(question)
                    .font(.title2.bold())
                    .foregroundStyle(season.cardPrimaryTextColor)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    guard let questionTheme = PhilosophyTheme.customQuestion(question, ageMode: appSettings.ageMode) else { return }
                    theme = questionTheme
                    showsThinkingFlow = true
                } label: {
                    Text(child ? "この といを かんがえる" : "この問いを考える")
                        .frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(SeasonalPrimaryButtonStyle())
            }
            .frame(maxWidth: 480)
            .padding(.horizontal, 24)
            .padding(.vertical, 40)
            .frame(maxWidth: .infinity)
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(child ? "といを もらう" : "哲学者からの問い")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showsThinkingFlow) {
            if let theme {
                OpinionInputView(theme: theme)
                    .id(theme.id)
            }
        }
    }

    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}
