import SwiftUI

//考えの流れ図
struct ThoughtMapView: View {
    let session: ThinkingSession
    
    private var nodes: [ThoughtMapNode] {
        var result = [
            ThoughtMapNode(title: child ? "テーマ" : "テーマ", text: session.themeTitle, icon: "questionmark.bubble.fill", color: .indigo),
            ThoughtMapNode(title: initialThoughtTitle, text: initialThoughtText, icon: "1.circle.fill", color: .blue)
        ]
        if !session.reason.isEmpty {
            result.append(ThoughtMapNode(title: session.startedUndecided ? (child ? "きになること" : "気になっていたこと") : (child ? "どうして？" : "理由"), text: session.reason, icon: "text.bubble.fill", color: .teal))
        }
        for turn in session.dialogue ?? [] where !turn.reply.isEmpty {
            result.append(ThoughtMapNode(title: turn.question, text: turn.reply, icon: "bubble.left", color: .teal))
        }
        if session.valueReflection == nil && !session.startedUndecided && (!session.rootValueText.isEmpty || !session.rootAssumptionText.isEmpty) {
            result.append(ThoughtMapNode(title: child ? "まえの ヒント" : "当時の分析ヒント", text: [session.rootValueText, session.rootAssumptionText].filter { !$0.isEmpty }.joined(separator: "\n"), icon: "tree.fill", color: .brown))
        }
        result.append(contentsOf: [

            ThoughtMapNode(title: child ? "べつの みかた" : "別の見方", text: [session.differentViewText, session.oppositeViewText].filter { !$0.isEmpty }.joined(separator: "\n"), icon: "arrow.triangle.branch", color: .orange),
            ThoughtMapNode(title: session.startedUndecided ? session.progressTitle : (child ? "さいごの かんがえ" : "最後の考え"), text: session.currentThought, icon: "sparkles", color: .purple)
        ])
        if let reflection = session.valueReflection {
            result.append(ThoughtMapNode(title: child ? "たいせつなこと" : "大切なこと", text: reflection.label(child: child), icon: "leaf", color: .green))
        }
        return result
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SimpleHeaderView(
                    title: session.themeTitle,
                    subtitle: copy.text("考えが動いた道筋を振り返ります。", preschool: "かんがえた みちを みてみよう。"),
                    stepText: copy.step(session.startedUndecided ? 5 : 6, total: session.startedUndecided ? 5 : 6)
                )
                
                VStack(spacing: 8) {
                    ForEach(Array(nodes.enumerated()), id: \.offset) { index, node in
                        ThoughtMapNodeView(node: node)
                        if index < nodes.count - 1 {
                            Image(systemName: "arrow.down")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                if session.ageMode == .adult {
                    DisclosureGroup("圏論メモ") {
                        Text("圏論は、もの同士の関係や矢印に注目します。ここでは、問い・理由・価値観・考えの変化を矢印で表しています。")
                            .font(.caption).foregroundStyle(.secondary).padding(.top, 8)
                    }
                    .padding().background(Color.indigo.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(copy.text("考えのつながり", preschool: "かんがえの つながり"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var child: Bool { session.ageMode == .preschool }
    private var copy: AgeModeTextProvider { (session.ageMode ?? .adult).uiText }
    private var initialThoughtTitle: String {
        if session.startedUndecided { return copy.text("最初の状態", preschool: "はじめの きもち") }
        return session.selectedIntuition.isEmpty
        ? copy.text("最初の考え", preschool: "はじめの かんがえ")
        : copy.text("この問いへの最初の考え", preschool: "さいしょに えらんだ きもち")
    }
    private var initialThoughtText: String {
        session.confidenceLevel > 0 ? "\(session.firstThought)（\(child ? "じしん" : "自信") \(session.confidenceLevel) / 5）" : session.firstThought
    }
}

private struct ThoughtMapNode {
    let title: String
    let text: String
    let icon: String
    let color: Color
}

private struct ThoughtMapNodeView: View {
    let node: ThoughtMapNode
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: node.icon)
                .font(.title3)
                .foregroundStyle(node.color)
                .frame(width: 42, height: 42)
                .background(node.color.opacity(0.13))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 6) {
                Text(node.title).font(.headline).foregroundStyle(node.color)
                Text(node.text)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
