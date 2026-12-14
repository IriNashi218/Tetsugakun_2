import Foundation

//問いセット
struct DefinitionPrompt {
    let word: String
    let ageMode: AgeMode
    let openingQuestion: String
    var firstQuestion: String {
        ageMode == .preschool ? "「\(word)」って どんな いみかな？" : "あなたにとって「\(word)」はどんな意味ですか？"
    }

    var undecided: String { ageMode == .preschool ? "まだ わからない" : "まだわからない" }
    let choices: [String]
    let conflictQuestion: String
    let finalQuestion: String
    let hintText: String
}

//質問セット
enum DefinitionPromptCatalog {
    static func prompt(for word: String, ageMode: AgeMode) -> DefinitionPrompt {
        let normalized = normalizedWord(from: word)
        let lookupWord = ageMode == .preschool ? preschoolWord(from: normalized) : normalized
        let candidates = ageMode == .preschool ? preschoolPrompts : standardPrompts
        return candidates.first { $0.word == lookupWord } ?? fallback(word: lookupWord, ageMode: ageMode)
    }
    
    // MARK: - 通常モード
    static let standardPrompts: [DefinitionPrompt] = [
        standard("自由", "自由って、好きなことを何でもできること？", ["自分で選べること", "自分らしくいられること", "まわりの人も大切にしながら選ぶこと"], "自由は、何をしてもいいこと？", "自由とは何？", "好きにすることと、他の人との関係を考えてみよう。"),
        standard("友達", "いつも一緒なら、友達？", ["一緒にいて安心できる人", "違っても話せる人", "困ったときに思い出せる人"], "友達なら、いつも同じ考えでいるべき？", "友達とはどんな人？", "近さだけでなく、違いも考えてみよう。"),
        standard("正しさ", "正しい答えは、いつも一つ？", ["根拠のあること", "人のために行動すること", "正しいことは決まっていない"], "みんなが正しいと言ったら、本当に正しい？", "正しさとは何？", "立場が変わるとどう見えるかな。"),
        standard("やさしさ", "何でもしてあげるのが、やさしさ？", ["相手の気持ちを考えること", "そっと助けること", "相手にとって本当に必要なことを考えること"], "本当のことを言わないのも、やさしさ？", "やさしさとは何？", "相手と自分、両方を大切にしてみよう。"),
        standard("勇気", "怖くない人が、勇気のある人？", ["怖くても進むこと", "危険に立ち向かうこと", "助けを求めること"], "逃げることが勇気になる時もある？", "勇気とは何？", "進む勇気と、止まる勇気を比べよう。"),
        standard("ルール", "ルールは、いつも守るもの？", ["みんなを守るもの", "混乱を防ぐもの", "変えてもよい約束"], "ルールがなければ、もっと自由になる？", "ルールとは何のため？", "守る理由と、変える理由を考えよう。"),
        standard("幸せ", "楽しい時だけが、幸せ？", ["楽しいことがあること", "安心して過ごせること", "大切な人とつながっていること"], "悲しい日にも、幸せはある？", "幸せとは何？", "一瞬の気持ちと、続く暮らしを比べよう。"),
        standard("責任", "わざとでなければ、責任はない？", ["自分のしたことを大切にすること", "最後まで向き合うこと", "まわりの人への影響を考えること", "約束や役割を大切にすること"], "悪気がなければ、責任はない？", "責任とは何？", "失敗した後の行動や、まわりへの影響も考えてみよう。"),
        standard("平等", "同じに分ければ、いつも平等？", ["全員を同じに扱うこと", "同じチャンスがあること", "助けが必要な人を助けること"], "必要が違っても、同じ量が平等？", "平等とは何？", "同じことと、大切にすることを比べよう。"),
        standard("公平", "違う扱いは、不公平？", ["同じ基準で決めること", "必要に合わせること", "理由に納得できること"], "一人だけ多く助けるのは、公平？", "公平とは何？", "違いを考えることも公平かもしれません。"),
        standard("信じる", "疑わないことが、信じること？", ["相手を受け入れること", "確かめた上で任せること", "関係を続けること"], "一度うそをついた人を、また信じられる？", "信じるとは何？", "信じることと確かめることは両立するかな。"),
        standard("疑う", "疑うことは、相手を嫌うこと？", ["すぐには信じないこと", "理由を確かめること", "別の可能性を考えること"], "大切な人の言葉も、疑っていい？", "疑うとは何？", "決めつける疑いと、確かめる疑いを分けよう。"),
        standard("うそ", "うそは、いつも悪い？", ["本当でないことを言うこと", "相手をだますこと", "誰かを守るための言葉"], "誰かを守るうそも、悪いうそ？", "うそとは何？", "言葉だけでなく、理由と結果を考えよう。"),
        standard("本当", "見たものは、全部本当？", ["実際に起きたこと", "確かめられること", "自分が心から感じること"], "二人の記憶が違ったら、どちらが本当？", "本当とは何？", "事実と気持ちの本当を比べよう。"),
        standard("好き", "好きなら、理由が必要？", ["一緒にいたい気持ち", "もっと知りたい気持ち", "大切にしたい気持ち"], "嫌なところがあっても、好きでいられる？", "好きとはどんな気持ち？", "好きは一つの形だけではありません。"),
        standard("きらい", "きらいなものは、悪いもの？", ["近づきたくない気持ち", "苦手だと感じること", "合わないと思うこと"], "よく知らない相手を、きらいと言える？", "きらいとはどんな気持ち？", "気持ちと相手の価値を分けてみよう。")
    ]
    
    // MARK: - 小さい子モード
    static let preschoolPrompts: [DefinitionPrompt] = [
        preschool("じゆう", "じゆうって、なんでもできること？", ["じぶんで えらべる", "だれにもなにもいわれないこと", "えらんだことを たいせつにすること"], "みんなが いやでも、じゆう？", "じゆうって、なんだろう？"),
        preschool("ともだち", "ともだちって、どんな ひと？", ["まいにち あそぶ ひと", "おはなし できる ひと", "こまったとき たすけてくれる ひと"], "けんかしたら、ともだちじゃない？", "ともだちって、どんな ひと？"),
        preschool("やさしさ", "なんでも してあげると、やさしい？", ["たすけること", "おはなしを きくこと", "いやだと いうこと"], "ほんとうを いわないのも、やさしい？", "やさしさって、なに？"),
        preschool("せきにん", "せきにんって、さいごまで やること？", ["じぶんの したことを たいせつにする", "さいごまで やってみる", "ひとの きもちを かんがえる", "やくそくを たいせつにする"], "わざとじゃなければ、せきにんは ない？", "せきにんって、なに？"),
        preschool("うそ", "うそは いつも わるい？", ["ほんとうじゃないこと", "だますこと", "だれかを まもることば"], "だれかを まもる うそも わるい？", "うそって、なに？"),
        preschool("ほんとう", "みたものは ぜんぶ ほんとう？", ["ほんとに あったこと", "たしかめたこと", "こころで おもったこと"], "ふたりの おはなしが ちがったら？", "ほんとうって、なに？"),
        preschool("ルール", "るーるは いつも まもる？", ["みんなを まもる", "じゅんばんを きめる", "かえても いいもの"], "るーるが ないと もっと じゆう？", "るーるって、なんのため？"),
        preschool("がんばる", "がんばるって、さいごまで やること？", ["なんども やってみること", "にがてなことに ちょうせんすること", "じぶんに できることを すること"], "できなかったら、がんばってないのかな？", "がんばるって、なに？"),
        preschool("ありがとう", "どんな ときに ありがとうって いう？", ["うれしい きもちを つたえる ことば", "たすけてもらった ときに いう ことば", "あいてに よろこんでほしい ときに いう ことば"], "ことばに しなくても、ありがとうは つたわるかな？", "ありがとうって、なに？"),
        preschool("いやだ", "どんな ときに いやだって いう？", ["やめてほしい きもち", "いまは したくない きもち", "ほかのことを したい きもち"], "なかよしの こにも、いやだって いっていいかな？", "いやだって、どんな きもち？"),
        preschool("すき", "すきって、どんな きもち？", ["いっしょに いたい", "もっと しりたい", "たいせつに したい"], "いやな ところが あっても すき？", "すきって、なに？"),
        preschool("きらい", "きらいなものは わるいもの？", ["ちかづきたくない", "ちょっと にがて", "なんかいやなもの"], "よく しらなくても きらい？", "きらいって、なに？")
    ]
    
    private static func standard(_ word: String, _ opening: String, _ choices: [String], _ conflict: String, _ final: String, _ hint: String) -> DefinitionPrompt {
        DefinitionPrompt(word: word, ageMode: .adult, openingQuestion: opening, choices: choices, conflictQuestion: conflict, finalQuestion: "もう一度考えると、あなたにとって「\(word)」とは何ですか？", hintText: hint)
    }
    
    private static func preschool(_ word: String, _ opening: String, _ choices: [String], _ conflict: String, _ final: String) -> DefinitionPrompt {
        DefinitionPrompt(word: word, ageMode: .preschool, openingQuestion: opening, choices: choices, conflictQuestion: conflict, finalQuestion: "もういちど かんがえると、「\(word)」って なに？", hintText: "ゆっくり かんがえて いいよ！")
    }
    
    private static func fallback(word: String, ageMode: AgeMode) -> DefinitionPrompt {
        let child = ageMode == .preschool
        return DefinitionPrompt(
            word: word, ageMode: ageMode,
            openingQuestion: child ? "「\(word)」って、いつ つかう ことばかな？" : "どんな場面で「\(word)」という言葉を使いますか？",
            choices: [],
            conflictQuestion: child ? "おともだちに「\(word)」って なに？ と きかれたら、なんて いう？" : "ほかの人なら「\(word)」をどんなふうに説明すると思いますか？",
            finalQuestion: child ? "もういちど かんがえると、「\(word)」って なに？" : "もう一度考えると、あなたにとって「\(word)」とは何ですか？",
            hintText: child ? "じぶんの ことばで かいてみよう！" : "最初に考えたことと比べて、変わったところや、今も大切にしたいところはありますか？"
        )
    }
    
    private static func normalizedWord(from value: String) -> String {
        var word = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let suffixes = ["とは何か？", "とは何か?", "とは何？", "とは何?"]
        if let suffix = suffixes.first(where: { word.hasSuffix($0) }) {
            word.removeLast(suffix.count)
            word = word.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return word
    }
    
    private static func preschoolWord(from word: String) -> String {
        switch word {
        case "自由": return "じゆう"
        case "友達": return "ともだち"
        case "本当": return "ほんとう"
        case "好き": return "すき"
        case "責任": return "せきにん"
        default: return word
        }
    }
}
