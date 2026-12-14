import SwiftUI

//考え変化比べる
struct ThoughtComparisonView: View {
    let previousSession: ThinkingSession
    let currentSession: ThinkingSession
    
    private var child: Bool { currentSession.ageMode == .preschool }
    private var copy: AgeModeTextProvider { (currentSession.ageMode ?? .adult).uiText }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(currentSession.themeTitle)
                        .font(.title2.bold())
                    Text(copy.text(
                        "考えが変わることは、まちがいではありません。新しい見方を知ったしるしです。",
                        preschool: "かんがえが かわるのは、わるいことじゃないよ。"
                    ))
                    .foregroundStyle(.secondary)
                }
                
                dates
                comparisonSection(
                    title: copy.text("最初の考え", preschool: "はじめの かんがえ"),
                    previous: previousSession.firstThought,
                    current: currentSession.firstThought
                )
                comparisonSection(
                    title: copy.text("最後の考え", preschool: "さいごの かんがえ"),
                    previous: previousSession.currentThought,
                    current: currentSession.currentThought
                )
                SectionCard(title: copy.text("変わったところ", preschool: "かわった ところ")) {
                    valueText(currentSession.changedPoint)
                }
                SectionCard(title: copy.text("気づいたこと", preschool: "きづいた こと")) {
                    valueText(currentSession.noticedPoint)
                }
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(copy.text("考えの比較", preschool: "かんがえを くらべる"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var dates: some View {
        HStack(spacing: 12) {
            dateCard(title: copy.text("前回", preschool: "まえ"), date: previousSession.updatedAt)
            Image(systemName: "arrow.right")
                .foregroundStyle(.secondary)
            dateCard(title: copy.text("今回", preschool: "こんかい"), date: currentSession.updatedAt)
        }
    }
    
    private func dateCard(title: String, date: Date) -> some View {
        VStack(spacing: 5) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(date.formatted(date: child ? .numeric : .abbreviated, time: .omitted))
                .font(.subheadline.bold())
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
    
    private func comparisonSection(title: String, previous: String, current: String) -> some View {
        SectionCard(title: title) {
            VStack(alignment: .leading, spacing: 14) {
                comparisonValue(label: copy.text("前回", preschool: "まえ"), text: previous, color: .blue)
                Divider()
                comparisonValue(label: copy.text("今回", preschool: "こんかい"), text: current, color: .orange)
            }
        }
    }
    
    private func comparisonValue(label: String, text: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(color)
            valueText(text)
        }
    }
    
    private func valueText(_ text: String) -> some View {
        Text(text.isEmpty ? copy.text("記録なし", preschool: "まだ ないよ") : text)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
