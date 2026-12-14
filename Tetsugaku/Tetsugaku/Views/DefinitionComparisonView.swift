import SwiftUI

//定義の変化
struct DefinitionComparisonView: View {
    let previousDefinition: DefinitionEntry
    let currentDefinition: DefinitionEntry
    
    private var copy: AgeModeTextProvider { (currentDefinition.ageMode ?? .adult).uiText }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(currentDefinition.word).font(.title.bold())
                Text(copy.text(
                    "ことばの意味が変わることは、考えが深まったしるしです。",
                    preschool: "ことばの いみが かわるのは、かんがえが そだった しるしだよ。"
                ))
                .foregroundStyle(.secondary)
                
                HStack(spacing: 12) {
                    dateCard(copy.text("前回", preschool: "まえ"), previousDefinition.updatedAt)
                    Image(systemName: "arrow.right").foregroundStyle(.secondary)
                    dateCard(copy.text("今回", preschool: "こんかい"), currentDefinition.updatedAt)
                }
                
                comparisonCard(
                    copy.text("最初の定義", preschool: "さいしょの いみ"),
                    previousDefinition.firstDefinition,
                    currentDefinition.firstDefinition
                )
                comparisonCard(
                    copy.text("見直した定義", preschool: "もういちど かんがえた いみ"),
                    previousDefinition.revisedDefinition,
                    currentDefinition.revisedDefinition
                )
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(copy.text("定義を比べる", preschool: "いみを くらべる"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func dateCard(_ title: String, _ date: Date) -> some View {
        VStack(spacing: 5) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(date.formatted(date: copy.isPreschool ? .numeric : .abbreviated, time: .omitted))
                .font(.subheadline.bold())
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
    
    private func comparisonCard(_ title: String, _ previous: String, _ current: String) -> some View {
        SectionCard(title: title) {
            comparisonText(copy.text("前回", preschool: "まえ"), previous, .blue)
            Divider()
            comparisonText(copy.text("今回", preschool: "こんかい"), current, .orange)
        }
    }
    
    private func comparisonText(_ label: String, _ text: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.caption.bold()).foregroundStyle(color)
            Text(text.isEmpty ? copy.text("記録なし", preschool: "まだ ないよ") : text)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
