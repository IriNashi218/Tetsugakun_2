import SwiftUI

//哲学の広がり
struct PhilosophyTypeDiagramView: View {
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        VStack(spacing: 12) {
            Label("哲学", systemImage: "tree.fill")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(Color.accentColor)
                .clipShape(Capsule())
            
            Image(systemName: "arrow.down")
                .font(.title2.bold())
                .foregroundStyle(.secondary)
            
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(SampleData.philosophyTypes) { type in
                    VStack(spacing: 8) {
                        Image(systemName: type.symbol)
                            .font(.title2)
                        Text(type.title)
                            .font(.headline)
                        Text(type.question)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 130)
                    .padding(10)
                    .background(typeColor(type.colorName).opacity(0.16))
                    .foregroundStyle(typeColor(type.colorName))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("哲学から6種類の問いへ枝分かれする図")
    }
    
    private func typeColor(_ name: String) -> Color {
        switch name {
        case "pink": .pink
        case "blue": .blue
        case "purple": .purple
        case "orange": .orange
        case "green": .green
        default: .yellow
        }
    }
}
