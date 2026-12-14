import SwiftUI

//哲学の分野を見る
struct PhilosophyFieldsView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(spacing: 8) {
                    Image(systemName: "circle.hexagongrid.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(season.learningAccentColor(at: 1))
                    Text(child ? "てつがく" : "哲学").font(.largeTitle.bold())
                    Text(child ? "いろいろな なぜ？が あるよ" : "一つの問いから、いろいろな分野へ広がります")
                        .font(.subheadline).foregroundStyle(season.cardMutedTextColor).multilineTextAlignment(.center)
                }
                .foregroundStyle(season.cardPrimaryTextColor)
                .frame(maxWidth: .infinity).padding(20)
                .background(season.contentCardBackgroundColor.opacity(0.94)).clipShape(RoundedRectangle(cornerRadius: 24))
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(Array(displayedFields.enumerated()), id: \.element.id) { index, field in
                        let accent = season.learningAccentColor(at: index)
                        NavigationLink { PhilosophyFieldThemesView(field: field) } label: {
                            VStack(alignment: .leading, spacing: 9) {
                                HStack {
                                    Image(systemName: field.icon).font(.title2).foregroundStyle(accent)
                                    Spacer()
                                    Image(systemName: "arrow.right.circle.fill").foregroundStyle(accent.opacity(0.78))
                                }
                                Text(child ? field.preschoolName : PhilosophyFieldStyle.friendlyName(for: field.name)).font(.headline)
                                if !child {
                                    Text(field.name)
                                        .font(.caption2.bold())
                                        .foregroundStyle(season.cardMutedTextColor)
                                }
                                Text(child ? field.preschoolQuestion : field.question)
                                    .font(.caption).foregroundStyle(season.cardMutedTextColor).lineLimit(3)
                            }
                            .foregroundStyle(season.cardPrimaryTextColor)
                            .frame(maxWidth: .infinity, minHeight: 118, alignment: .leading).padding(14)
                            .background(season.contentCardBackgroundColor.opacity(0.94)).clipShape(RoundedRectangle(cornerRadius: 18))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }.padding()
        }
        .screenBackground().navigationTitle(child ? "かんがえの ちず" : "考えの地図").navigationBarTitleDisplayMode(.inline)
    }
    
    private var displayedFields: [PhilosophyField] { child ? Array(fields.prefix(6)) : fields }
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

private struct PhilosophyFieldThemesView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let field: PhilosophyField
    
    private var themes: [PhilosophyTheme] {
        SampleData.themes.filter {
            $0.ageMode == appSettings.ageMode && $0.philosophyFields.contains(field.name)
        }
    }
    
    var body: some View {
        List {
            Section {
                ForEach(themes) { theme in
                    NavigationLink { OpinionInputView(theme: theme) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(theme.title).font(.headline).foregroundStyle(season.cardPrimaryTextColor)
                            Text(theme.shortDescription).font(.caption).foregroundStyle(season.cardMutedTextColor).lineLimit(2)
                        }
                        .padding(.vertical, 5)
                    }
                    .listRowBackground(season.contentCardBackgroundColor.opacity(0.96))
                }
            } header: {
                Text(child ? "この といで かんがえる" : "この問いで考える")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .navigationTitle(child ? field.preschoolName : PhilosophyFieldStyle.friendlyName(for: field.name))
        .navigationBarTitleDisplayMode(.inline)
        .screenBackground()
        .overlay {
            if themes.isEmpty {
                ContentUnavailableView(
                    child ? "つながる といは まだ ないよ" : "考えられる問いはまだありません",
                    systemImage: field.icon
                )
            }
        }
    }
    
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

struct PhilosophyTermDictionaryView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                SimpleHeaderView(
                    title: child ? "ことばの じてん" : "ことばをひらく",
                    subtitle: child ? "ことばを ひらいて みてみよう" : "難しそうな言葉も、一つずつ開いてみよう"
                )
                ForEach(displayedTerms) { term in
                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 12) {
                            termLine(child ? "どんな いみ？" : "やさしい説明", child ? term.preschoolExplanation : term.explanation, "lightbulb.fill")
                            termLine(child ? "たとえば？" : "例", child ? term.preschoolExample : term.example, "bubble.left.fill")
                            if let theme = relatedTheme(for: term) {
                                NavigationLink { OpinionInputView(theme: theme) } label: {
                                    HStack(alignment: .top, spacing: 8) {
                                        Image(systemName: "arrow.right.circle.fill")
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(child ? "この といで かんがえる" : "この問いで考える")
                                                .font(.caption.bold())
                                            Text(child ? term.preschoolQuestion : term.relatedQuestion)
                                                .font(.subheadline.bold())
                                                .lineLimit(nil)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .foregroundStyle(season.cardAccessoryColor)
                                .buttonStyle(.bordered)
                                .tint(season.cardAccessoryColor)
                            } else {
                                VStack(alignment: .leading, spacing: 4) {
                                    Label(child ? "この といで かんがえる" : "この問いで考える", systemImage: "questionmark.bubble.fill")
                                        .font(.caption.bold())
                                    Text(child ? term.preschoolQuestion : term.relatedQuestion)
                                        .font(.subheadline.bold())
                                        .lineLimit(nil)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .foregroundStyle(season.cardAccessoryColor)
                            }
                        }.padding(.top, 12)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: term.icon).foregroundStyle(season.learningAccentColor(at: 2))
                                .frame(width: 38, height: 38)
                                .background(season.learningAccentColor(at: 2).opacity(0.14))
                                .clipShape(Circle())
                            Text(term.displayTitleWithFurigana)
                                .font(.headline)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .foregroundStyle(season.cardPrimaryTextColor)
                    .padding()
                    .background(season.contentCardBackgroundColor.opacity(0.96))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }
            }.padding()
        }
        .screenBackground().navigationTitle(child ? "ことばの じてん" : "ことばをひらく").navigationBarTitleDisplayMode(.inline)
    }
    
    private func relatedTheme(for term: PhilosophyTerm) -> PhilosophyTheme? {
        let candidates = SampleData.themes.filter { $0.ageMode == appSettings.ageMode }
        return candidates.first { $0.title.contains(term.themeKeyword) || $0.category.contains(term.themeKeyword) }
    }
    private func termLine(_ title: String, _ text: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon).font(.caption.bold()).foregroundStyle(season.cardAccessoryColor)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(season.cardBodyTextColor)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
    private var displayedTerms: [PhilosophyTerm] { child ? Array(terms.prefix(6)) : terms }
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

struct ThinkingMethodCardsView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                SimpleHeaderView(
                    title: child ? "かんがえる カード" : "考える技カード",
                    subtitle: child ? "こまったら 1まい つかってみよう" : "考えが止まったら、一枚使ってみよう"
                )
                ForEach(Array(displayedMethods.enumerated()), id: \.element.id) { index, method in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: method.icon).font(.title2).foregroundStyle(season.learningAccentColor(at: index + 3))
                            Text(child ? method.preschoolPrompt : method.prompt).font(.title3.bold())
                            Spacer(); Text("#\(index + 1)").font(.caption.bold()).foregroundStyle(season.cardMutedTextColor)
                        }
                        Divider()
                        methodLine(child ? "いつ つかう？" : "使う場面", child ? method.preschoolSituation : method.situation)
                        methodLine(child ? "たとえば？" : "例", child ? method.preschoolExample : method.example)
                    }
                    .foregroundStyle(season.cardPrimaryTextColor)
                    .padding(17)
                    .background(methodCardBackground(index: index))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }.padding()
        }
        .screenBackground().navigationTitle(child ? "かんがえる カード" : "考える技カード").navigationBarTitleDisplayMode(.inline)
    }
    
    private func methodLine(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption.bold()).foregroundStyle(season.cardMutedTextColor)
            Text(text).font(.subheadline).foregroundStyle(season.cardBodyTextColor)
        }
    }
    private func methodCardBackground(index: Int) -> Color {
        season == .winter
        ? season.contentCardBackgroundColor.opacity(0.96)
        : season.learningAccentColor(at: index + 3).opacity(0.11)
    }
    private var displayedMethods: [ThinkingMethod] { child ? Array(methods.prefix(6)) : methods }
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

private struct PhilosophyField: Identifiable {
    let id = UUID(); let name: String; let question: String; let preschoolName: String; let preschoolQuestion: String; let icon: String; let color: Color
}

private let fields: [PhilosophyField] = [
    .init(name: "倫理学", question: "よいことって何？", preschoolName: "よいこと", preschoolQuestion: "よいことって なに？", icon: "heart.fill", color: .pink),
    .init(name: "認識論", question: "知っているって何？", preschoolName: "しること", preschoolQuestion: "しってるって なに？", icon: "eye.fill", color: .blue),
    .init(name: "存在論", question: "あるって何？", preschoolName: "あること", preschoolQuestion: "あるって なに？", icon: "circle.dotted", color: .indigo),
    .init(name: "論理学", question: "正しく考えるには？", preschoolName: "かんがえかた", preschoolQuestion: "どうして そうなる？", icon: "arrow.triangle.branch", color: .orange),
    .init(name: "美学", question: "美しいって何？", preschoolName: "きれい", preschoolQuestion: "きれいって なに？", icon: "paintpalette.fill", color: .purple),
    .init(name: "政治哲学", question: "よい社会って何？", preschoolName: "みんなの くらし", preschoolQuestion: "どうしたら なかよく くらせる？", icon: "person.3.fill", color: .green),
    .init(name: "言語哲学", question: "言葉の意味って何？", preschoolName: "ことば", preschoolQuestion: "ことばって なに？", icon: "text.bubble.fill", color: .teal),
    .init(name: "科学哲学", question: "科学はどこまで信じられる？", preschoolName: "かがく", preschoolQuestion: "どうやって たしかめる？", icon: "atom", color: .cyan),
    .init(name: "心の哲学", question: "心って何？", preschoolName: "こころ", preschoolQuestion: "こころは どこに ある？", icon: "brain.head.profile.fill", color: .mint),
    .init(name: "AI倫理", question: "AIと人間はどう関わる？", preschoolName: "AIと ひと", preschoolQuestion: "AIと どう つかう？", icon: "cpu.fill", color: .red)
]

private struct PhilosophyTerm: Identifiable {
    let id = UUID(); let term: String; let explanation: String; let example: String; let relatedQuestion: String; let themeKeyword: String; let preschoolTerm: String; let preschoolExplanation: String; let preschoolExample: String; let preschoolQuestion: String; let icon: String
    
    var furigana: String {
        switch term {
        case "無知の知": "むちのち"
        case "問答法": "もんどうほう"
        case "懐疑": "かいぎ"
        case "自由": "じゆう"
        case "正義": "せいぎ"
        case "倫理": "りんり"
        case "矛盾": "むじゅん"
        case "価値観": "かちかん"
        case "前提": "ぜんてい"
        case "多様性": "たようせい"
        case "公平": "こうへい"
        case "平等": "びょうどう"
        case "存在": "そんざい"
        case "意識": "いしき"
        case "言葉の意味": "ことばのいみ"
        default: ""
        }
    }
    
    var displayTitleWithFurigana: String {
        furigana.isEmpty ? term : "\(term)（\(furigana)）"
    }
}

private let terms: [PhilosophyTerm] = [
    .init(term: "無知の知", explanation: "自分が知らないことに気づくこと。", example: "分かったふりをせず、質問してみる。", relatedQuestion: "知っているとは何？", themeKeyword: "知って", preschoolTerm: "しらないと しる", preschoolExplanation: "しらないことに きづくこと。", preschoolExample: "わからないって いってみる。", preschoolQuestion: "しってるって なに？", icon: "questionmark.circle.fill"),
    .init(term: "問答法", explanation: "質問（しつもん）と答えを重ねて、考えを深める方法。", example: "『なぜ？』『ほかの場合は？』と聞く。", relatedQuestion: "問いはなぜ大切？", themeKeyword: "疑う", preschoolTerm: "しつもんする", preschoolExplanation: "きいて いっしょに かんがえること。", preschoolExample: "『どうして？』って きく。", preschoolQuestion: "なぜ？って きいていい？", icon: "bubble.left.and.bubble.right.fill"),
    .init(term: "懐疑", explanation: "すぐ信じず、本当にそうか確かめること。", example: "AIの答えの出どころを見る。", relatedQuestion: "疑うことは悪い？", themeKeyword: "疑う", preschoolTerm: "ほんとうかな？", preschoolExplanation: "すぐ きめずに たしかめること。", preschoolExample: "おとなにも きいてみる。", preschoolQuestion: "ほんとうかな？", icon: "magnifyingglass"),
    .init(term: "自由", explanation: "自分で選べること。選んだ結果も考える。", example: "自分で決めつつ、相手も困らせない。", relatedQuestion: "自由とは何？", themeKeyword: "自由", preschoolTerm: "じゆう", preschoolExplanation: "じぶんで えらべること。", preschoolExample: "なにをして あそぶか えらぶ。", preschoolQuestion: "じゆうって なに？", icon: "bird.fill"),
    .init(term: "正義", explanation: "人を大切にし、納得できる正しさを探すこと。", example: "少ない人の意見も聞いて決める。", relatedQuestion: "正しさとは何？", themeKeyword: "正しさ", preschoolTerm: "ただしさ", preschoolExplanation: "みんなを たいせつにする ただしさ。", preschoolExample: "ひとりの きもちも きく。", preschoolQuestion: "ただしいって なに？", icon: "scale.3d"),
    .init(term: "倫理", explanation: "どう生き、どう行動するのがよいかを考えること。", example: "本当を言うことと、相手を守ることを比べる。", relatedQuestion: "よい行動とは？", themeKeyword: "やさしさ", preschoolTerm: "よい こうどう", preschoolExplanation: "どうしたら よいか かんがえること。", preschoolExample: "こまった ひとに どうする？", preschoolQuestion: "よいことって なに？", icon: "heart.text.square.fill"),
    .init(term: "矛盾", explanation: "二つの考えが同時には成り立たないこと。", example: "『何でも自由』と『迷惑は禁止』がぶつかる。", relatedQuestion: "二つの考えがぶつかったら？", themeKeyword: "正しさ", preschoolTerm: "ぶつかる かんがえ", preschoolExplanation: "ふたつが いっしょに できないこと。", preschoolExample: "かしたい。でも つかいたい。", preschoolQuestion: "どっちも だいじ？", icon: "arrow.left.arrow.right"),
    .init(term: "価値観", explanation: "自分が大切だと思っていること。", example: "自由、安心、信頼を大切にする。", relatedQuestion: "自分は何を大切にする？", themeKeyword: "自分", preschoolTerm: "たいせつなこと", preschoolExplanation: "じぶんが だいじに したいこと。", preschoolExample: "やさしさを たいせつにする。", preschoolQuestion: "なにが たいせつ？", icon: "star.fill"),
    .init(term: "前提", explanation: "考える前から、正しいと思い込んでいる土台。", example: "『友達なら同じ意見』と思っている。", relatedQuestion: "その考えの土台は？", themeKeyword: "友達", preschoolTerm: "はじめの おもい", preschoolExplanation: "さいしょから そうだと おもうこと。", preschoolExample: "ともだちは いつも いっしょ？", preschoolQuestion: "ほんとうに そう？", icon: "square.stack.3d.up.fill"),
    .init(term: "多様性", explanation: "違う考え方や生き方が一緒にあること。", example: "同じクラスでも好きなものは違う。", relatedQuestion: "違いは大切？", themeKeyword: "違う", preschoolTerm: "いろいろ", preschoolExplanation: "みんな ちがっても いいこと。", preschoolExample: "すきな あそびが ちがう。", preschoolQuestion: "ちがっても いい？", icon: "person.3.fill"),
    .init(term: "公平", explanation: "違う状況も考えて、納得できるようにすること。", example: "必要な人には多く助けを用意する。", relatedQuestion: "公平とは何？", themeKeyword: "公平", preschoolTerm: "こうへい", preschoolExplanation: "ひつような ぶんを かんがえること。", preschoolExample: "こまった ひとを もっと たすける。", preschoolQuestion: "おなじが いい？", icon: "scale.3d"),
    .init(term: "平等", explanation: "一人ひとりを同じように大切にすること。", example: "全員に同じ機会を用意する。", relatedQuestion: "平等とは何？", themeKeyword: "平等", preschoolTerm: "びょうどう", preschoolExplanation: "みんなを おなじように だいじにすること。", preschoolExample: "みんなに じゅんばんが ある。", preschoolQuestion: "みんな おなじ？", icon: "equal.circle.fill"),
    .init(term: "存在", explanation: "何かが『ある』とはどういうことか。", example: "夢の中のものは、あると言える？", relatedQuestion: "あるって何？", themeKeyword: "知って", preschoolTerm: "あること", preschoolExplanation: "あるって どういうことかな。", preschoolExample: "ゆめの なかにも ある？", preschoolQuestion: "あるって なに？", icon: "circle.dotted"),
    .init(term: "意識", explanation: "見たり感じたり考えたりしている心の働き。", example: "痛いと感じている自分に気づく。", relatedQuestion: "心とは何？", themeKeyword: "心", preschoolTerm: "きづく こころ", preschoolExplanation: "みたり かんじたり すること。", preschoolExample: "いま うれしいって きづく。", preschoolQuestion: "こころって なに？", icon: "brain.head.profile.fill"),
    .init(term: "言葉の意味", explanation: "言葉が何を指し、どう使われるかということ。", example: "同じ『自由』でも、人によって説明が違う。", relatedQuestion: "言葉の意味は誰が決める？", themeKeyword: "知って", preschoolTerm: "ことばの いみ", preschoolExplanation: "ことばが なにを いうか。", preschoolExample: "やさしいって どんなこと？", preschoolQuestion: "ことばって なに？", icon: "text.book.closed.fill")
]

private struct ThinkingMethod: Identifiable {
    let id = UUID(); let prompt: String; let situation: String; let example: String; let preschoolPrompt: String; let preschoolSituation: String; let preschoolExample: String; let icon: String
}

private let methods: [ThinkingMethod] = [
    .init(prompt: "本当にそう？", situation: "当たり前だと思ったとき", example: "みんなが言っていても本当？", preschoolPrompt: "ほんとう？", preschoolSituation: "すぐ しんじそうな とき", preschoolExample: "みんなが いっても ほんとう？", icon: "magnifyingglass"),
    .init(prompt: "理由はある？", situation: "強く言い切る答えを見たとき", example: "その情報の根拠はどこ？", preschoolPrompt: "どうして？", preschoolSituation: "こたえを きいた とき", preschoolExample: "どうして そう おもう？", icon: "doc.text.magnifyingglass"),
    .init(prompt: "反対だったら？", situation: "一つの立場だけで考えているとき", example: "自分が反対側ならどう感じる？", preschoolPrompt: "はんたいなら？", preschoolSituation: "ひとつだけ みている とき", preschoolExample: "ぎゃくなら どう？", icon: "arrow.left.arrow.right"),
    .init(prompt: "誰が困る？", situation: "ルールや行動の影響を考えるとき", example: "この決まりで困る人はいない？", preschoolPrompt: "だれが こまる？", preschoolSituation: "きまりを かんがえる とき", preschoolExample: "こまる ひとは いる？", icon: "person.fill.questionmark"),
    .init(prompt: "誰が助かる？", situation: "よいところを探したいとき", example: "この仕組みで安心できるのは誰？", preschoolPrompt: "だれが うれしい？", preschoolSituation: "よい ところを みる とき", preschoolExample: "だれが たすかる？", icon: "hands.sparkles.fill"),
    .init(prompt: "言葉の意味は？", situation: "同じ言葉ですれ違ったとき", example: "あなたの言う『自由』って何？", preschoolPrompt: "どんな いみ？", preschoolSituation: "ことばが わからない とき", preschoolExample: "じゆうって なに？", icon: "text.bubble.fill"),
    .init(prompt: "例外はある？", situation: "『いつも』『絶対』と聞いたとき", example: "約束を守らなくてよい場合はある？", preschoolPrompt: "ちがう ときも ある？", preschoolSituation: "いつもって きいた とき", preschoolExample: "できない ときも ある？", icon: "exclamationmark.triangle.fill"),
    .init(prompt: "みんながそう言っても？", situation: "多数意見に流されそうなとき", example: "人数が多いだけで正しい？", preschoolPrompt: "みんなが いっても？", preschoolSituation: "みんなと おなじに するとき", preschoolExample: "じぶんは どう おもう？", icon: "person.3.fill"),
    .init(prompt: "AIが言っていても？", situation: "AIの答えを使うとき", example: "理由や情報源を確かめた？", preschoolPrompt: "AIが いっても？", preschoolSituation: "AIを つかう とき", preschoolExample: "おとなとも たしかめた？", icon: "cpu.fill"),
    .init(prompt: "10年後も同じ？", situation: "長い目で考えたいとき", example: "今の人気は10年後も大切？", preschoolPrompt: "あとでも おなじ？", preschoolSituation: "さきの ことを かんがえる とき", preschoolExample: "おおきくなっても おなじ？", icon: "clock.arrow.circlepath")
]
