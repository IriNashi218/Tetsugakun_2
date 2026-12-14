import SwiftUI

//定義ラボカード
struct DefinitionStepCard: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    let step: Int
    let title: String
    var prompt: String? = nil
    let placeholder: String
    @Binding var text: String
    
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(appSettings.ageMode.uiText.isPreschool ? "\(step)ばんめ" : "\(step)", systemImage: "\(step).circle.fill")
                .font(.caption.bold())
                .foregroundStyle(.tint)
            
            Text(title)
                .font(.headline)
            
            if let prompt {
                Text(prompt)
                    .font(.subheadline.weight(.semibold))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            
            TextEditor(text: $text)
                .seasonalSurfacePrimaryText()
                .frame(minHeight: 110)
                .padding(8)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(alignment: .topLeading) {
                    if text.isEmpty {
                        Text(placeholder)
                            .font(.subheadline)
                            .seasonalSurfaceSecondaryText()
                            .opacity(0.72)
                            .padding(14)
                            .allowsHitTesting(false)
                    }
                }
            VoiceInputButton(text: $text)
        }
        .seasonalSurfacePrimaryText()
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
