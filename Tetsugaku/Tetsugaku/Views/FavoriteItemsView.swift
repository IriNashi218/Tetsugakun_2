import SwiftUI

//お気に入り
struct FavoriteItemsView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var definitionStore: DefinitionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    
    private var favoriteSessions: [ThinkingSession] {
        sessionStore.sessions
            .filter(\.isFavorite)
            .sorted { $0.updatedAt > $1.updatedAt }
    }
    
    private var favoriteDefinitions: [DefinitionEntry] {
        definitionStore.definitions
            .filter(\.isFavorite)
            .sorted { $0.updatedAt > $1.updatedAt }
    }
    
    private var hasFavorites: Bool {
        !favoriteSessions.isEmpty || !favoriteDefinitions.isEmpty
    }
    
    var body: some View {
        Group {
            if hasFavorites {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 22) {
                        favoriteSection(
                            title: copy.text("考えのお気に入り", preschool: "かんがえの おきにいり"),
                            icon: "bubble.left.and.text.bubble.right.fill",
                            isEmpty: favoriteSessions.isEmpty
                        ) {
                            ForEach(favoriteSessions) { session in
                                sessionCard(session)
                            }
                        }
                        
                        favoriteSection(
                            title: copy.text("ことばのお気に入り", preschool: "ことばの おきにいり"),
                            icon: "text.book.closed.fill",
                            isEmpty: favoriteDefinitions.isEmpty
                        ) {
                            ForEach(favoriteDefinitions) { definition in
                                definitionCard(definition)
                            }
                        }
                    }
                    .padding()
                }
                .screenBackground()
            } else {
                ContentUnavailableView(
                    copy.text("まだお気に入りはありません。", preschool: "まだ おきにいりは ないよ。"),
                    systemImage: "star",
                    description: Text(copy.text(
                        "大切にしたい考えやことばを、お気に入りに残せます。",
                        preschool: "たいせつな かんがえや ことばを のこせるよ。"
                    ))
                )
            }
        }
        .navigationTitle(copy.text("お気に入り", preschool: "おきにいり"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func favoriteSection<Content: View>(
        title: String,
        icon: String,
        isEmpty: Bool,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.title3.bold())
            if isEmpty {
                Text(copy.text("このお気に入りはまだありません。", preschool: "ここには まだ ないよ。"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                content()
            }
        }
    }
    
    private func sessionCard(_ session: ThinkingSession) -> some View {
        NavigationLink {
            AnswerDetailView(session: session)
        } label: {
            FavoriteItemCard(
                title: session.themeTitle,
                date: session.updatedAt,
                text: session.finalThought.isEmpty ? session.firstThought : session.finalThought,
                ageMode: session.ageMode,
                fallbackCopy: copy,
                color: .blue
            )
        }
        .buttonStyle(.plain)
    }
    
    private func definitionCard(_ definition: DefinitionEntry) -> some View {
        NavigationLink {
            DefinitionDetailView(definition: definition)
        } label: {
            FavoriteItemCard(
                title: definition.word,
                date: definition.updatedAt,
                text: definition.revisedDefinition.isEmpty ? definition.firstDefinition : definition.revisedDefinition,
                ageMode: definition.ageMode,
                fallbackCopy: copy,
                color: .pink
            )
        }
        .buttonStyle(.plain)
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
}

//お気に入り
private struct FavoriteItemCard: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let title: String
    let date: Date
    let text: String
    let ageMode: AgeMode?
    let fallbackCopy: AgeModeTextProvider
    let color: Color
    
    private var copy: AgeModeTextProvider { (ageMode ?? fallbackCopy.ageMode).uiText }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(.headline).foregroundStyle(season.cardPrimaryTextColor)
                Spacer()
                Image(systemName: "star.fill").foregroundStyle(.yellow)
            }
            Text(date.formatted(date: copy.isPreschool ? .numeric : .abbreviated, time: .omitted))
                .font(.caption)
                .foregroundStyle(season.cardSecondaryTextColor)
            Text(text.isEmpty ? copy.text("記録なし", preschool: "まだ ないよ") : text)
                .font(.subheadline)
                .foregroundStyle(season.cardPrimaryTextColor)
                .lineLimit(3)
            Label(
                ageMode?.displayName ?? copy.text("年代モードの記録なし", preschool: "もーどの きろく なし"),
                systemImage: "person.fill"
            )
            .font(.caption)
            .foregroundStyle(season.cardSecondaryTextColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 5)
                .padding(.vertical, 12)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}
