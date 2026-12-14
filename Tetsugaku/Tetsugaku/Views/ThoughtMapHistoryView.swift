import SwiftUI

//考えの流れ
struct ThoughtMapHistoryView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    
    var body: some View {
        Group {
            if sessionStore.sessions.isEmpty {
                ContentUnavailableView(
                    "まだマップがありません",
                    systemImage: "point.3.connected.trianglepath.dotted",
                    description: Text("問いについて考えを保存すると、ここに道筋が表示されます。")
                )
            } else {
                List(sessionStore.sessions) { session in
                    NavigationLink {
                        ThoughtMapView(session: session)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(session.themeTitle).font(.headline)
                            Text(session.updatedAt.formatted(date: .long, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 6)
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("考えのマップ")
        .navigationBarTitleDisplayMode(.inline)
    }
}
