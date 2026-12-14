import SwiftUI

//月ごとのテーマ見返す
struct PastThemePlazaListView: View {
    @EnvironmentObject private var postStore: MyPhilosophyPostStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    private var child: Bool { appSettings.ageMode == .preschool }
    private var currentMonthKey: String { MonthlyThemeProvider.monthKey() }
    
    private var pastPlazas: [PastThemePlaza] {
        let monthKeys = Set(postStore.posts.compactMap { post -> String? in
            guard post.postType == .thinkingSession,
                  post.monthKey != currentMonthKey,
                  post.ageMode == nil || post.ageMode == appSettings.ageMode,
                  let theme = MonthlyThemeProvider.theme(for: appSettings.ageMode, monthKey: post.monthKey),
                  post.themeTitle == theme.title else { return nil }
            return post.monthKey
        })
        
        return monthKeys.compactMap { key in
            MonthlyThemeProvider.theme(for: appSettings.ageMode, monthKey: key).map {
                PastThemePlaza(monthKey: key, theme: $0)
            }
        }
        .sorted { $0.monthKey > $1.monthKey }
    }
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if pastPlazas.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.largeTitle)
                            .foregroundStyle(.indigo)
                        Text(child ? "まえの テーマは まだ ないよ" : "過去のテーマ広場はまだありません。")
                            .font(.headline)
                        Text(child ? "つきが かわっても、のこした かんがえは ここで みられるよ。" : "月が変わると、以前のテーマと投稿をここで見返せます。")
                            .font(.subheadline)
                            .foregroundStyle(season.cardSecondaryTextColor)
                            .multilineTextAlignment(.center)
                    }
                    .foregroundStyle(season.cardPrimaryTextColor)
                    .frame(maxWidth: .infinity)
                    .padding(28)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 22))
                } else {
                    ForEach(pastPlazas) { plaza in
                        NavigationLink {
                            PastThemePlazaView(theme: plaza.theme, monthKey: plaza.monthKey)
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "calendar")
                                    .font(.title2)
                                    .foregroundStyle(.indigo)
                                    .frame(width: 48, height: 48)
                                    .background(Color.indigo.opacity(0.12), in: Circle())
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(MonthlyThemeProvider.displayMonth(plaza.monthKey, preschool: child))
                                        .font(.caption.bold())
                                        .foregroundStyle(.indigo)
                                    Text(plaza.theme.title)
                                        .font(.headline)
                                        .foregroundStyle(season.cardPrimaryTextColor)
                                        .multilineTextAlignment(.leading)
                                        .lineLimit(nil)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(season.cardSecondaryTextColor)
                            }
                            .foregroundStyle(season.cardPrimaryTextColor)
                            .padding(16)
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(child ? "これまでの テーマ" : "これまでのテーマ広場")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

struct PastThemePlazaView: View {
    let theme: PhilosophyTheme
    let monthKey: String
    
    var body: some View {
        TimelineView(theme: theme, monthKey: monthKey, isPast: true)
    }
}

private struct PastThemePlaza: Identifiable {
    let monthKey: String
    let theme: PhilosophyTheme
    var id: String { "\(monthKey)-\(theme.id)" }
}
