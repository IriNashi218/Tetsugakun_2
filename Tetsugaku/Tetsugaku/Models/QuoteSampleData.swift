import Foundation

//哲学者名言
enum QuoteSampleData {
    
    static let quotes: [QuoteOfTheDay] = [
        .init(
            id: "socrates", quoteText: "知ることは、自分が知らないことに気づくところから始まる。", authorName: "ソクラテス",
            shortDescription: "すぐに答えを決めず、「本当にそうかな？」と考えてみよう。",
            preschoolQuoteText: "すぐに きめないで、ほんとうかな？と かんがえてみよう。", preschoolDescription: "ゆっくり かんがえて いいんだよ。",
            imageName: "sokuratesu", placeholderEmoji: "❓"
        ),
        .init(
            id: "kant", quoteText: "人を、目的のための道具としてだけ扱わない。", authorName: "カント",
            shortDescription: "自分にも相手にも、大切にされる価値があると考えてみよう。",
            preschoolQuoteText: "ひとは、ものみたいに つかうものじゃないよ。", preschoolDescription: "じぶんも あいても たいせつに しよう。",
            imageName: "kanto", placeholderEmoji: "🧭"
        ),
        .init(
            id: "plato", quoteText: "目に見えるものだけが、すべてとは限らない。", authorName: "プラトン",
            shortDescription: "見えていることの奥にある理由や意味も想像してみよう。",
            preschoolQuoteText: "みえるものだけが、ぜんぶじゃないかも。", preschoolDescription: "みえない りゆうも かんがえてみよう。",
            imageName: "puraton", placeholderEmoji: "🌌"
        ),
        .init(
            id: "nietzsche", quoteText: "みんなと同じでなくても、自分の価値は作っていける。", authorName: "ニーチェ",
            shortDescription: "周りの評価だけでなく、自分が大切にしたいことを見つけよう。",
            preschoolQuoteText: "みんなと ちがっても、じぶんの かんがえを つくれるよ。", preschoolDescription: "じぶんの すきも たいせつに しよう。",
            imageName: "nitye", placeholderEmoji: "⚡️"
        ),
        .init(
            id: "epicurus", quoteText: "本当に必要なものを知ると、心は少し軽くなる。", authorName: "エピクロス",
            shortDescription: "たくさん持つことより、穏やかに満たされるものを考えてみよう。",
            preschoolQuoteText: "ほんとうに だいじなものは、たくさん なくても いい。", preschoolDescription: "こころが うれしいものを みつけよう。",
            imageName: "epikurosu", placeholderEmoji: "🍞"
        ),
        .init(
            id: "rousseau", quoteText: "自分で選ぶ自由と、みんなで生きる約束を考えよう。", authorName: "ルソー",
            shortDescription: "自由を大切にしながら、一緒に暮らすための決まりも問い直してみよう。",
            preschoolQuoteText: "じぶんで えらぶことと、みんなの おやくそくを かんがえよう。", preschoolDescription: "じぶんも みんなも たいせつに しよう。",
            imageName: "ruso", placeholderEmoji: "🌿"
        ),
        .init(
            id: "marx", quoteText: "当たり前に見える仕組みも、誰かの暮らしから見直せる。", authorName: "マルクス",
            shortDescription: "働き方や豊かさが、みんなにとって公平か考えてみよう。",
            preschoolQuoteText: "みんなが きもちよく くらせる しくみかな？", preschoolDescription: "だれかだけが こまっていないか みてみよう。",
            imageName: "marukusu", placeholderEmoji: "⚙️"
        ),
        .init(
            id: "aristotle", quoteText: "よい行いは、一度ではなく、続けることで身についていく。", authorName: "アリストテレス",
            shortDescription: "小さな行動を続けることが、自分のあり方を作ります。",
            preschoolQuoteText: "よいことを つづけると、じぶんの ちからに なるよ。", preschoolDescription: "ちいさな ことから つづけてみよう。",
            imageName: "arisutoteresu", placeholderEmoji: "🏛️"
        ),
        .init(
            id: "descartes", quoteText: "当たり前に見えることも、一度たしかめてみよう。", authorName: "デカルト",
            shortDescription: "情報をすぐ信じず、理由や根拠を見る力につながります。",
            preschoolQuoteText: "ほんとうかな？と いちど たしかめてみよう。", preschoolDescription: "すぐに しんじなくても いいんだよ。",
            imageName: "dekaruto", placeholderEmoji: "🔍"
        ),
        .init(
            id: "voltaire", quoteText: "違う意見があるからこそ、言葉を交わす意味がある。", authorName: "ヴォルテール",
            shortDescription: "賛成できない考えにも、まず耳を傾けることから始めよう。",
            preschoolQuoteText: "ちがう かんがえも、きいてみよう。", preschoolDescription: "おはなしすると、わかることが あるよ。",
            imageName: "voruteru", placeholderEmoji: "🗣️"
        ),
        .init(
            id: "bacon", quoteText: "知識と力は一つである", authorName: "ベーコン",
            shortDescription: "知るだけで終わらず、知ったことを使うことで、できることや変えられることが増えていく。",
            preschoolQuoteText: "しったことを つかうと、できることが ふえるよ。", preschoolDescription: "みて、ためして、たしかめた ひと",
            imageName: "bekon", placeholderEmoji: "💭",
            quoteKind: .directQuote, preschoolQuoteKind: .paraphrase, attribution: "『ノヴム・オルガヌム』"
        ),
        .init(
            id: "bentham", quoteText: "最大多数の最大幸福", authorName: "ベンサム",
            shortDescription: "一人だけではなく、できるだけ多くの人が幸せになる方法を考えよう。",
            preschoolQuoteText: "みんなが うれしくなるには、どうしたら いいかな？", preschoolDescription: "みんなの しあわせを かんがえた ひと",
            imageName: "bensamu", placeholderEmoji: "💭",
            quoteKind: .attributedIdea, preschoolQuoteKind: .paraphrase, attribution: "ベンサムの功利主義を表す言葉"
        ),
        .init(
            id: "habermas", quoteText: "対話は、理解に近づくためにある", authorName: "ハーバーマス",
            shortDescription: "勝ち負けを決めるためではなく、理由を話し合って、お互いを理解することを目指そう。",
            preschoolQuoteText: "かったり まけたりより、おはなしして わかりあおう。", preschoolDescription: "おはなしで わかりあおうとした ひと",
            imageName: "habamasu", placeholderEmoji: "💭",
            quoteKind: .paraphrase, preschoolQuoteKind: .paraphrase, attribution: "アプリ向け要約"
        ),
        .init(
            id: "heidegger", quoteText: "言葉は存在の家である", authorName: "ハイデガー",
            shortDescription: "言葉は、世界や自分のことを理解し、物事をどう見るかにも関わっている。",
            preschoolQuoteText: "ことばで、せかいや じぶんのことを かんがえられるよ。", preschoolDescription: "「いきてるって なに？」を かんがえた ひと",
            imageName: "haidega", placeholderEmoji: "💭",
            quoteKind: .directQuote, preschoolQuoteKind: .paraphrase, attribution: "『ヒューマニズムについて』"
        ),
        .init(
            id: "cicero", quoteText: "法律のしもべとなるのは、自由であるためだ", authorName: "キケロ",
            shortDescription: "自由に暮らすためにも、みんなが守る法律やルールが必要になることがある。",
            preschoolQuoteText: "じゆうに すごすためにも、おやくそくは だいじなんだね。", preschoolDescription: "じゆうと おやくそくを かんがえた ひと",
            imageName: "kikero", placeholderEmoji: "💭",
            quoteKind: .directQuote, preschoolQuoteKind: .paraphrase, attribution: "『クルエンティウス弁護』"
        ),
        .init(
            id: "william_james", quoteText: "真理は、ある考えに起こる", authorName: "ウィリアム・ジェームズ",
            shortDescription: "考えが正しいかどうかは、実際の経験や行動の中で確かめていこう。",
            preschoolQuoteText: "ほんとうかな？と おもったら、やって たしかめてみよう。", preschoolDescription: "やって たしかめることを だいじにした ひと",
            imageName: "jmusu", placeholderEmoji: "💭",
            quoteKind: .directQuote, preschoolQuoteKind: .paraphrase, attribution: "『プラグマティズム』"
        ),
        .init(
            id: "foucault", quoteText: "権力のあるところには、抵抗がある", authorName: "フーコー",
            shortDescription: "強い力や決まりがある場所では、それに疑問を持ったり、違う考えを示したりする動きも生まれる。",
            preschoolQuoteText: "「それって ほんとうに いいの？」って かんがえることも だいじ。", preschoolDescription: "「ふつう」って なに？と かんがえた ひと",
            imageName: "huko", placeholderEmoji: "💭",
            quoteKind: .directQuote, preschoolQuoteKind: .paraphrase, attribution: "『性の歴史Ⅰ』"
        ),
        .init(
            id: "hegel", quoteText: "ミネルヴァの梟は黄昏に飛び立つ", authorName: "ヘーゲル",
            shortDescription: "出来事の意味は、その真っ最中より、あとから振り返ったときに見えてくることがある。",
            preschoolQuoteText: "あとから ふりかえると、わかることも あるよ。", preschoolDescription: "ちがう かんがえの さきを みた ひと",
            imageName: "hegeru", placeholderEmoji: "💭",
            quoteKind: .directQuote, preschoolQuoteKind: .paraphrase, attribution: "『法の哲学』"
        ),
        .init(
            id: "pythagoras", quoteText: "万物は数である", authorName: "ピタゴラス",
            shortDescription: "世界には、数字や比のような決まりが隠れているかもしれない。",
            preschoolQuoteText: "せかいには、かずの ひみつが かくれているかも。", preschoolDescription: "かずの ひみつを かんがえた ひと",
            imageName: "pitagorasu", placeholderEmoji: "💭",
            quoteKind: .attributedIdea, preschoolQuoteKind: .paraphrase, attribution: "ピタゴラス派に伝わる考え"
        ),
        .init(
            id: "protagoras", quoteText: "人間は万物の尺度である", authorName: "プロタゴラス",
            shortDescription: "同じものでも、人によって感じ方や判断が違うことがある。",
            preschoolQuoteText: "おなじものでも、ひとによって ちがって みえることが あるよ。", preschoolDescription: "ひとによって みえかたが ちがうと かんがえた ひと",
            imageName: "purotagosu", placeholderEmoji: "💭",
            quoteKind: .attributedIdea, preschoolQuoteKind: .paraphrase, attribution: "プロタゴラスの言葉として伝わる表現"
        ),
        .init(
            id: "nishida", quoteText: "純粋経験", authorName: "西田幾多郎",
            shortDescription: "自分と世界を分ける前の、そのままの経験を大切に考える。",
            preschoolQuoteText: "「これなに？」って かんがえるまえの、みた・きいたを だいじにしたよ。", preschoolDescription: "そのままの けいけんを だいじにした ひと",
            imageName: "nishida", placeholderEmoji: "💭",
            quoteKind: .concept, preschoolQuoteKind: .paraphrase
        ),
        .init(
            id: "confucius", quoteText: "学びて思わざれば則ち罔し、思いて学ばざれば則ち殆し", authorName: "孔子",
            shortDescription: "学ぶだけでも、考えるだけでも足りない。学ぶことと自分で考えることの両方が大切。",
            preschoolQuoteText: "おしえてもらったら、じぶんでも かんがえてみよう。", preschoolDescription: "まなんで、じぶんでも かんがえた ひと",
            imageName: "kousi", placeholderEmoji: "💭",
            quoteKind: .directQuote, preschoolQuoteKind: .paraphrase, attribution: "『論語』為政篇"
        ),
        .init(
            id: "zhuangzi", quoteText: "胡蝶の夢", authorName: "荘子",
            shortDescription: "自分が当たり前だと思っている見方も、立場を変えると違って見えるかもしれない。",
            preschoolQuoteText: "みかたを かえると、ちがって みえるかも。", preschoolDescription: "みかたを かえて かんがえた ひと",
            imageName: "sousi", placeholderEmoji: "💭",
            quoteKind: .representativeStory, preschoolQuoteKind: .paraphrase
        ),
        .init(
            id: "xunzi", quoteText: "学は以て已むべからず", authorName: "荀子",
            shortDescription: "学ぶことを途中でやめず、続けることで自分をよりよくしていける。",
            preschoolQuoteText: "まなんで つづけると、すこしずつ かわっていけるよ。", preschoolDescription: "まなんで かわれると かんがえた ひと",
            imageName: "zyunsi", placeholderEmoji: "💭",
            quoteKind: .directQuote, preschoolQuoteKind: .paraphrase, attribution: "『荀子』勧学篇"
        ),
        .init(
            id: "sartre", quoteText: "実存は本質に先立つ", authorName: "サルトル",
            shortDescription: "最初から「自分はこういう人」と決まっているのではなく、選択や行動の積み重ねで自分を作っていく。",
            preschoolQuoteText: "じぶんが えらんだことの つみかさねで、じぶんに なっていくよ。", preschoolDescription: "じぶんを じぶんで つくると かんがえた ひと",
            imageName: "sarutoru", placeholderEmoji: "💭",
            quoteKind: .directQuote, preschoolQuoteKind: .paraphrase, attribution: "『実存主義とは何か』"
        )
    ]
}
