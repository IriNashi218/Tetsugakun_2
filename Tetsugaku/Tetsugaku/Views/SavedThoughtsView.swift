import SwiftUI

//考えを振り返る
struct SavedThoughtsView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    
    var body: some View {
        Group {
            if sessionStore.sessions.isEmpty {
                ContentUnavailableView(
                    copy.text("まだ考えは保存されていません。", preschool: "まだ ほぞんした かんがえは ないよ。"),
                    systemImage: "quote.bubble",
                    description: Text(copy.text("考えたあとに、ここで見返せます。", preschool: "かいたら ここで みられるよ。"))
                )
            } else {
                List(sessionStore.sessions) { session in
                    NavigationLink {
                        AnswerDetailView(session: session)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(session.themeTitle)
                                .font(.caption.bold())
                                .foregroundStyle(.tint)
                            Text(session.currentThought)
                                .font(.headline)
                                .lineLimit(3)
                            Text(session.updatedAt.formatted(date: .long, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 7)
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle(copy.text("保存した考え", preschool: "ほぞんした かんがえ"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
}
