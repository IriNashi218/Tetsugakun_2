import SwiftUI

struct AIAnalysisFeedbackView: View {
    let ageMode: AgeMode
    @Binding var selection: AIAnalysisFeedback
    var onRetry: () -> Void
    
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    private let choices: [AIAnalysisFeedback] = [.helpful, .notQuite, .retryRequested]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(ageMode == .preschool ? "このヒント どうだった？" : "このヒントはどうでしたか？")
                .font(.caption.bold())
            
            HStack(spacing: 7) {
                ForEach(choices, id: \.rawValue) { feedback in
                    Button {
                        selection = feedback
                        if feedback == .retryRequested {
                            onRetry()
                        }
                    } label: {
                        Text(feedback.displayName(for: ageMode))
                            .font(.caption)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .foregroundStyle(selection == feedback ? season.selectedTextColor : season.surfaceSecondaryTextColor)
                            .background(
                                selection == feedback ? season.choiceChipSelectedBackgroundColor : season.choiceChipBackgroundColor,
                                in: RoundedRectangle(cornerRadius: 10)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .foregroundStyle(season.surfacePrimaryTextColor)
        .padding(12)
        .background(Color(.secondarySystemBackground).opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
    
    private var season: ThoughtTreeSeason {
        seasonSelection.resolvedSeason
    }
}
