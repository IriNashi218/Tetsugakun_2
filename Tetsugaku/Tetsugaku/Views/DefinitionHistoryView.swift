import SwiftUI

//定義ラボ一覧
struct DefinitionHistoryView: View {
    @EnvironmentObject private var definitionStore: DefinitionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    private var groups: [(word: String, definitions: [DefinitionEntry])] {
        definitionStore.definitionsGroupedByWord()
            .map { (word: $0.key, definitions: $0.value) }
            .sorted { ($0.definitions.last?.updatedAt ?? .distantPast) > ($1.definitions.last?.updatedAt ?? .distantPast) }
    }
    private var favorites: [DefinitionEntry] {
        definitionStore.definitions.filter(\.isFavorite)
    }
    
    var body: some View {
        Group {
            if definitionStore.definitions.isEmpty {
                ContentUnavailableView(
                    copy.text("まだ定義は保存されていません。", preschool: "まだ ほぞんした ことばは ないよ。"),
                    systemImage: "text.book.closed",
                    description: Text(copy.text("ことばを考えたあとに、ここで見返せます。", preschool: "かいたら ここで みられるよ。"))
                )
            } else {
                List {
                    Section {
                        ForEach(definitionStore.definitions) { definition in
                            definitionLink(definition)
                                .listRowBackground(season.contentCardBackgroundColor.opacity(0.96))
                        }
                    } header: {
                        Text(copy.text("最近の定義", preschool: "さいきんの いみ"))
                            .foregroundStyle(season.primaryTextColor)
                    }
                    
                    Section {
                        ForEach(groups, id: \.word) { group in
                            NavigationLink {
                                DefinitionWordHistoryView(word: group.word, definitions: group.definitions)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(group.word).font(.headline).foregroundStyle(season.cardPrimaryTextColor)
                                    Text(copy.text("\(group.definitions.count)回の定義", preschool: "\(group.definitions.count)かい かんがえたよ"))
                                        .font(.caption).foregroundStyle(season.cardSecondaryTextColor)
                                }
                                .padding(.vertical, 5)
                            }
                            .listRowBackground(season.contentCardBackgroundColor.opacity(0.96))
                        }
                    } header: {
                        Text(copy.text("ことば別に見る", preschool: "ことばごとに みる"))
                            .foregroundStyle(season.primaryTextColor)
                    }
                    
                    Section {
                        if favorites.isEmpty {
                            Text(copy.text("大切にしたい定義を、お気に入りに残せます。", preschool: "たいせつな いみを のこせるよ。"))
                                .font(.subheadline).foregroundStyle(season.cardMutedTextColor)
                        } else {
                            ForEach(favorites) { definition in
                                definitionLink(definition)
                                    .listRowBackground(season.contentCardBackgroundColor.opacity(0.96))
                            }
                        }
                    } header: {
                        Label(copy.text("お気に入り", preschool: "おきにいり"), systemImage: "star.fill")
                            .foregroundStyle(season.primaryTextColor)
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle(copy.text("定義の記録", preschool: "ことばの これまで"))
        .navigationBarTitleDisplayMode(.inline)
        .screenBackground()
    }
    
    private func definitionLink(_ definition: DefinitionEntry) -> some View {
        NavigationLink {
            DefinitionDetailView(definition: definition)
        } label: {
            CompactRecordCardView(
                title: definition.word,
                date: definition.updatedAt,
                summary: definition.revisedDefinition.isEmpty ? definition.firstDefinition : definition.revisedDefinition,
                icon: definition.isFavorite ? "star.fill" : "star",
                color: definition.isFavorite ? .yellow : .secondary,
                preschool: copy.isPreschool
            )
        }
        .foregroundStyle(season.cardPrimaryTextColor)
        .tint(season.cardAccessoryColor)
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}
