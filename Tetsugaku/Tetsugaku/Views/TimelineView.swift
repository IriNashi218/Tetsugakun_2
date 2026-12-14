import SwiftUI

//広場
struct TimelineView: View {
    @EnvironmentObject private var postStore: MyPhilosophyPostStore
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @State private var mode: PlazaMode = .similar
    @State private var showsAllOwnPosts = false
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    private let themeOverride: PhilosophyTheme?
    private let monthKeyOverride: String?
    private let isPastPlaza: Bool
    
    init(showMyPosts: Bool = false, includeHidden: Bool = false) {
        themeOverride = nil
        monthKeyOverride = nil
        isPastPlaza = false
        _mode = State(initialValue: showMyPosts ? .mine : .similar)
        _showsAllOwnPosts = State(initialValue: includeHidden)
    }
    
    init(theme: PhilosophyTheme, monthKey: String, isPast: Bool = true) {
        themeOverride = theme
        monthKeyOverride = monthKey
        isPastPlaza = isPast
        _mode = State(initialValue: .similar)
        _showsAllOwnPosts = State(initialValue: false)
    }
    
    private enum PlazaMode: String, CaseIterable, Identifiable {
        case similar, different, philosophers, mine
        var id: String { rawValue }
        func title(child: Bool) -> String {
            switch self {
            case .similar: child ? "ちかい" : "近い考え"
            case .different: child ? "ちがう" : "違う見方"
            case .philosophers: child ? "かんがえた ひと" : "哲学者の視点"
            case .mine: child ? "わたし" : "自分の投稿"
            }
        }
        var icon: String {
            switch self {
            case .similar: "equal.circle.fill"
            case .different: "arrow.left.arrow.right.circle.fill"
            case .philosophers: "person.crop.circle.badge.questionmark"
            case .mine: "person.crop.circle.fill"
            }
        }
        private var colorIndex: Int {
            switch self {
            case .similar: 0
            case .different: 1
            case .philosophers: 2
            case .mine: 3
            }
        }
        func color(for season: ThoughtTreeSeason) -> Color {
            season.plazaTabColors[colorIndex]
        }
        
        func imageName(for season: ThoughtTreeSeason) -> String {
            switch self {
            case .similar: season.plazaSimilarIconName
            case .different: season.plazaDifferentIconName
            case .philosophers: season.plazaPhilosopherIconName
            case .mine: season.plazaSelfIconName
            }
        }
    }
    
    private var child: Bool { appSettings.ageMode == .preschool }
    private var monthlyTheme: PhilosophyTheme { themeOverride ?? MonthlyThemeProvider.theme(for: appSettings.ageMode) }
    private var plazaMonthKey: String { monthKeyOverride ?? MonthlyThemeProvider.monthKey() }
    private var candidatePosts: [MyPhilosophyPost] {
        let source = showsAllOwnPosts ? postStore.myPosts : postStore.visiblePosts
        return source.filter { $0.monthKey == plazaMonthKey && $0.themeTitle == monthlyTheme.title }
    }
    private var classifier: TimelineClassifier {
        TimelineClassifier(samples: TimelineSampleThoughts.thoughts(for: monthlyTheme, child: child), posts: candidatePosts, child: child)
    }
    private var ownPosts: [MyPhilosophyPost] {
        let source = showsAllOwnPosts ? postStore.myPosts : postStore.visiblePosts
        return TimelineClassifier(samples: [], posts: source, child: child).myPosts()
    }
    private var referencePost: MyPhilosophyPost? { classifier.myPosts(for: monthlyTheme).first }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                themeCard
                filterTabs
                tabContent
                thinkButton
                if !isPastPlaza {
                    NavigationLink { PastThemePlazaListView() } label: {
                        Label(child ? "これまでの テーマを みる" : "これまでのテーマ広場", systemImage: "clock.arrow.circlepath")
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(season.subButtonTextColor)
                    }
                    .buttonStyle(SeasonalSecondaryButtonStyle())
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .screenBackground()
        .seasonalAppBackground()
        .navigationTitle(mode == .mine ? (child ? "わたしの とうこう" : "自分の投稿") : isPastPlaza ? (child ? "まえの テーマ" : "過去のテーマ広場") : (child ? "こんげつの ひろば" : "今月のテーマ広場"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var themeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                mode == .mine
                ? (child ? "のこした かんがえ" : "保存した投稿")
                : isPastPlaza
                ? (child ? "\(MonthlyThemeProvider.displayMonth(plazaMonthKey, preschool: true))の テーマ" : "\(MonthlyThemeProvider.displayMonth(plazaMonthKey))のテーマ")
                : (child ? "こんげつの テーマ" : "今月のテーマ"),
                systemImage: mode == .mine ? "person.crop.circle.fill" : isPastPlaza ? "clock.arrow.circlepath" : "calendar.badge.sparkles"
            )
            .font(.caption.bold()).foregroundStyle(season.plazaPrimaryColor)
            Text(mode == .mine ? (child ? "わたしの とうこう" : "自分の投稿") : monthlyTheme.title)
                .font(.title2.bold())
                .foregroundStyle(season.cardPrimaryTextColor)
            Label(mode == .mine
                  ? (child ? "まえの かんがえや ことばも みられるよ" : "月やテーマに関係なく、考えやことばの投稿を見返せます")
                  : (child ? "いろいろな かんがえを くらべよう" : "同じ問いの答えを見比べよう"), systemImage: "arrow.left.arrow.right")
                .font(.subheadline)
                .foregroundStyle(season.cardSecondaryTextColor)
        }
        .foregroundStyle(season.surfacePrimaryTextColor)
        .frame(maxWidth: .infinity, alignment: .leading).padding(18)
        .background(
            LinearGradient(
                colors: season.plazaThemeCardBackgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 22)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(season.plazaThemeCardBorderColor.opacity(0.36), lineWidth: 1.2)
        }
        .shadow(color: season.plazaThemeCardShadowColor.opacity(0.13), radius: 15, y: 6)
    }
    
    @ViewBuilder private var tabContent: some View {
        switch mode {
        case .similar:
            let items = classifier.nearbyThoughts(basedOn: referencePost)
            if items.isEmpty {
                empty(child ? "ちかい かんがえは まだ ないよ" : "近い考えはまだありません。", child ? "この テーマを かんがえると、みつかるよ。" : "このテーマで考えると、根っこや哲学の近い考えを見られます。")
            } else {
                ForEach(items) { sample in
                    TimelinePostCard(sample: sample, child: child, connectionReason: classifier.similarityReason(for: sample, basedOn: referencePost))
                }
            }
        case .different:
            let items = classifier.differentThoughts(basedOn: referencePost)
            if items.isEmpty {
                empty(child ? "ちがう みかたは まだ すくないよ" : "違う見方はまだ少ないです。", child ? "べつの かんがえを かくと、くらべられるよ。" : "同じテーマで別の考えを書くと、ここで比べられます。")
            } else {
                note(child ? "おなじ といを、べつの ところから みてみよう" : "同じ問いを、違う立場や根っこから見てみます。")
                ForEach(items) { sample in
                    TimelinePostCard(sample: sample, child: child, connectionReason: classifier.differenceReason(for: sample, basedOn: referencePost))
                }
            }
        case .philosophers:
            ForEach(classifier.philosopherViews(for: monthlyTheme)) { item in
                philosopherCard(item)
            }
        case .mine:
            HStack {
                note(showsAllOwnPosts
                     ? (child ? "しまった とうこうも ぜんぶ みられるよ" : "非表示を含む、すべての自分の投稿です。")
                     : (child ? "ひろばに だしている とうこうだよ" : "広場に表示中の、すべての自分の投稿です。"))
                Spacer()
                Menu {
                    Button { showsAllOwnPosts = false } label: { Label(child ? "ならべている" : "表示中のみ", systemImage: showsAllOwnPosts ? "circle" : "checkmark") }
                    Button { showsAllOwnPosts = true } label: { Label(child ? "ぜんぶ" : "すべて見る", systemImage: showsAllOwnPosts ? "checkmark" : "circle") }
                } label: { Image(systemName: "line.3.horizontal.decrease.circle").font(.title3) }
            }
            if ownPosts.isEmpty {
                empty(child ? "まだ ないよ" : "自分の投稿はまだありません。", child ? "かんがえを ひろばに だすと、ここに ならぶよ。" : "考えを保存して、広場に出すと表示されます。")
            } else {
                ForEach(ownPosts) { TimelinePostCard(post: $0) }
            }
        }
    }
    
    private var filterTabs: some View {
        let season = season
        return HStack(alignment: .top, spacing: 4) {
            ForEach(PlazaMode.allCases) { item in
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) { mode = item }
                } label: {
                    VStack(spacing: 5) {
                        filterIcon(for: item)
                            .frame(width: 56, height: 56)
                            .scaleEffect(mode == item ? 1.08 : 0.94)
                            .opacity(mode == item ? 1 : 0.72)
                            .shadow(color: mode == item ? item.color(for: season).opacity(0.34) : .clear, radius: 5, y: 2)
                        
                        Text(item.title(child: child))
                            .font(.caption2.bold())
                            .foregroundStyle(mode == item ? item.color(for: season) : season.plazaTextColor.opacity(0.62))
                            .lineLimit(1)
                            .minimumScaleFactor(0.68)
                    }
                    .frame(maxWidth: .infinity, minHeight: 78, alignment: .top)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title(child: child))
                .accessibilityAddTraits(mode == item ? .isSelected : [])
            }
        }
        .padding(.horizontal, 2)
        .padding(.vertical, 4)
    }
    
    @ViewBuilder private func filterIcon(for item: PlazaMode) -> some View {
        let imageName = item.imageName(for: season)
        if UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: item.icon)
                .font(.system(size: 27, weight: .semibold))
                .foregroundStyle(item.color(for: season))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(item.color(for: season).opacity(0.12), in: Circle())
                .overlay {
                    if mode == item {
                        Circle().stroke(item.color(for: season).opacity(0.72), lineWidth: 2)
                    }
                }
        }
    }
    
    private var thinkButton: some View {
        NavigationLink { OpinionInputView(theme: monthlyTheme) } label: {
            Label(sessionStore.sessions.contains(where: { $0.themeTitle == monthlyTheme.title })
                  ? (child ? "もういちど かんがえる" : "もう一度このテーマを考える")
                  : (child ? "この テーマを かんがえる" : "このテーマで考える"), systemImage: "pencil.and.scribble")
            .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 14)
        }.buttonStyle(SeasonalPrimaryButtonStyle())
    }
    
    private func philosopherCard(_ item: TimelinePhilosopherView) -> some View {
        SeasonalSpeechBubble(
            fallbackColor: Color(.systemBackground),
            brightnessOverlayOpacity: season.plazaBubbleBrightnessOverlayOpacity
        ) {
            HStack(alignment: .top, spacing: 14) {
                philosopherImage(for: item)
                VStack(alignment: .leading, spacing: 5) {
                    Text(item.name).font(.headline)
                    Text(item.text).font(.body)
                    Text(child ? "かんがえた ひとの みかた" : "哲学者の視点")
                        .font(.caption)
                        .opacity(0.74)
                }
            }
            .foregroundStyle(philosopherCardTextColor)
        }
    }
    
    @ViewBuilder private func philosopherImage(for item: TimelinePhilosopherView) -> some View {
        if let imageName = item.imageName, UIImage(named: imageName) != nil {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .padding(3)
                .frame(width: 56, height: 56)
                .background(.white.opacity(0.28), in: RoundedRectangle(cornerRadius: 16))
        } else {
            Image(systemName: item.iconName)
                .font(.title2)
                .frame(width: 48, height: 48)
                .background(.white.opacity(0.22), in: Circle())
        }
    }
    
    private var philosopherCardTextColor: Color {
        season.plazaBubbleTextColor
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    
    private func note(_ text: String) -> some View { Text(text).font(.caption).foregroundStyle(season.secondaryTextColor) }
    private func empty(_ title: String, _ description: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "bubble.left.and.exclamationmark.bubble.right").font(.title).foregroundStyle(season.plazaPrimaryColor)
            Text(title).font(.headline)
            Text(description).font(.caption).foregroundStyle(season.secondaryTextColor).multilineTextAlignment(.center)
        }
        .foregroundStyle(season.surfacePrimaryTextColor)
        .frame(maxWidth: .infinity).padding(24)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))
    }
}
