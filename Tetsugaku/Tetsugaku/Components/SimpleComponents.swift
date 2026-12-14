import SwiftUI

// MARK: - 進行状況
struct ThinkingStepProgressView: View {
    let currentStep: Int
    let ageMode: AgeMode
    var skipsRoot = false
    
    private var steps: [(icon: String, standard: String, preschool: String)] {
        let values = [
            ("pencil", "自分の考え", "じぶん"),
            ("questionmark.bubble", "深める", "とい"),
            ("rectangle.3.group.fill", "別の見方", "べつの みかた"),
            ("checkmark.bubble.fill", "AIを疑う", "たしかめる"),
            ("arrow.triangle.2.circlepath", "振り返り", "ふりかえり"),
            ("checkmark.circle.fill", "保存", "ほぞん")
        ]
        return skipsRoot ? values.enumerated().filter { $0.offset != 1 }.map(\.element) : values
    }
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    let number = skipsRoot && index > 0 ? index + 2 : index + 1
                    VStack(spacing: 5) {
                        ZStack {
                            Circle()
                                .fill(number == currentStep ? Color.accentColor : Color.accentColor.opacity(0.10))
                                .frame(width: 34, height: 34)
                            Image(systemName: step.icon)
                                .font(.caption.bold())
                                .foregroundStyle(number == currentStep ? .white : Color.accentColor.opacity(0.55))
                        }
                        Text(ageMode == .preschool ? step.preschool : step.standard)
                            .font(.system(size: 9, weight: number == currentStep ? .bold : .regular))
                            .modifier(number == currentStep
                                      ? SeasonalStepTextModifier(role: .selected)
                                      : SeasonalStepTextModifier(role: .unselected))
                            .lineLimit(1)
                    }
                    .frame(width: ageMode == .preschool ? 62 : 54)
                    
                    if index < steps.count - 1 {
                        Capsule()
                            .fill(Color.accentColor.opacity(number < currentStep ? 0.35 : 0.10))
                            .frame(width: 12, height: 2)
                            .offset(y: -8)
                    }
                }
            }
            .padding(.horizontal, 2)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(ageMode == .preschool ? "\(skipsRoot && currentStep > 2 ? currentStep - 1 : currentStep)ばんめ" : "\(steps.count)段階のうち\(skipsRoot && currentStep > 2 ? currentStep - 1 : currentStep)番目")
    }
}

// MARK: - 見出しとカード
struct SimpleHeaderView: View {
    let title: String
    let subtitle: String
    var stepText: String? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let stepText {
                Text(stepText.uppercased())
                    .font(.caption.bold())
                    .foregroundStyle(.tint)
            }
            Text(title)
                .font(.title2.bold())
            Text(subtitle)
                .font(.subheadline)
                .seasonalSecondaryText()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CurrentQuestionCard: View {
    let question: String
    let ageMode: AgeMode
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "questionmark.bubble.fill")
                .font(.title3)
                .foregroundStyle(seasonSelection.resolvedSeason.accentColor)
            VStack(alignment: .leading, spacing: 3) {
                Text(ageMode == .preschool ? "いまの とい" : "いま考えている問い")
                    .font(.caption)
                    .foregroundStyle(seasonSelection.resolvedSeason.surfaceSecondaryTextColor)
                Text(question).font(.headline).lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(seasonSelection.resolvedSeason.surfacePrimaryTextColor)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(seasonSelection.resolvedSeason.subAccentColor.opacity(0.58))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct SeasonalStepTextModifier: ViewModifier {
    enum Role { case selected, unselected }
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let role: Role
    
    func body(content: Content) -> some View {
        content.foregroundStyle(
            role == .selected
            ? seasonSelection.resolvedSeason.primaryTextColor
            : seasonSelection.resolvedSeason.secondaryTextColor.opacity(0.62)
        )
    }
}

struct SimpleCardView<Content: View>: View {
    let title: String
    let iconName: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: iconName)
                .font(.headline)
                .foregroundStyle(.tint)
            content
                .font(.body)
        }
        .seasonalSurfacePrimaryText()
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct CompactRecordCardView: View {
    let title: String
    let date: Date
    let summary: String
    var badge: String? = nil
    var icon: String = "book.closed.fill"
    var color: Color = .accentColor
    var preschool = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline) {
                    Text(title).font(.headline).lineLimit(1)
                    Spacer()
                    Text(date.formatted(date: preschool ? .numeric : .abbreviated, time: .omitted))
                        .font(.caption2).seasonalSurfaceSecondaryText().opacity(0.72)
                }
                Text(summary)
                    .font(.subheadline)
                    .seasonalSurfaceSecondaryText()
                    .lineLimit(2)
                if let badge {
                    Text(badge).font(.caption2).seasonalSurfaceSecondaryText().opacity(0.72)
                }
            }
        }
        .seasonalSurfacePrimaryText()
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - ボタン
struct PrimaryActionButton: View {
    let title: String
    let iconName: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Label(title, systemImage: iconName)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
        }
        .buttonStyle(SeasonalPrimaryButtonStyle())
        .controlSize(.large)
    }
}

struct SecondaryActionButton: View {
    let title: String
    let iconName: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Label(title, systemImage: iconName)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(SeasonalSecondaryButtonStyle())
        .controlSize(.large)
    }
}
