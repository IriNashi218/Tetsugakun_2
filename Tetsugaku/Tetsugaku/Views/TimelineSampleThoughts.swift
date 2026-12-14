import Foundation

//投稿分類
enum TimelineViewpointType: String {
    case supportive
    case critical
    case balanced
    case depthFocused
    case question
    
    static func infer(from text: String) -> Self {
        if text.contains("？") || text.contains("?") || text.contains("かな") { return .question }
        if ["両方", "どちらも", "一方", "だけで決め", "バランス"].contains(where: text.contains) { return .balanced }
        if ["深く", "本質", "自分にとって", "一人に"].contains(where: text.contains) { return .depthFocused }
        if ["違う", "信じない", "危ない", "悪い", "反対"].contains(where: text.contains) { return .critical }
        return .supportive
    }
    
    func isNear(_ other: Self) -> Bool {
        self == other || Set([self, other]) == Set([.balanced, .depthFocused])
    }
}

struct TimelineSampleThought: Identifiable {
    let id: String
    let themeTitle: String
    let bodyText: String
    let viewpointType: TimelineViewpointType
    let viewpointLabel: String
    let rootKeywords: [String]
    let philosophyFields: [String]
    let displayReason: String
}

struct TimelinePhilosopherView: Identifiable {
    let id: String
    let name: String
    let text: String
    let iconName: String
    
    var imageName: String? {
        SampleData.philosophers.first(where: { $0.name == name })?.imageName
    }
}

//広場サンプル管理
enum TimelineSampleThoughts {
    static func thoughts(for theme: PhilosophyTheme, child: Bool) -> [TimelineSampleThought] {
        if theme.title.contains("SNS") || theme.title.contains("人気") {
            return [
                sample("popular", theme, child, "にんきも たいせつ", "人気も価値の一つ", "たくさんの ひとが いいと おもうことも、たいせつだと おもう。", "たくさんの人がいいと思ったなら、それも価値の一つだと思う。", .supportive, child ? ["みんな"] : ["共感"], ["倫理学"], child ? "みんなから みる" : "多くの人の評価から見る"),
                sample("notPopularity", theme, child, "にんきだけじゃない", "人気だけでは決めない", "にんきは めだつこと。ほんとうの よさとは ちがうことも ある。", "人気は目立っているだけで、本当の価値とは違うこともあると思う。", .critical, child ? ["ほんとう"] : ["本質"], ["認識論"], child ? "ほんとうかな？から みる" : "数字を疑う見方"),
                sample("balance", theme, child, "どちらも みる", "人気も見るが、それだけにしない", "にんきも ひとつの よさ。でも、それだけで きめるのは こわい。", "人気も価値の一つだけど、それだけで決めるのは危ない。", .balanced, child ? ["バランス"] : ["公平"], ["倫理学", "メディア哲学"], child ? "りょうほうから みる" : "二つの面を比べる"),
                sample("depth", theme, child, "ひとりに とどく", "数字より深さを見る", "ひとりに たいせつに とどくなら、にんきが なくても いいと おもう。", "誰か一人に深く届くなら、人気がなくても価値はあると思う。", .depthFocused, child ? ["たいせつ"] : ["信頼"], ["実存哲学"], child ? "ひとりの きもちから みる" : "一人への深い影響から見る")
            ]
        }
        
        let choices = Array(theme.intuitionChoices.filter { !$0.contains("わからない") }.prefix(3))
        let bodies = choices.isEmpty ? [theme.openingHook, theme.shakeQuestion, theme.finalQuestion] : choices
        let labels = child ? ["ひとつめの みかた", "べつの みかた", "りょうほうを みる"] : ["まず大切にする見方", "別の面から見る", "両方を比べる見方"]
        let roots = child ? [["じぶん"], ["あいて"], ["バランス"]] : [["自由"], ["思いやり"], ["公平"]]
        let fields = theme.philosophyFields.isEmpty ? ["哲学"] : theme.philosophyFields
        let types: [TimelineViewpointType] = [.supportive, .critical, .balanced]
        return bodies.enumerated().map { index, body in
            TimelineSampleThought(
                id: "\(theme.id)-\(index)", themeTitle: theme.title, bodyText: body,
                viewpointType: types[index % types.count], viewpointLabel: labels[index % labels.count],
                rootKeywords: roots[index % roots.count], philosophyFields: [fields[index % fields.count]],
                displayReason: child ? "ちがう ところから みる" : "違う立場から見る"
            )
        }
    }
    
    static func philosopherViews(for theme: PhilosophyTheme, child: Bool) -> [TimelinePhilosopherView] {
        if child {
            if theme.title.contains("友達") || theme.title.contains("やさし") || theme.title.contains("ルール") || theme.title.contains("約束") {
                return [
                    .init(id: "rousseau", name: "ルソー", text: "じぶんの きもちと、みんなの おやくそくを いっしょに かんがえよう。", iconName: "person.3.fill"),
                    .init(id: "kant", name: "カント", text: "じぶんも あいても、たいせつに してみよう。", iconName: "person.crop.circle.badge.checkmark"),
                    .init(id: "socrates", name: "ソクラテス", text: "『どうして？』と もういちど きいてみよう。", iconName: "questionmark.bubble.fill")
                ]
            }
            return [
                .init(id: "socrates", name: "ソクラテス", text: "『ほんとうかな？』と きいてみよう。", iconName: "questionmark.bubble.fill"),
                .init(id: "epicurus", name: "エピクロス", text: "こころが おだやかに なるものを みつけよう。", iconName: "leaf.fill"),
                .init(id: "aristotle", name: "アリストテレス", text: "よく みて、ちょうどいい ところを さがそう。", iconName: "scale.3d")
            ]
        }
        if theme.title.contains("AI") || theme.title.contains("SNS") || theme.title.contains("情報") || theme.title.contains("信じ") {
            return [
                .init(id: "socrates", name: "ソクラテス", text: "まず「本当にそう？」と問い直してみよう。", iconName: "questionmark.bubble.fill"),
                .init(id: "descartes", name: "デカルト", text: "数字や思い込みをそのまま信じず、確かな理由を見てみよう。", iconName: "magnifyingglass"),
                .init(id: "kant", name: "カント", text: "便利さだけでなく、人を大切にする使い方か考えてみよう。", iconName: "person.crop.circle.badge.checkmark")
            ]
        }
        if theme.title.contains("自由") || theme.title.contains("自分らし") || theme.title.contains("未来") || theme.title.contains("失敗") {
            return [
                .init(id: "nietzsche", name: "ニーチェ", text: "周りに流されず、自分で価値を作れるか考えてみよう。", iconName: "sparkles"),
                .init(id: "rousseau", name: "ルソー", text: "自分の自由と、みんなで生きるための約束を一緒に考えよう。", iconName: "person.3.fill"),
                .init(id: "socrates", name: "ソクラテス", text: "自分が大切にしたいことを、問い直してみよう。", iconName: "questionmark.bubble.fill")
            ]
        }
        if theme.title.contains("友達") || theme.title.contains("やさし") || theme.title.contains("ルール") || theme.title.contains("約束") || theme.title.contains("正し") {
            return [
                .init(id: "kant", name: "カント", text: "相手を便利な手段ではなく、大切な一人として考えてみよう。", iconName: "person.crop.circle.badge.checkmark"),
                .init(id: "voltaire", name: "ヴォルテール", text: "違う意見にも耳を傾け、言葉を交わせる関係を考えよう。", iconName: "text.bubble.fill"),
                .init(id: "socrates", name: "ソクラテス", text: "みんなが正しいと言っても、理由を問い直してみよう。", iconName: "questionmark.bubble.fill")
            ]
        }
        return [
            .init(id: "socrates", name: "ソクラテス", text: "まず「本当にそう？」と問い直してみよう。", iconName: "questionmark.bubble.fill"),
            .init(id: "descartes", name: "デカルト", text: "数字や印象をそのまま信じず、確かな理由を見よう。", iconName: "magnifyingglass"),
            .init(id: "plato", name: "プラトン", text: "目に見えていることの奥に、別の意味がないか考えてみよう。", iconName: "eye.fill")
        ]
    }
    
    private static func sample(
        _ id: String, _ theme: PhilosophyTheme, _ child: Bool,
        _ childLabel: String, _ label: String, _ childBody: String, _ body: String,
        _ type: TimelineViewpointType, _ roots: [String], _ fields: [String], _ reason: String
    ) -> TimelineSampleThought {
        .init(id: id, themeTitle: theme.title, bodyText: child ? childBody : body, viewpointType: type,
              viewpointLabel: child ? childLabel : label, rootKeywords: roots,
              philosophyFields: fields, displayReason: reason)
    }
}
