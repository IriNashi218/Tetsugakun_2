import SwiftUI

//定義見返す
struct DefinitionWordHistoryView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    let word: String
    let definitions: [DefinitionEntry]
    
    private var ordered: [DefinitionEntry] {
        definitions.sorted { $0.updatedAt < $1.updatedAt }
    }
    
    var body: some View {
        List {
            ForEach(Array(ordered.enumerated()), id: \.element.id) { index, definition in
                VStack(alignment: .leading, spacing: 10) {
                    NavigationLink {
                        DefinitionDetailView(definition: definition)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(definition.updatedAt.formatted(date: copy.isPreschool ? .numeric : .long, time: .omitted))
                                .font(.headline)
                            Text(definition.revisedDefinition)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    
                    if index > 0 {
                        NavigationLink {
                            DefinitionComparisonView(previousDefinition: ordered[index - 1], currentDefinition: definition)
                        } label: {
                            Label(copy.text("前の定義と比べる", preschool: "まえの いみと くらべる"), systemImage: "arrow.left.arrow.right")
                                .font(.subheadline.bold())
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(.purple)
                    }
                }
                .padding(.vertical, 5)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .navigationTitle(word)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
}
