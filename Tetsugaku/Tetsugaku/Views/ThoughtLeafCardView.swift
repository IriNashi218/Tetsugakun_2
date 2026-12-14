import SwiftUI

//考えの木と記録
struct ThoughtTreeRecordLink: Identifiable, Hashable {
    let reference: ThoughtTreeRecordReference
    let title: String
    let kindLabel: String
    let isFruit: Bool
    
    var id: String {
        let source: String
        switch reference {
        case .session(let id): source = "session-\(id.uuidString)"
        case .definition(let id): source = "definition-\(id.uuidString)"
        }
        return "\(isFruit ? "fruit" : "leaf")-\(source)"
    }
}

//木から開いて変化をみる
struct ThoughtLeafCardView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    let record: ThoughtTreeRecordLink
    let session: ThinkingSession?
    let definition: DefinitionEntry?
    let treeTitle: String
    let onClimb: ([String]) -> Void
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var child: Bool { appSettings.ageMode == .preschool }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                summaryCard
                if !steps.isEmpty {
                    Button {
                        onClimb(steps)
                        dismiss()
                    } label: {
                        Label(child ? "かんがえの かいだんを のぼる" : "考えの階段を登る", systemImage: "stairs")
                            .font(.headline)
                            .foregroundStyle(season.buttonTextColor)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(season.buttonBackgroundColor, in: RoundedRectangle(cornerRadius: 16))
                    }
                }
                connectionDiagram
                compactDetails
                detailLink
                Button(child ? "きへ もどる" : "木に戻る") { dismiss() }
                    .font(.headline)
                    .foregroundStyle(season.buttonTextColor)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(season.buttonBackgroundColor, in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(16)
        }
        .seasonalAppBackground()
        .navigationTitle(child ? "かんがえカード" : "考えカード")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(record.isFruit && child ? "たいせつな み" : record.kindLabel,
                      systemImage: record.isFruit ? "circle.fill" : "leaf.fill")
                .font(.caption.bold())
                .foregroundStyle(season.cardAccessoryColor)
                Spacer()
                Text(displayDate.formatted(date: child ? .numeric : .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(season.cardSecondaryTextColor)
            }
            Text(themeTitle)
                .font(.title2.bold())
                .foregroundStyle(season.cardPrimaryTextColor)
            Text(record.title)
                .font(.body.weight(.medium))
                .foregroundStyle(season.cardSecondaryTextColor)
                .lineLimit(4)
            Label(treeTitle, systemImage: "tree.fill")
                .font(.caption.bold())
                .foregroundStyle(season.cardAccessoryColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(season.cardAccessoryColor.opacity(0.28)))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 5)
    }
    
    private var connectionDiagram: some View {
        ThoughtFlowDiagram(
            title: child ? "かんがえの つながり" : "考えのつながり",
            nodes: nodes,
            footer: session?.startedUndecided == true ? (child ? "きになることも のこせるよ。" : "答えが決まらなくても、考えた道筋を残せます。") : (child ? "かんがえが、やじるしで つながっているよ。" : "丸は考え、矢印は変化です。")
        )
    }
    
    @ViewBuilder private var compactDetails: some View {
        if let session {
            HStack(alignment: .top, spacing: 10) {
                if let reflection = session.valueReflection {
                    miniCard(child ? "たいせつなこと" : "大切なこと", value: reflection.label(child: child))
                } else if session.startedUndecided {
                    miniCard(child ? "いまの きもち" : "今の状態", value: session.progressTitle)
                } else {
                    miniCard(child ? "まえの ヒント" : "当時の分析ヒント", value: firstNonEmpty(session.rootValueText, session.rootAssumptionText))
                }
                miniCard(session.startedUndecided ? (child ? "かんがえたこと" : "考えたこと・気づき") : (child ? "かわったこと" : "変わったところ"), value: firstNonEmpty(session.changedPoint, session.noticedPoint))
            }
        } else if let definition {
            HStack(alignment: .top, spacing: 10) {
                miniCard(child ? "はじめの いみ" : "最初の定義", value: definition.firstDefinition)
                miniCard(child ? "いまの いみ" : "今の定義", value: definition.revisedDefinition)
            }
        }
    }
    
    private func miniCard(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.caption.bold()).foregroundStyle(season.cardAccessoryColor)
            Text(value.isEmpty ? (child ? "まだ ないよ" : "記録なし") : value)
                .font(.caption)
                .foregroundStyle(season.cardSecondaryTextColor)
                .lineLimit(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 16))
    }
    
    @ViewBuilder private var detailLink: some View {
        if let session {
            NavigationLink { AnswerDetailView(session: session) } label: { detailLinkLabel }
        } else if let definition {
            NavigationLink { DefinitionDetailView(definition: definition) } label: { detailLinkLabel }
        }
    }
    
    private var detailLinkLabel: some View {
        Label(child ? "もうすこし みる" : "もう少し見る", systemImage: "arrow.right.circle.fill")
            .font(.headline)
            .foregroundStyle(season.subButtonTextColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(season.subButtonBackgroundColor, in: RoundedRectangle(cornerRadius: 16))
    }
    
    private var themeTitle: String {
        session?.themeTitle ?? definition?.word ?? (child ? "かんがえ" : "考え")
    }
    
    private var displayDate: Date { session?.updatedAt ?? definition?.updatedAt ?? Date() }
    
    // 自分が残した内容だけを、考えた順にたどる。
    private var steps: [String] {
        let values: [String]
        if let session {
            let unchanged = ["大きく変わったところはありません。", "おおきく かわったところは ありません。"]
            values = [
                session.firstThought, session.reason
            ] + (session.dialogue ?? []).map(\.reply) + [
                unchanged.contains(session.changedPoint) ? "" : session.changedPoint,
                session.hasNoticedPoint ? session.noticedPoint : "",
                session.finalThought, session.discoveredValue ?? ""
            ]
        } else if let definition {
            values = [
                definition.firstDefinition,
                firstNonEmpty(definition.selectedChoice, definition.exampleText),
                definition.reasonText, definition.conflictAnswer, definition.revisedDefinition
            ]
        } else {
            return []
        }
        return values.reduce(into: [String]()) { steps, value in
            let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.isEmpty && steps.last != text { steps.append(text) }
        }
    }

    private var nodes: [ThoughtFlowNode] {
        if let session {
            let nodes: [ThoughtFlowNode] = [
                .init(id: "question", title: child ? "とい" : "問い", text: session.themeQuestion, icon: "questionmark", arrowLabel: child ? "えらんだ" : "選んだ"),
                .init(id: "first", title: session.startedUndecided ? (child ? "はじめ" : "最初の状態") : (child ? "はじめ" : "最初の考え"), text: session.firstThought, icon: "lightbulb", arrowLabel: session.startedUndecided ? (child ? "きになる" : "気になる") : (child ? "ささえた" : "支えた")),
                .init(id: "reason", title: session.startedUndecided ? (child ? "きになること" : "気になっていたこと") : (child ? "りゆう" : "理由"), text: session.reason, icon: "text.bubble", arrowLabel: child ? "ひろげた" : "広げた"),
                .init(id: "view", title: child ? "べつの みかた" : "別の見方", text: firstNonEmpty(session.differentViewText, session.oppositeViewText), icon: "arrow.triangle.branch", arrowLabel: session.startedUndecided ? (child ? "のこした" : "残した") : (child ? "かわった" : "変わった")),
                .init(id: "now", title: session.startedUndecided ? session.progressTitle : (child ? "いま" : "今の考え"), text: session.currentThought, icon: "sparkles")
            ]
            return nodes.filter { $0.id != "reason" || !$0.text.isEmpty }
        }
        let first = definition?.firstDefinition ?? ""
        let current = definition.map { $0.revisedDefinition.isEmpty ? $0.firstDefinition : $0.revisedDefinition } ?? ""
        return [
            .init(id: "word", title: child ? "ことば" : "言葉", text: definition?.word ?? "", icon: "textformat", arrowLabel: child ? "かんがえた" : "考えた"),
            .init(id: "first", title: child ? "はじめの いみ" : "最初の意味", text: first, icon: "pencil", arrowLabel: child ? "みなおした" : "見直した"),
            .init(id: "now", title: child ? "いまの いみ" : "今の意味", text: current, icon: "checkmark.circle")
        ]
    }
    
    private func firstNonEmpty(_ values: String...) -> String {
        values.first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } ?? ""
    }
}
