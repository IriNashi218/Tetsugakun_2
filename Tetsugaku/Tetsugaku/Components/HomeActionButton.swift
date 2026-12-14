import SwiftUI

/// ホーム画面アイコンカード
struct HomeActionButton<Destination: View>: View {
    let iconName: String
    let title: String
    let description: String
    let color: Color
    @ViewBuilder let destination: Destination
    
    var body: some View {
        NavigationLink(destination: destination) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: iconName)
                    .font(.title2)
                    .foregroundStyle(color)
                    .frame(width: 42, height: 42)
                    .background(color.opacity(0.13))
                    .clipShape(Circle())
                
                Spacer(minLength: 2)
                
                Text(title)
                    .font(.headline)
                    .seasonalPrimaryText()
                    .lineLimit(2)
                
                Text(description)
                    .font(.caption)
                    .seasonalSecondaryText()
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .leading)
            .padding(16)
            .background(color.opacity(0.08))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(color.opacity(0.12), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(description)
    }
}
