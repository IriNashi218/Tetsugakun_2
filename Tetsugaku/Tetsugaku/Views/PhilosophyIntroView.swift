import SwiftUI

//哲学説明やさしい
struct PhilosophyIntroView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    
    private let points = [
        ("questionmark.bubble.fill", "なぜ？と考える", Color.blue),
        ("magnifyingglass", "本当にそう？と疑う", Color.orange),
        ("person.crop.circle.fill", "自分の考えを持つ", Color.green),
        ("person.2.fill", "違う見方も見る", Color.purple)
    ]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "questionmark.circle.fill").font(.system(size: 62)).foregroundStyle(.blue)
                Text(child ? "てつがくって？" : "哲学とは？").font(.largeTitle.bold())
                Text(child ? "こたえを おぼえるだけじゃないよ。" : "答えを覚えることだけではありません。")
                    .font(.title3).foregroundStyle(.secondary).multilineTextAlignment(.center)
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(Array(points.enumerated()), id: \.offset) { _, point in
                        VStack(spacing: 10) {
                            Image(systemName: point.0).font(.title2).foregroundStyle(point.2)
                            Text(child ? preschool(point.1) : point.1).font(.subheadline.bold()).multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, minHeight: 106).padding(10)
                        .background(point.2.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                }
                
                Text(child ? "どこから はじめる？" : "どこから始めますか？").font(.headline).padding(.top, 4)
                NavigationLink { OpinionInputView(theme: SampleData.todayTheme(for: appSettings.ageMode)) } label: {
                    Label(child ? "かんがえてみる" : "考える練習を始める", systemImage: "pencil.and.outline").frame(maxWidth: .infinity)
                }.buttonStyle(.borderedProminent)
                NavigationLink { PhilosopherListView() } label: {
                    Label(child ? "かんがえた ひとを みる" : "哲学者を見てみる", systemImage: "person.3.fill").frame(maxWidth: .infinity)
                }.buttonStyle(.bordered)
                NavigationLink { QuizLessonListView() } label: {
                    Label(child ? "クイズを やってみる" : "クイズをやってみる", systemImage: "gamecontroller.fill").frame(maxWidth: .infinity)
                }.buttonStyle(.bordered).tint(.orange)
            }
            .padding(22)
        }
        .screenBackground().navigationTitle(child ? "てつがくって？" : "哲学とは？").navigationBarTitleDisplayMode(.inline)
    }
    
    private func preschool(_ text: String) -> String {
        switch text {
        case "なぜ？と考える": "なぜ？って かんがえる"
        case "本当にそう？と疑う": "ほんとう？って みる"
        case "自分の考えを持つ": "じぶんで かんがえる"
        default: "ちがう みかたも みる"
        }
    }
    private var child: Bool { appSettings.ageMode == .preschool }
}
