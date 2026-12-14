import Foundation

//クイズ
struct QuizLesson: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let shortIntro: String
    let goals: [String]
    let introductionText: String
    let learningCards: [String]
    let questions: [PhilosophyQuiz]
    let ageModes: [AgeMode]
    let iconName: String
}

//クイズレッスン管理場所
enum QuizLessonCatalog {
    static func lessons(for ageMode: AgeMode) -> [QuizLesson] {
        (ageMode == .preschool ? preschoolLessons : standardLessons)
            .filter { $0.ageModes.contains(ageMode) } + additionalPhilosopherLessons(for: ageMode)
    }
    
    private static let standardModes: [AgeMode] = [.elementary, .juniorHigh, .adult]
    
    //通常モードクイズレッスン一覧
    static let standardLessons: [QuizLesson] = [
        lesson("first", "はじめての哲学", "問いから考えてみよう", "「ほんとうかな？」から始めよう", ["すぐ決めつけない", "理由を見つける", "自分の考えを持つ"], "哲学は、正解を覚えるだけではありません。問いを大切にする学びです。", ["「なぜ？」と考える", "すぐに決めつけない", "自分の理由を持つ"], 0..<5, "questionmark.bubble.fill"),
        lesson("ai", "AIを疑う力", "「本当かな？」と考える", "正しそうな答えを、よく見てみよう", ["決めつけを見つける", "理由があるか見る", "他の見方も考える"], "AIやSNSの情報は、正しそうに見えても確かめることが大切です。", ["まず自分で考える", "理由と出どころを見る", "違う見方も探す"], 10..<15, "checkmark.shield.fill"),
        lesson("friends", "友達とやさしさ", "人との関係を考える", "人との関係を考えてみよう", ["相手の気持ちを見る", "本音とやさしさを考える", "自分ならどうするか考える"], "相手を大切にする方法は、一つだけではありません。", ["違いを聞く", "相手の気持ちを想像する", "断るやさしさもある"], 20..<25, "person.2.fill"),
        lesson("freedom", "自由とルール", "自分で選ぶことを考える", "自由とルールの関係を考えよう", ["自由の意味を考える", "ルールの役割を見る", "自分と相手の自由を考える"], "自由、責任、ルールは互いにつながっています。", ["自分で選ぶ", "選んだ結果を考える", "ルールの目的を見る"], 15..<20, "signpost.right.and.left.fill"),
        lesson("society", "正しさと社会", "人数や公平を考える", "みんなの正しさを考えよう", ["多数決を疑う", "公平と平等を比べる", "違う意見を見る"], "みんなの正しさがぶつかるとき、理由を比べてみましょう。", ["人数だけで決めない", "少ない意見も聞く", "公平の理由を考える"], 25..<30, "person.3.fill"),
        lesson("philosophers", "哲学者に会う", "昔の問いを今につなげる", "昔の人の問いに出会おう", ["哲学者を知る", "今に役立つ考えを見る", "自分の生活とつなげる"], "哲学者は、日常の当たり前を問い直してきました。", ["疑うことから始める", "人を大切にする", "自分の価値を考える"], 5..<10, "person.crop.circle.badge.questionmark")
    ]
    
    //小さい子用クイズレッスン一覧
    static let preschoolLessons: [QuizLesson] = [
        QuizLesson(id: "little_friends", title: "ともだちと やさしさ", subtitle: "いっしょに かんがえよう", shortIntro: "ともだちの きもちを みてみよう", goals: ["おはなしを きく", "きもちを みる", "じぶんで かんがえる"], introductionText: "ともだちの きもちは、じぶんと ちがうことも あるよ。", learningCards: ["おはなしを きく", "ちがっても だいじょうぶ", "いやと いっても いい"], questions: [
            q("ともだち", "ともだちと なかなおりしたい。どうする？", ["きもちを はなしあう", "もう はなさない", "あいての はなしを きかない"], "けんかしても、おはなしして なかなおりできるよ。", "ちがう きもちも きいてみよう。"),
            q("やさしさ", "やさしいのは どれ？", ["こまっている ひとに きく", "なんでも きめてあげる", "いやでも ぜんぶ する"], "やさしさは、あいての きもちを きくことから はじまるよ。", "『どうしたの？』と きいてみよう。"),
            q("ありがとう", "ありがとうは、いつ いう？", ["たすけてもらった とき", "おこっている ときだけ", "だれも いない ときだけ"], "たすけてもらったら、ありがとうと きもちを つたえられるよ。", "たすけてくれた ひとに つたえよう。")
        ], ageModes: [.preschool], iconName: "heart.fill"),
        QuizLesson(id: "little_truth", title: "ほんとうと うそ", subtitle: "ほんとうかな？", shortIntro: "「ほんとうかな？」って みてみよう", goals: ["きめつけない", "りゆうを みる", "じぶんで かんがえる"], introductionText: "きいた ことが ほんとうか、ゆっくり かんがえてみよう。", learningCards: ["すぐ きめない", "どうして？と きく", "おとなと たしかめる"], questions: [
            q("ほんとう", "ほんとうか わからない とき、どうする？", ["おとなと たしかめる", "きいたまま しんじる", "おおきな こえなら しんじる"], "ほんとうか わからない ときは、おとなと いっしょに たしかめよう。", "わからない ときは たしかめよう。"),
            q("うそ", "うそを ついて こまったら、どうする？", ["おとなに ほんとうの ことを はなす", "うそを つづける", "ほかの ひとの せいにする"], "ほんとうの ことを はなして、どうしたら よいか いっしょに かんがえよう。", "こまったら おとなに はなそう。"),
            q("ルール", "へんな きまりが あったら？", ["どうしてか きく", "すぐ やぶる", "なにも きかない"], "きまりには りゆうが あるよ。へんだと おもったら きいてみよう。", "『どうして？』と きいてみよう。")
        ], ageModes: [.preschool], iconName: "magnifyingglass")
    ]
    
    private static func lesson(_ id: String, _ title: String, _ subtitle: String, _ shortIntro: String, _ goals: [String], _ intro: String, _ cards: [String], _ range: Range<Int>, _ icon: String) -> QuizLesson {
        QuizLesson(id: id, title: title, subtitle: subtitle, shortIntro: shortIntro, goals: goals, introductionText: intro, learningCards: cards, questions: Array(SampleData.quizzes[range]), ageModes: standardModes, iconName: icon)
    }
    
    private static func q(_ topic: String, _ question: String, _ choices: [String], _ explanation: String, _ takeaway: String) -> PhilosophyQuiz {
        PhilosophyQuiz(philosopher: topic, question: question, choices: choices, correctIndex: 0, explanation: explanation, customTakeaway: takeaway)
    }
    private struct AdditionalPhilosopherQuestion {
        let name: String
        let question: String
        let elementaryQuestion: String
        let choices: [String]
        let explanation: String
        let preschoolQuestion: String
        let preschoolChoices: [String]
        let preschoolExplanation: String
        var preschoolOnly = false
    }

    private static func additionalPhilosopherLessons(for ageMode: AgeMode) -> [QuizLesson] {
        let child = ageMode == .preschool
        let questions = additionalPhilosopherQuestions.filter { child || !$0.preschoolOnly }.map { item in
            PhilosophyQuiz(
                philosopher: item.name,
                question: child ? item.preschoolQuestion : ageMode == .elementary ? item.elementaryQuestion : item.question,
                choices: child ? item.preschoolChoices : item.choices,
                correctIndex: 0,
                explanation: child ? item.preschoolExplanation : item.explanation,
                customTakeaway: child ? "このひとの おはなしも みてみよう。" : "気になった考えを、自分の生活と比べてみよう。"
            )
        }
        return stride(from: 0, to: questions.count, by: 5).map { start in
            let number = start / 5 + 1
            return QuizLesson(
                id: "additional_philosophers_\(ageMode.rawValue)_\(number)",
                title: child ? "かんがえた ひと \(number)" : "もっと哲学者に会う \(number)",
                subtitle: child ? "どんな ひとかな？" : "人物の特徴を確かめよう",
                shortIntro: child ? "どんなことを かんがえたのかな？" : "紹介で出会った考えを、クイズで確かめよう",
                goals: child ? ["おはなしを おもいだす"] : ["人物と考えをつなげる"],
                introductionText: child ? "かんがえた ひとを クイズで みてみよう。" : "哲学者の紹介を思い出しながら考えてみましょう。",
                learningCards: [],
                questions: Array(questions[start..<min(start + 5, questions.count)]),
                ageModes: [ageMode],
                iconName: "person.crop.circle.badge.questionmark"
            )
        }
    }

    private static let additionalPhilosopherQuestions: [AdditionalPhilosopherQuestion] = [
        .init(name: "ベーコン", question: "ベーコンが思い込みを確かめるために大切にしたことは？", elementaryQuestion: "ベーコンは、どうやって本当か確かめようとした？", choices: ["実際に観察したり試したりする", "頭の中だけで決める", "うわさをそのまま信じる"], explanation: "ベーコンは、観察や実験を通して知識を積み上げようとしました。思い込みだけで決めない姿勢を大切にしました。", preschoolQuestion: "ベーコンは、どう たしかめた？", preschoolChoices: ["みて、ためす", "うわさだけで きめる", "みないで きめる"], preschoolExplanation: "ベーコンは、みたり ためしたりして、ほんとうか たしかめようとしたよ。"),
        .init(name: "ベンサム", question: "ベンサムが行動やルールを考えるときのものさしにしたのは？", elementaryQuestion: "ベンサムは、だれの幸せを考えた？", choices: ["社会全体の幸せ", "自分一人の人気だけ", "強い人だけの得"], explanation: "ベンサムは、一人だけでなく、より多くの人が幸せになる行動やルールを考えました。", preschoolQuestion: "ベンサムは、だれの しあわせを かんがえた？", preschoolChoices: ["みんなの しあわせ", "じぶんだけの しあわせ", "つよいひとだけの しあわせ"], preschoolExplanation: "ベンサムは、ひとりだけでなく、みんなの しあわせを かんがえたよ。"),
        .init(name: "ハーバーマス", question: "ハーバーマスが話し合いで大切にしたのは？", elementaryQuestion: "ハーバーマスは、どんな話し合いを大切にした？", choices: ["理由を聞き合い、理解に近づくこと", "相手を言い負かすことだけ", "理由を聞かずに勝敗を決めること"], explanation: "ハーバーマスは、勝ち負けよりも、理由を出し合って分かり合うことを大切にしました。", preschoolQuestion: "ハーバーマスは、どう おはなししたい？", preschoolChoices: ["りゆうを ききあう", "かつことだけ かんがえる", "あいての はなしを きかない"], preschoolExplanation: "ハーバーマスは、りゆうを ききあって、わかりあうことを だいじにしたよ。"),
        .init(name: "ハイデガー", question: "ハイデガーが日常を見つめ直して考えた問いは？", elementaryQuestion: "ハイデガーは、どんなことを考えた？", choices: ["存在するとはどういうことか", "音楽の数の決まりは何か", "法律を人前でどう説明するか"], explanation: "ハイデガーは、当たり前に生きている自分を見つめ直し、存在することや生き方を問いかけました。", preschoolQuestion: "ハイデガーが かんがえた といは？", preschoolChoices: ["いきているって なに？", "かずと おんがくの つながりは？", "おやくそくを どう つたえる？"], preschoolExplanation: "ハイデガーは、「いきているって なに？」と じぶんを みつめたよ。"),
        .init(name: "キケロ", question: "キケロが哲学のほかに活動した分野は？", elementaryQuestion: "キケロは、ほかにどんな仕事をした？", choices: ["政治や、人前で考えを伝える弁論", "数字と音楽の関係だけを調べる研究", "海の生き物だけを調べる研究"], explanation: "キケロは政治家や弁論家としても活動し、考えることと人へ伝えることを大切にしました。", preschoolQuestion: "キケロは、ひとの まえで なにをした？", preschoolChoices: ["かんがえを はなした", "ちょうに なった", "かずだけを ならべた"], preschoolExplanation: "キケロは、ひとの まえで はなし、かんがえを つたえた ひとだよ。"),
        .init(name: "ウィリアム・ジェームズ", question: "ジェームズは、心をどのようなものと考えた？", elementaryQuestion: "ジェームズは、心をどんなものと考えた？", choices: ["流れ続けるもの", "止まった写真のようなもの", "一つの点数だけで決まるもの"], explanation: "ジェームズは心理学にも影響を与え、心を流れ続けるものとして考えました。「意識の流れ」という考え方でも知られています。", preschoolQuestion: "ジェームズの かんがえでは、こころは？", preschoolChoices: ["ながれつづける", "しゃしんのように とまっている", "てんすうだけで きまる"], preschoolExplanation: "ジェームズは、こころを とまった しゃしんではなく、ながれつづけるものと かんがえたよ。"),
        .init(name: "フーコー", question: "フーコーが「普通」について注目したことは？", elementaryQuestion: "フーコーは、「普通」のどこに注目した？", choices: ["誰が、どう作ってきた基準なのか", "普通なら理由を考えなくてよいこと", "人気があれば必ず正しいこと"], explanation: "フーコーは、学校や病院などで普通や正しいとされることが、どのように作られてきたかを調べました。", preschoolQuestion: "フーコーは、「ふつう」の なにを かんがえた？", preschoolChoices: ["だれが きめたのか", "いつも ただしいこと", "かんがえなくて よいこと"], preschoolExplanation: "フーコーは、「ふつう」って だれが きめたのかを かんがえたよ。"),
        .init(name: "ヘーゲル", question: "ヘーゲルは、違う考えがぶつかることをどう捉えた？", elementaryQuestion: "ヘーゲルは、考えがぶつかると何につながると考えた？", choices: ["新しい考えが生まれるきっかけ", "相手の考えを消せばよい場面", "考えることをやめる合図"], explanation: "ヘーゲルは、違う考えのぶつかり合いを、ただの対立で終わらせず、新しい見方へ進むきっかけと捉えました。", preschoolQuestion: "ヘーゲルは、ちがう かんがえから なにが うまれると おもった？", preschoolChoices: ["あたらしい みかた", "いつも おなじ こたえだけ", "かんがえなくて よい りゆう"], preschoolExplanation: "ヘーゲルは、ちがう かんがえから あたらしい みかたが うまれると かんがえたよ。"),
        .init(name: "ピタゴラス", question: "ピタゴラスが音楽や世界と結びつけて考えたのは？", elementaryQuestion: "ピタゴラスは、音楽や世界と何のつながりを考えた？", choices: ["数字", "法律", "言葉の自由"], explanation: "紹介では、ピタゴラスは数字と音楽や世界の関係を考えた人として登場します。本人については後世の伝説も多く伝わっています。", preschoolQuestion: "ピタゴラスは、なにと おんがくの つながりを かんがえた？", preschoolChoices: ["かず", "おやくそく", "うわさ"], preschoolExplanation: "ピタゴラスは、かずと おんがくや せかいの つながりを かんがえたよ。"),
        .init(name: "プロタゴラス", question: "プロタゴラスが同じものを見る人について注目したのは？", elementaryQuestion: "プロタゴラスは、人の見方についてどう考えた？", choices: ["人によって感じ方や判断が違うことがある", "誰でも必ず同じ判断になる", "声が大きい人の見方が必ず正しい"], explanation: "プロタゴラスは、同じものでも人によって感じ方や判断が違うことに注目しました。", preschoolQuestion: "プロタゴラスの かんがえでは、おなじものの みえかたは？", preschoolChoices: ["ひとによって ちがうことが ある", "だれでも いつも おなじ", "こえの おおきさで きまる"], preschoolExplanation: "プロタゴラスは、おなじものでも、ひとによって みえかたが ちがうことに きづいたよ。"),
        .init(name: "西田幾多郎", question: "西田幾多郎が「純粋経験」で大切にしたことは？", elementaryQuestion: "西田幾多郎が大切にした、そのままの経験はどれ？", choices: ["言葉にする前に見たり聞いたりする経験", "何でも先に点数で評価すること", "画面の情報だけで世界を決めること"], explanation: "西田は、自分と世界を分けて考える前の、見たり聞いたりしたそのままの経験を大切にしました。", preschoolQuestion: "にしだが だいじにしたのは？", preschoolChoices: ["ことばにする まえの、みた・きいた", "てんすうだけで きめること", "がめんだけを しんじること"], preschoolExplanation: "にしだは、ことばで かんがえる まえの、みた・きいたを だいじにしたよ。"),
        .init(name: "孔子", question: "孔子が学ぶこととともに大切にしたのは？", elementaryQuestion: "孔子は、教わったあとに何をすることも大切にした？", choices: ["自分でも考え、行動につなげること", "覚えるだけで終わること", "教わることをすべてやめること"], explanation: "孔子は、学ぶことと自分で考えることの両方を大切にし、毎日の行動へつなげようとしました。", preschoolQuestion: "こうしが だいじにしたのは？", preschoolChoices: ["まなんで、じぶんでも かんがえる", "おぼえるだけで おわる", "もう おそわらない"], preschoolExplanation: "こうしは、おしえてもらったら、じぶんでも かんがえることを だいじにしたよ。"),
        .init(name: "荘子", question: "荘子の代表的な話「胡蝶の夢」に登場するのは？", elementaryQuestion: "荘子の有名な夢の話に出てくるのは？", choices: ["蝶になる夢", "時計代わりにされた散歩", "図書館で資料を読む毎日"], explanation: "荘子には、自分が蝶の夢を見たのか、蝶が自分の夢を見ているのかと考える「胡蝶の夢」という話が伝わっています。", preschoolQuestion: "そうしの ゆめに でてきたのは？", preschoolChoices: ["ちょう", "とけい", "としょかん"], preschoolExplanation: "そうしには、ちょうに なる ゆめの おはなしが つたわっているよ。"),
        .init(name: "荀子", question: "荀子は、人がよりよく変わるために何を重視した？", elementaryQuestion: "荀子は、人はどうすれば変われると考えた？", choices: ["学びや習慣を積み重ねること", "生まれつきだけですべて決まること", "学ぶことをすぐやめること"], explanation: "荀子は、生まれつきだけに任せず、学びや習慣を積み重ねることで人は変われると考えました。", preschoolQuestion: "じゅんしは、どうすれば かわれると かんがえた？", preschoolChoices: ["まなんで つづける", "なにもしない", "すぐに やめる"], preschoolExplanation: "じゅんしは、まなんで つづけると、すこしずつ かわれると かんがえたよ。"),
        .init(name: "サルトル", question: "サルトルは、自分自身がどう形作られると考えた？", elementaryQuestion: "サルトルは、何の積み重ねで自分を作ると考えた？", choices: ["自分の選択や行動", "最初から決められた形だけ", "他人の評価だけ"], explanation: "サルトルは、最初から自分の形が決まっているのではなく、選択や行動によって自分を作ると考えました。", preschoolQuestion: "サルトルは、なにで じぶんを つくると かんがえた？", preschoolChoices: ["じぶんの えらびかたや こうどう", "さいしょに きまった かたちだけ", "ほかのひとの こえだけ"], preschoolExplanation: "サルトルは、じぶんで えらんだことや こうどうで、じぶんに なっていくと かんがえたよ。"),
        .init(name: "エピクロス", question: "エピクロスが幸せとして大切にした時間は？", elementaryQuestion: "エピクロスが大切にした幸せはどれ？", choices: ["友人と安心して過ごす時間", "欲しいものを増やし続ける時間", "刺激の多さだけを追う時間"], explanation: "エピクロスは、ぜいたくよりも心の穏やかさや友人との時間を大切にしました。", preschoolQuestion: "エピクロスが だいじにしたのは？", preschoolChoices: ["ともだちと あんしんして すごす", "ほしいものを ふやしつづける", "わくわくの おおさだけを えらぶ"], preschoolExplanation: "エピクロスは、ともだちと あんしんして すごすことを だいじにしたよ。"),
        .init(name: "ルソー", question: "ルソーが自由と一緒に考えたものは？", elementaryQuestion: "ルソーは、自由と何を一緒に考えた？", choices: ["みんなで暮らすための約束", "一人だけ好きにする方法", "相手の自由をなくす方法"], explanation: "ルソーは、一人ひとりの自由を大切にしながら、みんなで暮らすためのルールを考えました。", preschoolQuestion: "ルソーは、じゆうと なにを いっしょに かんがえた？", preschoolChoices: ["みんなの おやくそく", "じぶんだけの かって", "あいての じゆうを なくすこと"], preschoolExplanation: "ルソーは、みんなが じゆうに くらすための おやくそくも かんがえたよ。"),
        .init(name: "マルクス", question: "マルクスが働く人の暮らしと結びつけて調べたのは？", elementaryQuestion: "マルクスは、働く人と何の関係を調べた？", choices: ["社会の仕組み", "夢の中の蝶", "数と音楽の関係"], explanation: "マルクスは、個人の頑張りだけでなく、働く人の暮らしと社会の仕組みの関係を調べました。", preschoolQuestion: "マルクスが しらべたのは？", preschoolChoices: ["はたらくひとと くらしの しくみ", "ゆめに でてくる ちょう", "かずと おんがくの つながり"], preschoolExplanation: "マルクスは、はたらくひとが どう くらしているか、しくみとの つながりを しらべたよ。"),
        .init(name: "ヴォルテール", question: "ヴォルテールが異なる意見について大切にしたことは？", elementaryQuestion: "ヴォルテールは、違う意見をどうしたいと考えた？", choices: ["違う意見も話せる自由を守る", "違う意見を話すこと自体を禁止する", "強い人の意見だけを認める"], explanation: "ヴォルテールは、異なる意見を語る自由を大切にし、不公平や思い込みを文章で問い直しました。", preschoolQuestion: "ヴォルテールが だいじにしたのは？", preschoolChoices: ["ちがう かんがえも はなせること", "ちがう かんがえは はなさせないこと", "つよいひとの はなしだけ きくこと"], preschoolExplanation: "ヴォルテールは、ちがう かんがえも はなせることを だいじにしたよ。"),
        .init(name: "ソクラテス", question: "ソクラテスが対話で重ねたのは？", elementaryQuestion: "ソクラテスは、話しながら何を重ねた？", choices: ["どうして、と質問すること", "答えを覚えさせることだけ", "相手の話を聞かないこと"], explanation: "ソクラテスは、答えを教えるより、どうして、本当にそうかと質問を重ねました。", preschoolQuestion: "ソクラテスは、どう はなした？", preschoolChoices: ["「どうして？」と きいた", "こたえだけを おぼえさせた", "あいての はなしを きかなかった"], preschoolExplanation: "ソクラテスは、「どうして？」「ほんとう？」と ききながら、いっしょに かんがえたよ。", preschoolOnly: true),
        .init(name: "カント", question: "カントは、相手をどのように扱うことを大切にした？", elementaryQuestion: "カントは、人をどう大切にしたいと考えた？", choices: ["一人の人として大切にする", "都合のよい道具としてだけ使う", "役に立つかだけで決める"], explanation: "カントは、相手を都合のよい道具にせず、一人の人として大切にすることを重視しました。", preschoolQuestion: "カントは、ひとを どう したい？", preschoolChoices: ["ひとりの ひととして たいせつにする", "もののように つかうだけ", "やくにたつかだけで きめる"], preschoolExplanation: "カントは、あいてを もののように つかわず、ひとりの ひととして たいせつにしたいと かんがえたよ。", preschoolOnly: true),
        .init(name: "プラトン", question: "プラトンの洞窟のたとえで、本物だと思われるのは？", elementaryQuestion: "プラトンの洞窟の話で、人が本物だと思うのは？", choices: ["壁に映る影", "みんなの約束", "本の点数"], explanation: "プラトンは、洞窟の壁の影しか見たことがなかったら、それを本物だと思うかもしれないというたとえを使いました。", preschoolQuestion: "プラトンの おはなしで、かべに うつっているのは？", preschoolChoices: ["かげ", "おやくそく", "てんすう"], preschoolExplanation: "プラトンは、かべの かげを ほんものと おもっていたら、どうだろうと かんがえたよ。", preschoolOnly: true),
        .init(name: "ニーチェ", question: "ニーチェが大切にした価値との向き合い方は？", elementaryQuestion: "ニーチェは、大切なことをどう考えたいと思った？", choices: ["自分は何を大切にするか問い直す", "人気の数だけで決める", "みんなが言うなら理由を考えない"], explanation: "ニーチェは、当たり前とされる価値を問い直し、自分は何を大切にするかを考えました。", preschoolQuestion: "ニーチェは、たいせつなことを どう かんがえた？", preschoolChoices: ["じぶんでも かんがえる", "にんきの かずだけで きめる", "みんなと おなじなら かんがえない"], preschoolExplanation: "ニーチェは、みんなと おなじかだけでなく、じぶんが なにを たいせつにするか かんがえたよ。", preschoolOnly: true),
        .init(name: "アリストテレス", question: "アリストテレスが事実を集めるときに大切にしたのは？", elementaryQuestion: "アリストテレスは、どうやって調べた？", choices: ["よく観察する", "見ないで決める", "人気だけで選ぶ"], explanation: "アリストテレスは、気になるものを幅広く観察し、事実を集めて考えました。", preschoolQuestion: "アリストテレスは、どう しらべた？", preschoolChoices: ["よく みる", "みないで きめる", "にんきだけで えらぶ"], preschoolExplanation: "アリストテレスは、いきものなどを よく みて、しらべた ひとだよ。", preschoolOnly: true),
        .init(name: "デカルト", question: "デカルトが夢かもしれないと疑っても確かだとしたのは？", elementaryQuestion: "デカルトは、夢かもしれなくても何は確かだと考えた？", choices: ["いま考えている自分がいること", "見えるものはすべて本物であること", "うわさはすべて正しいこと"], explanation: "デカルトは、何を疑っても、いま考えている自分がいることは確かだと考えました。", preschoolQuestion: "デカルトが、ゆめかもと おもっても たしかだとしたのは？", preschoolChoices: ["いま かんがえている じぶんが いること", "みえるものは ぜんぶ ほんものであること", "きいたことは ぜんぶ ただしいこと"], preschoolExplanation: "デカルトは、ゆめかもと うたがっても、いま かんがえる じぶんは いると かんがえたよ。", preschoolOnly: true)
    ]

}
