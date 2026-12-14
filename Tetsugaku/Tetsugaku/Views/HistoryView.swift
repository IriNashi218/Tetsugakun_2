import SwiftUI

//考えの履歴一覧
struct HistoryView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    
    var body: some View {
        Group {
            if sessionStore.sessions.isEmpty {
                ContentUnavailableView(
                    copy.text("まだ考えは保存されていません。", preschool: "まだ ほぞんした かんがえは ないよ。"),
                    systemImage: "book.closed",
                    description: Text(copy.text("考えたあとに、ここで見返せます。", preschool: "かいたら ここで みられるよ。"))
                )
            } else {
                List(sessionStore.sessions) { session in
                    NavigationLink {
                        AnswerDetailView(session: session)
                    } label: {
                        VStack(alignment: .leading, spacing: 7) {
                            Text(session.themeTitle).font(.headline)
                            Text(session.themeQuestion)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                            HStack {
                                Text(session.updatedAt.formatted(date: session.ageMode == .preschool ? .numeric : .long, time: session.ageMode == .preschool ? .omitted : .shortened))
                                if let ageMode = session.ageMode {
                                    Text("・\(ageMode.displayName)")
                                }
                            }
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 6)
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle(copy.text("考えの履歴", preschool: "かんがえた こと"))
    }
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
}
