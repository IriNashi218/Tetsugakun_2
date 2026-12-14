import SwiftUI

//考えの履歴
struct ThemeHistoryView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    let themeTitle: String
    let sessions: [ThinkingSession]
    
    private var orderedSessions: [ThinkingSession] {
        sessions.sorted { $0.updatedAt < $1.updatedAt }
    }
    
    var body: some View {
        List {
            Section {
                ForEach(Array(orderedSessions.enumerated()), id: \.element.id) { index, session in
                    VStack(alignment: .leading, spacing: 10) {
                        NavigationLink {
                            AnswerDetailView(session: session)
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(session.updatedAt.formatted(date: session.ageMode == .preschool ? .numeric : .long, time: .omitted))
                                    .font(.headline)
                                Text(session.currentThought)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                            .padding(.vertical, 4)
                        }
                        
                        if index > 0 {
                            NavigationLink {
                                ThoughtComparisonView(
                                    previousSession: orderedSessions[index - 1],
                                    currentSession: session
                                )
                            } label: {
                                Label(copy.text("前の考えと比べる", preschool: "まえの かんがえと くらべる"), systemImage: "arrow.left.arrow.right")
                                    .font(.subheadline.bold())
                            }
                            .buttonStyle(.borderless)
                            .foregroundStyle(.purple)
                        }
                    }
                    .padding(.vertical, 5)
                }
            } header: {
                Text(copy.text("保存した日", preschool: "かんがえた ひ"))
            } footer: {
                Text(copy.text(
                    "考えの変化は、新しい見方に出会った成長の記録です。",
                    preschool: "かんがえが かわるのは、せいちょうした しるしだよ。"
                ))
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .navigationTitle(themeTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
}
