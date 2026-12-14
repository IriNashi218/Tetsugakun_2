import SwiftUI

//考えの流れ
struct ThoughtFlowNode: Identifiable {
    let id: String
    let title: String
    let text: String
    let icon: String
    let arrowLabel: String
    
    init(id: String, title: String, text: String, icon: String, arrowLabel: String = "") {
        self.id = id
        self.title = title
        self.text = text
        self.icon = icon
        self.arrowLabel = arrowLabel
    }
}

struct ThoughtFlowDiagram: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    let title: String
    let nodes: [ThoughtFlowNode]
    let footer: String?
    
    init(title: String, nodes: [ThoughtFlowNode], footer: String? = nil) {
        self.title = title
        self.nodes = nodes
        self.footer = footer
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: "point.3.connected.trianglepath.dotted")
                .font(.headline)
                .foregroundStyle(season.cardPrimaryTextColor)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(Array(nodes.enumerated()), id: \.element.id) { index, node in
                        nodeView(node, isCurrent: index == nodes.count - 1)
                        if index < nodes.count - 1 {
                            VStack(spacing: 2) {
                                Text(node.arrowLabel)
                                    .font(.system(size: 8, weight: .semibold))
                                    .lineLimit(1)
                                Image(systemName: "arrow.right")
                                    .font(.caption.bold())
                            }
                            .foregroundStyle(season.cardAccessoryColor)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            
            if let footer, !footer.isEmpty {
                Text(footer)
                    .font(.caption)
                    .foregroundStyle(season.cardSecondaryTextColor)
            }
        }
        .padding(16)
        .background(season.contentCardBackgroundColor.opacity(0.96), in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(season.cardAccessoryColor.opacity(0.18)))
    }
    
    private func nodeView(_ node: ThoughtFlowNode, isCurrent: Bool) -> some View {
        VStack(spacing: 6) {
            Circle()
                .fill(isCurrent ? season.selectedBackgroundColor : season.subButtonBackgroundColor)
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: node.icon)
                        .font(.caption.bold())
                        .foregroundStyle(season.cardPrimaryTextColor)
                )
                .shadow(color: season.cardAccessoryColor.opacity(isCurrent ? 0.20 : 0.08), radius: 5, y: 2)
            Text(node.title)
                .font(.caption2.bold())
                .foregroundStyle(season.cardPrimaryTextColor)
            Text(node.text.isEmpty ? "…" : node.text)
                .font(.system(size: 9))
                .foregroundStyle(season.cardSecondaryTextColor)
                .lineLimit(2)
                .frame(width: 88, alignment: .top)
                .frame(minHeight: 24, alignment: .top)
        }
        .frame(width: 92)
    }
}
