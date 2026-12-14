import Foundation

//ダジャレカード
enum PhilosopherPunCardCollectionStorage {
    static let userDefaultsKey = "philosopherPunCardCollectedIDs"
    
    static func ids(from storedValue: String) -> Set<String> {
        guard let data = storedValue.data(using: .utf8),
              let values = try? JSONDecoder().decode([String].self, from: data) else { return [] }
        return Set(values)
    }
    
    static func storedValue(from ids: Set<String>) -> String {
        guard let data = try? JSONEncoder().encode(ids.sorted()),
              let value = String(data: data, encoding: .utf8) else { return "[]" }
        return value
    }
}

//ダジャレカードの情報
struct PhilosopherPunCardItem: Identifiable {
    let id: String
    let cardNumber: Int
    let philosopherName: String
    let imageName: String
    let pun: String
    let preschoolPun: String
    let type: String
    let preschoolType: String
    let starRank: Int
}

struct WackyPhilosophySlotItem: Identifiable {
    let id: String
    let words: [String]
    let preschoolWords: [String]
    let question: String
    let preschoolQuestion: String
    let comeback: String
    let preschoolComeback: String
}

enum FunBookSampleData {
    //ダジャレデータ
    static let philosopherPunCards: [PhilosopherPunCardItem] = [
        .init(id: "socrates", cardNumber: 1, philosopherName: "ソクラテス", imageName: "sokuratesu", pun: "ソクラテス、そこらで質問テス。", preschoolPun: "ソクラテス、そこらで しつもんテス。", type: "質問タイプ", preschoolType: "しつもんタイプ", starRank: 3),
        .init(id: "plato", cardNumber: 2, philosopherName: "プラトン", imageName: "puraton", pun: "プラトン、ぷらっと洞窟の外へ。", preschoolPun: "プラトン、ぷらっと どうくつの そとへ。", type: "理想タイプ", preschoolType: "りそうタイプ", starRank: 4),
        .init(id: "aristotle", cardNumber: 3, philosopherName: "アリストテレス", imageName: "arisutoteresu", pun: "アリストテレス、あり？と思ったら観察。", preschoolPun: "アリストテレス、あり？と おもったら かんさつ。", type: "観察タイプ", preschoolType: "かんさつタイプ", starRank: 3),
        .init(id: "descartes", cardNumber: 4, philosopherName: "デカルト", imageName: "dekaruto", pun: "デカルト、でっかく疑ってみた。", preschoolPun: "デカルト、でっかく うたがってみた。", type: "疑うタイプ", preschoolType: "ほんとうかな？タイプ", starRank: 4),
        .init(id: "kant", cardNumber: 5, philosopherName: "カント", imageName: "kanto", pun: "カント、ちゃんと考えんと。", preschoolPun: "カント、ちゃんと かんがえんと。", type: "きっちりタイプ", preschoolType: "きっちりタイプ", starRank: 3),
        .init(id: "nietzsche", cardNumber: 6, philosopherName: "ニーチェ", imageName: "nitye", pun: "ニーチェ、神は死んだが、髪（かみ）は残った。", preschoolPun: "ニーチェ、にっこり ちがう みち。", type: "自分らしさタイプ", preschoolType: "じぶんらしさタイプ", starRank: 4),
        .init(id: "epicurus", cardNumber: 7, philosopherName: "エピクロス", imageName: "epikurosu", pun: "エピクロスが、えっ、ピクルス食べるの！？", preschoolPun: "エピクロスが、えっ、ピクルス たべるの！？", type: "しあわせタイプ", preschoolType: "しあわせタイプ", starRank: 2),
        .init(id: "rousseau", cardNumber: 8, philosopherName: "ルソー", imageName: "ruso", pun: "ルソー「ルール？ そう、それも自由のため。」", preschoolPun: "ルソー、ルールも そう だいじ。", type: "自然タイプ", preschoolType: "しぜんタイプ", starRank: 3),
        .init(id: "marx", cardNumber: 9, philosopherName: "マルクス", imageName: "marukusu", pun: "マルクス、まるっと社会を見てみた。", preschoolPun: "マルクス、まるっと くらしを みる。", type: "社会タイプ", preschoolType: "みんなタイプ", starRank: 3),
        .init(id: "voltaire", cardNumber: 10, philosopherName: "ヴォルテール", imageName: "voruteru", pun: "ヴォルテール、違う意見も聞いてーる。", preschoolPun: "ヴォルテール、ちがう いけんも きいてーる。", type: "言葉タイプ", preschoolType: "ことばタイプ", starRank: 3),
        .init(id: "bacon", cardNumber: 11, philosopherName: "ベーコン", imageName: "bekon", pun: "ベーコン、経験をベースに考える。", preschoolPun: "ベーコン、けいけんを ベースに かんがえる。", type: "観察タイプ", preschoolType: "みて たしかめるタイプ", starRank: 3),
        .init(id: "bentham", cardNumber: 12, philosopherName: "ベンサム", imageName: "bensamu", pun: "ベンサム、みんながうれしい方へ進む。", preschoolPun: "ベンサム、みんなが うれしいほうへ。", type: "幸せタイプ", preschoolType: "みんなの しあわせタイプ", starRank: 3),
        .init(id: "habermas", cardNumber: 13, philosopherName: "ハーバーマス", imageName: "habamasu", pun: "ハーバーマス、話せばますます分かり合う。", preschoolPun: "ハーバーマス、おはなしすると ますます わかる。", type: "対話タイプ", preschoolType: "おはなしタイプ", starRank: 3),
        .init(id: "heidegger", cardNumber: 14, philosopherName: "ハイデガー", imageName: "haidega", pun: "ハイデガー、「生きてるって何だがー？」", preschoolPun: "ハイデガー、「いきてるって なんだがー？」", type: "存在タイプ", preschoolType: "いきるって？タイプ", starRank: 3),
        .init(id: "cicero", cardNumber: 15, philosopherName: "キケロ", imageName: "kikero", pun: "キケロ、聞けろ、みんなの意見。", preschoolPun: "キケロ、きけろ！みんなの おはなし。", type: "言葉タイプ", preschoolType: "きくタイプ", starRank: 3),
        .init(id: "william_james", cardNumber: 16, philosopherName: "ウィリアム・ジェームズ", imageName: "jmusu", pun: "ジェームズ、やってみるのがゲームっす。", preschoolPun: "ジェームズ、まず やってみる。", type: "経験タイプ", preschoolType: "やってみるタイプ", starRank: 3),
        .init(id: "foucault", cardNumber: 17, philosopherName: "フーコー", imageName: "huko", pun: "フーコー、普通を「ふーん、こうなの？」と疑う。", preschoolPun: "フーコー、「ふつう」って ほんとう？", type: "疑うタイプ", preschoolType: "ふつうって？タイプ", starRank: 3),
        .init(id: "hegel", cardNumber: 18, philosopherName: "ヘーゲル", imageName: "hegeru", pun: "ヘーゲル、反対意見も「へー、いける」。", preschoolPun: "ヘーゲル、「へー！」で かんがえが ひろがる。", type: "変化タイプ", preschoolType: "ちがう かんがえタイプ", starRank: 3),
        .init(id: "pythagoras", cardNumber: 19, philosopherName: "ピタゴラス", imageName: "pitagorasu", pun: "ピタゴラス、数字がぴたっ！", preschoolPun: "ピタゴラス、かずが ぴたっ！", type: "数字タイプ", preschoolType: "かずタイプ", starRank: 3),
        .init(id: "protagoras", cardNumber: 20, philosopherName: "プロタゴラス", imageName: "purotagosu", pun: "プロタゴラス、プロでも見方は人それぞれ。", preschoolPun: "プロタゴラス、みかたは ひとそれぞれ。", type: "見方タイプ", preschoolType: "みかたタイプ", starRank: 3),
        .init(id: "nishida", cardNumber: 21, philosopherName: "西田幾多郎", imageName: "nishida", pun: "西田幾多郎、考える前に「感じたろ？」", preschoolPun: "にしだ、まず そのまま かんじた。", type: "経験タイプ", preschoolType: "かんじるタイプ", starRank: 3),
        .init(id: "confucius", cardNumber: 22, philosopherName: "孔子", imageName: "kousi", pun: "孔子、こうしよう！学んで考えよう。", preschoolPun: "こうし、こうして まなんで かんがえる。", type: "学びタイプ", preschoolType: "まなぶタイプ", starRank: 3),
        .init(id: "zhuangzi", cardNumber: 23, philosopherName: "荘子", imageName: "sousi", pun: "荘子、そうしよう…って、蝶の夢！？", preschoolPun: "そうし、そう おもったら ゆめだった！？", type: "見方タイプ", preschoolType: "ゆめタイプ", starRank: 3),
        .init(id: "xunzi", cardNumber: 24, philosopherName: "荀子", imageName: "zyunsi", pun: "荀子、じゅんじゅん学んで変わってく。", preschoolPun: "じゅんし、じゅんじゅん まなんで かわってく。", type: "学びタイプ", preschoolType: "まなぶタイプ", starRank: 3),
        .init(id: "sartre", cardNumber: 25, philosopherName: "サルトル", imageName: "sarutoru", pun: "サルトル、人生のハンドルは自分で取る。", preschoolPun: "サルトル、じぶんの みちは じぶんで とる。", type: "自由タイプ", preschoolType: "じぶんで えらぶタイプ", starRank: 3)
    ]
    
    //ヘンテコ問い一覧
    static let wackySlots: [WackyPhilosophySlotItem] = [
        .init(id: "curry_king", words: ["もしも", "給食のカレー", "王様になったら"], preschoolWords: ["もしも", "カレー", "おうさまなら"], question: "もしも給食のカレーが王様になったら、残したら怒られる？", preschoolQuestion: "もし カレーが おうさまなら、のこしたら おこる？", comeback: "王冠より先に、スプーンをください。", preschoolComeback: "まず スプーンを ください。"),
        .init(id: "pencil_escape", words: ["もしも", "えんぴつ", "家出したら"], preschoolWords: ["もしも", "えんぴつ", "いえで したら"], question: "もしもえんぴつが家出したら、宿題は誰のせい？", preschoolQuestion: "もし えんぴつが いえで したら、しゅくだいは だれのせい？", comeback: "消しゴムは何か知っていそう。", preschoolComeback: "けしゴムに きいてみよう。"),
        .init(id: "socks_wrong", words: ["もしも", "くつ下", "左右を間違えられたら"], preschoolWords: ["もしも", "くつした", "みぎひだりを まちがえたら"], question: "もしもくつ下に気持ちがあったら、左右を間違えられるのはイヤ？", preschoolQuestion: "もし くつしたに きもちが あったら、みぎひだりを まちがえるのは いや？", comeback: "まず、くつ下会議を開こう。", preschoolComeback: "くつした かいぎを しよう。"),
        .init(id: "ai_sleepy", words: ["もしも", "AI", "眠くなったら"], preschoolWords: ["もしも", "AI", "ねむくなったら"], question: "もしもAIが眠くなったら、その答えは信じていい？", preschoolQuestion: "もし AIが ねむかったら、その こたえを しんじる？", comeback: "充電より、お昼寝が必要かも。", preschoolComeback: "おひるねが いるかも。"),
        .init(id: "bag_sigh", words: ["もしも", "ランドセル", "ため息をついたら"], preschoolWords: ["もしも", "ランドセル", "ためいき ついたら"], question: "もしもランドセルがため息をついたら、重いのは誰のせい？", preschoolQuestion: "もし ランドセルが ためいき ついたら、おもいのは だれのせい？", comeback: "教科書がそっと目をそらした。", preschoolComeback: "きょうかしょが めを そらした。"),
        .init(id: "statue_talk", words: ["もしも", "校長先生の銅像", "しゃべりだしたら"], preschoolWords: ["もしも", "こうちょうの どうぞう", "しゃべったら"], question: "もしも校長先生の銅像がしゃべったら、まず何を言う？", preschoolQuestion: "もし こうちょうの どうぞうが しゃべったら、なにを いう？", comeback: "たぶん最初は「肩こった」。", preschoolComeback: "たぶん「かた こった」。"),
        .init(id: "eraser_reset", words: ["もしも", "消しゴム", "全部消したら"], preschoolWords: ["もしも", "けしゴム", "ぜんぶ けしたら"], question: "もしも消しゴムが全部なかったことにしたら、失敗も消える？", preschoolQuestion: "もし けしゴムが ぜんぶ けしたら、しっぱいも きえる？", comeback: "消しかすだけは、しっかり残る。", preschoolComeback: "けしかすは のこるよ。"),
        .init(id: "pudding_justice", words: ["もしも", "冷蔵庫のプリン", "正義を語ったら"], preschoolWords: ["もしも", "れいぞうこの プリン", "せいぎを はなしたら"], question: "もしも冷蔵庫のプリンが正義を語ったら、食べた人は悪い？", preschoolQuestion: "もし プリンが せいぎを はなしたら、たべた ひとは わるい？", comeback: "まずプリンに聞いてみよう。", preschoolComeback: "プリンに きいてみよう。"),
        .init(id: "homework_grow", words: ["もしも", "宿題", "自分で増えたら"], preschoolWords: ["もしも", "しゅくだい", "じぶんで ふえたら"], question: "もしも宿題が自分で増えたら、責任は誰にある？", preschoolQuestion: "もし しゅくだいが じぶんで ふえたら、だれの せい？", comeback: "いや、それは本当に困る。", preschoolComeback: "それは こまる！"),
        .init(id: "mirror_opposite", words: ["もしも", "鏡の中の自分", "反対を言ったら"], preschoolWords: ["もしも", "かがみの じぶん", "はんたいを いったら"], question: "もしも鏡の中の自分が反対のことを言ったら、どっちが本当？", preschoolQuestion: "もし かがみの じぶんが はんたいを いったら、どっちが ほんとう？", comeback: "変だけど、意外と深い。", preschoolComeback: "へんだけど、ふかい。")
    ]
}
