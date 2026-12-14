import SwiftUI

//最近の考え見返す
struct RecentThinkingSessionsView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    
    var body: some View {
        Group {
            if sessionStore.sessions.isEmpty {
                emptyView
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(sessionStore.sessions.sorted(by: { $0.updatedAt > $1.updatedAt })) { session in
                            ThinkingSessionShelfCard(session: session, showsFavoriteButton: false)
                        }
                    }
                    .padding()
                }
                .screenBackground()
            }
        }
        .navigationTitle(copy.text("最近考えたこと", preschool: "さいきんの かんがえ"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var emptyView: some View {
        ContentUnavailableView(
            copy.text("まだ考えは保存されていません。", preschool: "まだ ほぞんした かんがえは ないよ。"),
            systemImage: "books.vertical",
            description: Text(copy.text("考えたあとに、ここで見返せます。", preschool: "かいたら ここで みられるよ。"))
        )
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
}

//お気に入り見返す
struct FavoriteThinkingSessionsView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    
    private var favorites: [ThinkingSession] {
        sessionStore.sessions
            .filter(\.isFavorite)
            .sorted { $0.updatedAt > $1.updatedAt }
    }
    
    var body: some View {
        Group {
            if favorites.isEmpty {
                ContentUnavailableView(
                    copy.text("お気に入りはまだありません", preschool: "おきにいりは まだ ないよ"),
                    systemImage: "star",
                    description: Text(copy.text("大切にしたい考えを、お気に入りに残せます。", preschool: "たいせつな かんがえを のこせるよ。"))
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(favorites) { session in
                            ThinkingSessionShelfCard(session: session, showsFavoriteButton: true)
                        }
                    }
                    .padding()
                }
                .screenBackground()
            }
        }
        .navigationTitle(copy.text("お気に入り", preschool: "おきにいり"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
}

//テーマごとに見る
struct ThemeShelfView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let onlyRepeatedThemes: Bool
    
    private var themes: [(title: String, sessions: [ThinkingSession])] {
        sessionStore.sessionsGroupedByTheme()
            .filter { !onlyRepeatedThemes || $0.value.count > 1 }
            .map { (title: $0.key, sessions: $0.value) }
            .sorted {
                ($0.sessions.last?.updatedAt ?? .distantPast) >
                ($1.sessions.last?.updatedAt ?? .distantPast)
            }
    }
    
    var body: some View {
        Group {
            if themes.isEmpty {
                ContentUnavailableView(
                    onlyRepeatedThemes
                    ? copy.text("考えが変わったテーマはまだありません", preschool: "かわった かんがえは まだ ないよ")
                    : copy.text("テーマはまだありません", preschool: "といは まだ ないよ"),
                    systemImage: onlyRepeatedThemes ? "arrow.triangle.2.circlepath" : "books.vertical",
                    description: Text(onlyRepeatedThemes
                                      ? copy.text("同じテーマをもう一度考えると、ここに成長の記録が並びます。", preschool: "おなじ といを もういちど かんがえると ここに ならぶよ。")
                                      : copy.text("保存した考えをテーマごとにまとめて見られます。", preschool: "かんがえを といごとに みられるよ。"))
                )
            } else {
                List(themes, id: \.title) { theme in
                    NavigationLink {
                        ThemeHistoryView(themeTitle: theme.title, sessions: theme.sessions)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(theme.title).font(.headline).foregroundStyle(season.cardPrimaryTextColor)
                            Text(copy.text("\(theme.sessions.count)回の記録", preschool: "\(theme.sessions.count)かい かんがえたよ"))
                                .font(.caption)
                                .foregroundStyle(season.cardSecondaryTextColor)
                            if onlyRepeatedThemes {
                                Label(copy.text("変化を比べられます", preschool: "かわった ところを みられるよ"), systemImage: "arrow.left.arrow.right")
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .listRowBackground(season.contentCardBackgroundColor.opacity(0.94))
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle(onlyRepeatedThemes
                         ? copy.text("考えが変わったテーマ", preschool: "かわった かんがえ")
                         : copy.text("テーマ別に見る", preschool: "といごとに みる"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

//考えた記録カード
private struct ThinkingSessionShelfCard: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    let session: ThinkingSession
    let showsFavoriteButton: Bool
    
    private var displayedSession: ThinkingSession {
        sessionStore.sessions.first(where: { $0.id == session.id }) ?? session
    }
    private var copy: AgeModeTextProvider { (displayedSession.ageMode ?? .adult).uiText }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            NavigationLink {
                AnswerDetailView(session: displayedSession)
            } label: {
                CompactRecordCardView(
                    title: displayedSession.themeTitle,
                    date: displayedSession.updatedAt,
                    summary: displayedSession.finalThought.isEmpty ? displayedSession.firstThought : displayedSession.finalThought,
                    badge: displayedSession.ageMode?.displayName,
                    icon: "bubble.left.fill",
                    color: .blue,
                    preschool: copy.isPreschool
                )
            }
            .buttonStyle(.plain)
            
            if showsFavoriteButton {
                Divider()
                Button {
                    try? sessionStore.toggleFavorite(for: displayedSession)
                } label: {
                    Label(
                        displayedSession.isFavorite
                        ? copy.text("お気に入り", preschool: "おきにいり")
                        : copy.text("お気に入りにする", preschool: "おきにいりに する"),
                        systemImage: displayedSession.isFavorite ? "star.fill" : "star"
                    )
                    .font(.subheadline.bold())
                }
                .tint(displayedSession.isFavorite ? .yellow : .accentColor)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(showsFavoriteButton ? 14 : 0)
        .background(showsFavoriteButton ? Color(.secondarySystemBackground) : .clear)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    private func thoughtRow(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption.bold()).foregroundStyle(.secondary)
            Text(text.isEmpty ? copy.text("記録なし", preschool: "まだ ないよ") : text)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineLimit(2)
        }
    }
}

struct StillThinkingSessionsView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic

    private var sessions: [ThinkingSession] {
        sessionStore.sessions.filter { $0.isStillThinking || $0.valueReflection == .exploring }.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        Group {
            if sessions.isEmpty {
                ContentUnavailableView(
                    copy.emptyTitle,
                    systemImage: "hourglass",
                    description: Text(copy.emptyMessage)
                )
            } else {
                List(sessions) { session in
                    NavigationLink {
                        StillThinkingDetailView(session: session)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(session.themeTitle)
                                .font(.headline)
                                .foregroundStyle(season.cardPrimaryTextColor)
                            Text(session.createdAt.formatted(date: .numeric, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(season.cardMutedTextColor)
                            Text(remainingQuestion(for: session))
                                .font(.subheadline)
                                .foregroundStyle(season.cardSecondaryTextColor)
                                .lineLimit(3)
                        }
                        .padding(.vertical, 8)
                    }
                    .listRowBackground(season.contentCardBackgroundColor.opacity(0.94))
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .screenBackground()
        .navigationTitle(copy.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var copy: StillThinkingCopy { StillThinkingCopy(ageMode: appSettings.ageMode) }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }

    private func remainingQuestion(for session: ThinkingSession) -> String {
        let finalThought = session.finalThought.trimmingCharacters(in: .whitespacesAndNewlines)
        if !finalThought.isEmpty && !["まだ考え中", "まだかんがえちゅう"].contains(finalThought.filter { !$0.isWhitespace }) {
            return finalThought
        }
        let concern = session.reason.trimmingCharacters(in: .whitespacesAndNewlines)
        return concern.isEmpty ? copy.noQuestion : concern
    }
}

private struct StillThinkingDetailView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let session: ThinkingSession
    @State private var restartTheme: PhilosophyTheme?
    @State private var showsThinkingFlow = false

    var body: some View {
        AnswerDetailView(session: session)
            .safeAreaInset(edge: .bottom) {
                Button {
                    let ageMode = appSettings.ageMode
                    restartTheme = SampleData.themes.first { $0.id == session.themeId && $0.ageMode == ageMode }
                        ?? SampleData.themes.first { $0.title == session.themeTitle && $0.ageMode == ageMode }
                        ?? PhilosophyTheme.customQuestion(session.themeTitle, ageMode: ageMode)
                    showsThinkingFlow = restartTheme != nil
                } label: {
                    Text(StillThinkingCopy(ageMode: appSettings.ageMode).restart)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(SeasonalPrimaryButtonStyle())
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(seasonSelection.resolvedSeason.contentCardBackgroundColor)
            }
            .navigationDestination(isPresented: $showsThinkingFlow) {
                if let restartTheme {
                    OpinionInputView(theme: restartTheme)
                        .id(restartTheme.id)
                }
            }
    }
}

struct StillThinkingCopy {
    let ageMode: AgeMode

    private var text: (title: String, emptyTitle: String, emptyMessage: String, noQuestion: String, restart: String) {
        switch ageMode {
        case .preschool:
            return ("まだ かんがえちゅう", "まだ ないよ", "まだ わからない といを、ここで また みられるよ。", "まだ かんがえちゅうだよ。", "もういちど かんがえる")
        case .elementary:
            return ("まだ考え中の問い", "まだ考え中の記録はありません", "まだわからない問いを、あとから見返せるよ。", "まだ考え中です。", "もう一度考える")
        case .juniorHigh:
            return ("まだ考え中の問い", "まだ考え中の記録はありません", "疑問が残った問いを、ここからもう一度考えられます。", "疑問は書かれていません。まだ考え中の記録です。", "もう一度考える")
        case .adult:
            return ("まだ考え中の問い", "まだ考え中の記録はありません", "考え中として保存した問いを、見返して考え直せます。", "疑問の記入はありません。考え中として保存した記録です。", "もう一度考える")
        }
    }

    var title: String { text.title }
    var emptyTitle: String { text.emptyTitle }
    var emptyMessage: String { text.emptyMessage }
    var noQuestion: String { text.noQuestion }
    var restart: String { text.restart }
}
