import SwiftUI

//考えの木
struct ThoughtTreeView: View {
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var definitionStore: DefinitionStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let initialTreeID: String?
    @State private var rootKeywords: [ThoughtRootAnalyzer.RootKeyword] = []
    @State private var selectedClusterID: String
    @State private var recordPages: [String: Int] = [:]
    @State private var selectedRecord: ThoughtTreeRecordLink?
    @State private var pendingSteps: [String] = []
    @State private var triggerClimbAnimation = false
    @State private var isShowingCustomizeSheet = false
    @AppStorage("savedCharacterStyleJSON") private var savedCharacterStyleJSON: String = ""
    private var characterStyleBinding: Binding<CharacterStyle> {
        Binding(
            get: { CharacterStyle.fromJSONString(savedCharacterStyleJSON) },
            set: { savedCharacterStyleJSON = $0.toJSONString() }
        )
    }
    @State private var climbSteps: [String] = []
    @State private var climbsToFruit = false
    @State private var climbTargetOffset: CGSize = CGSize(width: 45, height: -55)




    
    init(initialTreeID: String? = nil) {
        self.initialTreeID = initialTreeID
        _selectedClusterID = State(initialValue: initialTreeID ?? "overall")
    }
    
    private var growth: ThoughtTreeGrowthState {
        .make(sessions: sessionStore.sessions, definitions: definitionStore.definitions, season: season)
    }
    private var totalThoughts: Int { growth.totalThoughts }
    private var favoriteCount: Int { growth.favoriteCount }
    private var groupedThemes: [(title: String, count: Int)] {
        sessionStore.sessionsGroupedByTheme()
            .map { (title: $0.key, count: $0.value.count) }
            .sorted { lhs, rhs in lhs.count == rhs.count ? lhs.title < rhs.title : lhs.count > rhs.count }
    }
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var currentTheme: PhilosophyTheme { MonthlyThemeProvider.theme(for: appSettings.ageMode) }
    private var treeThemes: [String] {
        [currentTheme.title] + groupedThemes.map(\.title).filter { $0 != currentTheme.title }.prefix(2)
    }
    private var clusters: [ThoughtTreeCluster] {
        ThoughtTreeClusterBuilder.make(sessions: sessionStore.sessions, definitions: definitionStore.definitions)
    }
    private var selectedCluster: ThoughtTreeCluster {
        clusters.first { $0.id == selectedClusterID } ?? clusters[0]
    }
    private var selectedGrowth: ThoughtTreeGrowthState { selectedCluster.growthState(season: season) }
    
    var body: some View {
        let texts = selectedCluster.leaves.map(\.text)
        ScrollView {
            VStack(spacing: 22) {
                header
                
                livingTree
                    .task(id: texts) {
                        rootKeywords = []
                        let result = await Task.detached(priority: .userInitiated) {
                            ThoughtRootAnalyzer.extractTopRoots(from: texts)
                        }.value
                        guard !Task.isCancelled else { return }
                        rootKeywords = result
                    }
                
                if selectedGrowth.phase == .tree {
                    tapHint
                }
                if !rootKeywords.isEmpty {
                    DisclosureGroup(child ? "よく つかう ことば" : "よく使う言葉") {
                        ForEach(rootKeywords) { root in
                            HStack {
                                Text(root.word)
                                Spacer()
                                Text("\(root.count)回").monospacedDigit()
                            }
                            .padding(.top, 6)
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(season.cardPrimaryTextColor)
                    .padding(14)
                    .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 18))
                }
                treeConnectionSection
                if totalThoughts == 0 {
                    emptyGarden
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 18)
        }
        .background { treeBackground.ignoresSafeArea() }
        .navigationTitle(child ? "かんがえの き" : "考えの木")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShowingCustomizeSheet = true
                } label: {
                    Image(systemName: "tshirt.fill")
                        .font(.subheadline)
                }
            }
        }
        .sheet(isPresented: $isShowingCustomizeSheet) {
            CharacterCustomizeSheet(style: characterStyleBinding, season: season)
        }

        .sheet(item: $selectedRecord, onDismiss: {
            guard !pendingSteps.isEmpty else { return }
            climbSteps = pendingSteps
            pendingSteps = []
            triggerClimbAnimation = true
        }) { record in
            NavigationStack {
                ThoughtLeafCardView(
                    record: record,
                    session: session(for: record.reference),
                    definition: definition(for: record.reference),
                    treeTitle: selectedCluster.title(preschool: child),
                    onClimb: { steps in
                        climbsToFruit = record.isFruit
                        pendingSteps = steps
                    }
                )
            }
        }
       
        .onChange(of: selectedClusterID) { _, _ in
            triggerClimbAnimation = false
        }
        .onChange(of: season) { _, newSeason in
            var updated = characterStyleBinding.wrappedValue
            updated.applySeason(newSeason)
            characterStyleBinding.wrappedValue = updated
        }
    }

    @ViewBuilder private func sproutRecordSummary(for cluster: ThoughtTreeCluster) -> some View {
        if cluster.growthState(season: season).phase == .sprout && cluster.leafCount > 0 {
            let pendingCount = cluster.leaves.filter {
                session(for: $0.reference)?.isStillThinking == true
            }.count
            VStack(spacing: 6) {
                Text(child ? "かんがえた きろく \(cluster.leafCount)こ" : "考えた記録 \(cluster.leafCount)件")
                    .font(.headline)
                if pendingCount > 0 {
                    Text(child ? "まだ かんがえちゅう \(pendingCount)こ" : "まだ考え中 \(pendingCount)件")
                        .font(.subheadline)
                }
            }
            .foregroundStyle(season.treePrimaryTextColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }

    private var header: some View {
        VStack(spacing: 5) {
            Image(systemName: "sparkles")
                .foregroundStyle(season.cardAccessoryColor)
            Text(child ? "かんがえの き" : "考えの木")
                .font(.largeTitle.bold())
                .foregroundStyle(season.treePrimaryTextColor)
            Text(child ? "かんがえははっぱに！たいせつなかんがえはみになるよ！" : "考えは葉っぱに、自分で見つけた価値は実になります")
                .font(.subheadline)
                .foregroundStyle(season.treeSecondaryTextColor)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var livingTree: some View {
        VStack(spacing: 10) {
            TabView(selection: $selectedClusterID) {
                ForEach(clusters) { cluster in
                    clusterPageView(for: cluster)
                        .tag(cluster.id)
                        .transition(.scale(scale: 0.82).combined(with: .opacity))
                }
            }
            .frame(height: 440)
            .tabViewStyle(.page(indexDisplayMode: .always))
            .animation(.spring(response: 0.65, dampingFraction: 0.74), value: clusters.count)
            
            if selectedCluster.pageCount > 1 {
                recordControls(for: selectedCluster)
            }
            HStack(spacing: 8) {
                Text("\((clusters.firstIndex { $0.id == selectedClusterID } ?? 0) + 1) / \(clusters.count)")
                    .font(.caption.bold().monospacedDigit())
                if clusters.count > 1 {
                    Label(child ? "よこにスワイプしてみてね" : "横にスワイプして隣の木を見る", systemImage: "hand.draw.fill")
                        .font(.caption)
                }
            }
            .foregroundStyle(season.treeSecondaryTextColor)
        }
        .accessibilityElement(children: .contain)
    }

    private func recordControls(for cluster: ThoughtTreeCluster) -> some View {
        let page = min(recordPages[cluster.id, default: 0], cluster.pageCount - 1)
        return HStack(spacing: 16) {
            Button { recordPages[cluster.id] = page - 1 } label: {
                Image(systemName: "chevron.left").frame(width: 44, height: 44)
            }
            .accessibilityLabel(child ? "まえの きろく" : "前の記録")
            .disabled(page == 0)
            Text("\(child ? "はっぱと み" : "葉っぱと実")  \(page + 1) / \(cluster.pageCount)")
                .font(.subheadline.bold().monospacedDigit())
            Button { recordPages[cluster.id] = page + 1 } label: {
                Image(systemName: "chevron.right").frame(width: 44, height: 44)
            }
            .accessibilityLabel(child ? "つぎの きろく" : "次の記録")
            .disabled(page + 1 >= cluster.pageCount)
        }
        .foregroundStyle(season.treePrimaryTextColor)
    }
    
    @ViewBuilder
    private func clusterPageView(for cluster: ThoughtTreeCluster) -> some View {
        let clusterGrowth = cluster.growthState(season: season)
        let records = cluster.records(on: recordPages[cluster.id, default: 0])
        
        VStack(spacing: 4) {
            Text(cluster.title(preschool: child))
                .font(.title3.bold())
                .foregroundStyle(season.treePrimaryTextColor)
            Text(cluster.subtitle)
                .font(.caption)
                .foregroundStyle(season.treeSecondaryTextColor)
                .lineLimit(1)
            
            ZStack {
                GrowingThoughtTree(
                    thoughtCount: cluster.leafCount,
                    definitionCount: 0,
                    favoriteCount: cluster.fruitCount,
                    growth: clusterGrowth,
                    treeImageName: cluster.treeImageName(for: season),
                    leaves: records.leaves,
                    fruits: records.fruits,
                    branchLabels: [],
                    branchFields: [],
                    season: season,
                    child: child,
                    onLeafTap: { leaf, offset in
                        climbTargetOffset = offset
                        selectedRecord = ThoughtTreeRecordLink(
                            reference: leaf.reference,
                            title: leaf.text,
                            kindLabel: leaf.kind.displayName,
                            isFruit: false
                        )
                    },
                    onFruitTap: { fruit, offset in
                        climbTargetOffset = offset
                        selectedRecord = ThoughtTreeRecordLink(
                            reference: fruit.reference,
                            title: fruit.text,
                            kindLabel: fruit.kind.displayName,
                            isFruit: true
                        )
                    }
                )

                LogicLadderOverlayView(
                    triggerClimb: cluster.id == selectedClusterID ? $triggerClimbAnimation : .constant(false),
                    characterStyle: characterStyleBinding.wrappedValue,
                    season: season,
                    child: child,
                    isSprout: clusterGrowth.phase == .sprout,
                    targetSteps: climbSteps,
                    climbsToFruit: climbsToFruit,
                    customEndOffset: climbTargetOffset
                )
            }
            .frame(height: 330)
            
            if let representative = cluster.representativeText, !representative.isEmpty {
                Text("「\(representative)」")
                    .font(.caption)
                    .foregroundStyle(season.treeSecondaryTextColor)
                    .lineLimit(1)
                    .padding(.horizontal, 20)
            }
        }
        .padding(.top, 6)
    }

    
    private var tapHint: some View {
        Label(
            child ? "はっぱや みを おして かんがえを たどろう" : "葉っぱや実をタップして、考えた道筋をたどる",
            systemImage: "hand.tap.fill"
        )
        .font(.caption.bold())
        .foregroundStyle(season.cardPrimaryTextColor)
        .padding(.horizontal, 14).padding(.vertical, 9)
        .background(season.contentCardBackgroundColor.opacity(0.92), in: Capsule())
    }

    
    private func session(for reference: ThoughtTreeRecordReference) -> ThinkingSession? {
        guard case .session(let id) = reference else { return nil }
        return sessionStore.sessions.first { $0.id == id }
    }
    
    private func definition(for reference: ThoughtTreeRecordReference) -> DefinitionEntry? {
        guard case .definition(let id) = reference else { return nil }
        return definitionStore.definitions.first { $0.id == id }
    }
    
    private var growthGuide: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(child ? "この きの なか" : "この木の中", systemImage: "point.3.connected.trianglepath.dotted")
                    .font(.headline)
                Spacer()
                Text("\(selectedCluster.thoughtCount)\(child ? "こ" : "件")")
                    .font(.caption.bold().monospacedDigit())
                    .padding(.horizontal, 9).padding(.vertical, 5)
                    .background(season.subButtonBackgroundColor, in: Capsule())
            }
            
            HStack(spacing: 0) {
                guideValue(child ? "き" : "木", selectedCluster.title(preschool: child), selectedGrowth.stage.iconName)
                guideValue(child ? "はっぱ" : "葉っぱ", "\(selectedCluster.leafCount)", "leaf.fill")
                guideValue(child ? "み" : "実", "\(selectedCluster.fruitCount)", "circle.fill")
            }
            
            Text(child
                 ? "はっぱはひとつのかんがえ、きのみはだいじなかんがえだよ"
                 : "葉っぱは一つひとつの考え、実は大切な考えだよ")
            .font(.caption)
            .foregroundStyle(season.cardSecondaryTextColor)
            
            Label(nextActionText, systemImage: "sparkles")
                .font(.caption.bold())
                .foregroundStyle(season.cardPrimaryTextColor)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(season.subButtonBackgroundColor.opacity(0.72), in: RoundedRectangle(cornerRadius: 12))
        }
        .seasonalSurfacePrimaryText()
        .padding(15)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(season.cardAccessoryColor.opacity(0.24)))
    }
    
    private var nextActionText: String {
        switch selectedCluster.kind {
        case .overall:
            return child ? "たくさんかんがえると、はっぱが ふえるよ" : "考えれば考えるほど、葉っぱが増えるよ"
        case .words:
            return child ? "ことばのいみをかんがえると、はっぱが ふえるよ" : "定義ラボで言葉の意味を考えると、葉っぱが増えるよ"
        case .important:
            return child ? "だいじなかんがえをのこすと、みがふえるよ" : "自分で見つけた価値が実になります"
        }
    }
    
    @ViewBuilder private var treeConnectionSection: some View {
        if !selectedCluster.connections.isEmpty {
            VStack(alignment: .leading, spacing: 9) {
                TreeBirthConnectionMark(season: season)
                Text(child ? "きの つながり" : "木から木へのつながり")
                    .font(.headline)
                    .foregroundStyle(season.cardPrimaryTextColor)
                
                ForEach(selectedCluster.connections) { connection in
                    Button {
                        let destination = connection.from == selectedCluster.kind ? connection.to : connection.from
                        withAnimation(.easeInOut(duration: 0.3)) { selectedClusterID = destination.rawValue }
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 7) {
                                Text(connection.from.title(preschool: child))
                                Image(systemName: "arrow.right")
                                Text(connection.to.title(preschool: child))
                            }
                            .font(.subheadline.bold())
                            Text(child ? "かんがえが つながって、べつの きに なったよ。" : connection.message)
                                .font(.caption)
                                .foregroundStyle(season.cardSecondaryTextColor)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(season.subButtonBackgroundColor.opacity(0.72), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(season.cardPrimaryTextColor)
                }
            }
            .seasonalSurfacePrimaryText()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(season.contentCardBackgroundColor.opacity(0.9), in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(season.cardAccessoryColor.opacity(0.22)))
        }
    }
    
    private var clusterContentsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(child ? "この きの はっぱと み" : "この木の葉っぱと実")
                .font(.headline)
                .foregroundStyle(season.cardPrimaryTextColor)
            leafRows
            fruitRows
        }
        .padding(15)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(season.cardAccessoryColor.opacity(0.24)))
    }
    
    private var leafRows: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(child ? "はっぱ：かんがえたこと" : "葉っぱ：この木につながる考え", systemImage: "leaf.fill")
                .font(.caption.bold())
                .foregroundStyle(season.cardAccessoryColor)
            if selectedCluster.leaves.isEmpty {
                Text(child ? "まだ ないよ" : "まだ記録がありません")
                    .font(.caption)
                    .foregroundStyle(season.cardSecondaryTextColor)
            } else {
                ForEach(selectedCluster.leaves.prefix(3)) { leaf in
                    sampleRow(text: leaf.text, badge: leaf.kind.displayName)
                }
            }
        }
    }
    
    private var fruitRows: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(child ? "み：だいじな かんがえ" : "実：次の木の種になる大事な考え", systemImage: "circle.fill")
                .font(.caption.bold())
                .foregroundStyle(season.cardAccessoryColor)
            if selectedCluster.fruits.isEmpty {
                Text(child ? "まだ ないよ" : "自分で見つけた価値が、ここに実ります")
                    .font(.caption)
                    .foregroundStyle(season.cardSecondaryTextColor)
            } else {
                ForEach(selectedCluster.fruits.prefix(3)) { fruit in
                    sampleRow(text: fruit.text, badge: fruit.kind.displayName)
                }
            }
        }
    }
    
    private func sampleRow(text: String, badge: String) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Text(badge)
                .font(.system(size: 9, weight: .bold))
                .padding(.horizontal, 6).padding(.vertical, 3)
                .background(season.subButtonBackgroundColor, in: Capsule())
            Text(text)
                .font(.caption)
                .foregroundStyle(season.cardSecondaryTextColor)
                .lineLimit(2)
        }
    }
    
    private func guideValue(_ title: String, _ value: String, _ icon: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).foregroundStyle(season.cardAccessoryColor)
            Text(title).font(.caption2).foregroundStyle(season.cardSecondaryTextColor)
            Text(value).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var treeLegend: some View {
        HStack(spacing: 0) {
            legendItem("arrow.right", child ? "つながり" : "つながり", selectedCluster.connections.count, child ? "こ" : "本", season.cardAccessoryColor)
            legendItem("leaf.fill", child ? "はっぱ" : "葉っぱ", selectedCluster.leafCount, child ? "まい" : "枚", season.homeLeafAccentColor)
            legendItem("circle.fill", child ? "み" : "実", selectedCluster.fruitCount, child ? "こ" : "個", season.homeFruitAccentColor)
        }
        .padding(.vertical, 12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
    }
    
    private func legendItem(_ icon: String, _ title: String, _ value: Int, _ unit: String, _ color: Color) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).foregroundStyle(color)
            Text(title).font(.caption2).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text("\(value)").font(.headline.monospacedDigit())
                Text(unit).font(.caption2.bold())
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    @ViewBuilder private var pastThemeList: some View {
        let remaining = groupedThemes.map(\.title).filter { !treeThemes.contains($0) }
        if !remaining.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(child ? "ほかの テーマ" : "過去のテーマ")
                    .font(.caption.bold()).foregroundStyle(season.treeSecondaryTextColor)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(remaining, id: \.self) { title in
                            Text(title).font(.caption).lineLimit(1)
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(Color(.systemBackground), in: Capsule())
                                .overlay(Capsule().stroke(Color.secondary.opacity(0.22)))
                        }
                    }
                }
            }
        }
    }
    
    private var favoriteLink: some View {
        NavigationLink { FavoriteItemsView() } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(Color.red.opacity(0.14)).frame(width: 46, height: 46)
                    Image(systemName: "apple.logo").foregroundStyle(.red)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(child ? "みのった かんがえ" : "実った考え").font(.headline)
                    Text(child ? "\(favoriteCount)この み" : "お気に入り \(favoriteCount)件").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Text(child ? "みる" : "見る").font(.subheadline.bold()).foregroundStyle(.red)
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.red)
            }
            .padding(14)
            .background(Color.red.opacity(0.07), in: RoundedRectangle(cornerRadius: 19))
        }
        .buttonStyle(.plain)
    }
    
    private var connectionSection: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "point.3.connected.trianglepath.dotted")
                Text(child ? "かんがえの つながり" : "考えのつながり").font(.title3.bold())
                Spacer()
            }
            ThoughtConnectionPath(child: child)
            if let latest = sessionStore.sessions.first {
                NavigationLink { ThoughtMapView(session: latest) } label: {
                    Label(child ? "いちばん あたらしい みちを みる" : "最新の考えの道を見る", systemImage: "arrow.right.circle.fill")
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.indigo.opacity(0.11), in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
    }
    
    @ViewBuilder private var categoryNote: some View {
        if appSettings.ageMode == .adult {
            DisclosureGroup("圏論メモ") {
                Text("圏論は、「つながり」や「矢印」に注目するよ、ここでは、考えの変化を矢印で表しているね。")
                    .font(.caption).foregroundStyle(.secondary).padding(.top, 8)
            }
            .padding(14)
            .background(Color.indigo.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
        }
    }
    
    private var emptyGarden: some View {
        VStack(spacing: 22) {
            VStack(spacing: 6) {
                Text(child ? "まだかんがえのたねだよ" : "まだ考えの種だよ。").font(.title3.bold())
                    .foregroundStyle(season.treePrimaryTextColor)
                Text(child ? "かんがえると、きがそだつよ。" : "考えると、木が育っていくよ")
                    .font(.subheadline).foregroundStyle(season.treeSecondaryTextColor)
            }
            NavigationLink { OpinionInputView(theme: MonthlyThemeProvider.theme(for: appSettings.ageMode)) } label: {
                Label(child ? "こんげつの テーマで かんがえる" : "今月のテーマで考える", systemImage: "sparkles")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(season.buttonBackgroundColor, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(season.buttonTextColor)
            }
            NavigationLink { ThemeListView() } label: {
                Text(child ? "すきな といを えらぶ" : "好きな問いを選ぶ")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 13)
                    .background(season.subButtonBackgroundColor, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(season.subButtonTextColor)
            }
        }
        .padding(.vertical, 8)
    }
    
    private var branchFields: [String] {
        treeThemes.map { title in
            let field = SampleData.themes.first { $0.title == title }?.philosophyFields.first ?? "倫理学"
            return child ? PhilosophyFieldStyle.preschoolName(for: field) : field
        }
    }
    
    private var treeBackground: some View {
        season.treeBackgroundGradient
    }
    
    
}

struct ThinkingTreeView: View {
    let initialTreeID: String?
    
    init(initialTreeID: String? = nil) {
        self.initialTreeID = initialTreeID
    }
    
    var body: some View { ThoughtTreeView(initialTreeID: initialTreeID) }
}

//木を表示
private struct GrowingThoughtTree: View {
    let thoughtCount: Int
    let definitionCount: Int
    let favoriteCount: Int
    let growth: ThoughtTreeGrowthState
    let treeImageName: String
    let leaves: [ThoughtTreeLeaf]
    let fruits: [ThoughtTreeFruit]
    let branchLabels: [String]
    let branchFields: [String]
    let season: ThoughtTreeSeason
    let child: Bool
    let onLeafTap: (ThoughtTreeLeaf, CGSize) -> Void
    let onFruitTap: (ThoughtTreeFruit, CGSize) -> Void
    
    @State private var appeared = false
    private var stageScale: CGFloat {
        if growth.phase == .sprout { return 0.55 }
        if growth.totalThoughtCount <= 3 { return 0.72 }
        if growth.totalThoughtCount == 4 { return 0.86 }
        if growth.totalThoughtCount < ThoughtTreeGrowthState.nextSeasonThoughtThreshold { return 0.94 }
        return 1
    }
    var body: some View {
        GeometryReader { proxy in
            let leafCount = min(leaves.count, thoughtCount, TreeDecorationLayout.leaves.count)
            let fruitCount = min(fruits.count, favoriteCount, TreeDecorationLayout.fruits.count)
            let positions = tappablePositions(leafCount: leafCount, fruitCount: fruitCount, in: proxy.size)
            ZStack {
                Ellipse().fill(Color.green.opacity(0.10))
                    .frame(width: proxy.size.width * 0.82, height: 26)
                    .position(x: proxy.size.width / 2, y: proxy.size.height - 45)
                
                if growth.phase == .sprout {
                    SeasonalSproutArtwork(season: season, appeared: appeared)
                        .frame(width: proxy.size.width * 0.48, height: proxy.size.height * 0.58)
                        .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.65)
                        .id("\(season.rawValue)-sprout")
                        .transition(.scale(scale: 0.55, anchor: .bottom).combined(with: .opacity))
                } else {
                    Image(treeImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: proxy.size.width * 0.96, height: proxy.size.height * 0.92)
                        .position(x: proxy.size.width / 2, y: proxy.size.height * 0.49)
                        .scaleEffect(stageScale, anchor: .bottom)
                    
                    ForEach(Array(TreeDecorationLayout.leaves.prefix(leafCount).enumerated()), id: \.offset) { index, point in
                        let center = positions[index]
                        Button {
                            onLeafTap(leaves[index], CGSize(width: center.x - proxy.size.width / 2,
                                                          height: center.y - proxy.size.height / 2))
                        } label: {
                            Image(season.leafImageName)
                                .resizable().scaledToFit()
                                .frame(width: (growth.stage == .youngTree ? 25 : 35) * point.scale)
                                .rotationEffect(.degrees(point.rotation))
                                .frame(width: 54, height: 54)
                                .contentShape(Circle())
                        }
                        .buttonStyle(TreeDecorationButtonStyle())
                        .accessibilityLabel("\(leaves[index].kind.displayName)：\(leaves[index].text)")
                        .position(center)
                        .zIndex(20)
                        .scaleEffect(appeared ? 1 : 0.05)
                        .animation(.spring(response: 0.5, dampingFraction: 0.62).delay(Double(index) * 0.025), value: appeared)
                    }
                    
                    ForEach(Array(TreeDecorationLayout.fruits.prefix(fruitCount).enumerated()), id: \.offset) { index, point in
                        let center = positions[leafCount + index]
                        Button {
                            onFruitTap(fruits[index], CGSize(width: center.x - proxy.size.width / 2,
                                                            height: center.y - proxy.size.height / 2))
                        } label: {
                            Image(season.fruitImageName)
                                .resizable().scaledToFit()
                                .frame(width: 42 * point.scale, height: 42 * point.scale)
                                .rotationEffect(.degrees(point.rotation))
                                .frame(width: 54, height: 54)
                                .contentShape(Circle())
                        }
                        .buttonStyle(TreeDecorationButtonStyle())
                        .accessibilityLabel("\(fruits[index].kind.displayName)：\(fruits[index].text)")
                        .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
                        .position(center)
                        .zIndex(20)
                        .scaleEffect(appeared ? 1 : 0.1)
                        .animation(.spring(response: 0.52, dampingFraction: 0.48).delay(Double(index) * 0.07), value: appeared)
                    }
                }
                
                ForEach(Array(branchLabels.prefix(branchLabelCount).enumerated()), id: \.offset) { index, title in
                    VStack(spacing: index == 0 ? 4 : 2) {
                        if index == 0 {
                            Text(child ? "こんげつ" : "今月のテーマ")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white.opacity(0.82))
                        }
                        Text(shortTheme(title))
                            .font(index == 0 ? .caption.bold() : .caption2.bold())
                            .foregroundStyle(index == 0 ? Color.white : Color.primary)
                            .lineLimit(1)
                        if branchFields.indices.contains(index) {
                            Text(branchFields[index])
                                .font(.system(size: 8, weight: .semibold))
                                .foregroundStyle(index == 0 ? Color.indigo : PhilosophyFieldStyle.color(for: branchFields[index]))
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(index == 0 ? Color.white.opacity(0.9) : PhilosophyFieldStyle.color(for: branchFields[index]).opacity(0.12), in: Capsule())
                                .lineLimit(1)
                        }
                    }
                    .padding(.horizontal, index == 0 ? 12 : 9).padding(.vertical, index == 0 ? 8 : 5)
                    .background(index == 0 ? AnyShapeStyle(Color.indigo) : AnyShapeStyle(.ultraThinMaterial), in: RoundedRectangle(cornerRadius: index == 0 ? 14 : 10))
                    .overlay(RoundedRectangle(cornerRadius: index == 0 ? 14 : 10).stroke(index == 0 ? Color.clear : Color.secondary.opacity(0.24)))
                    .position(branchLabelPoint(index, in: proxy.size))
                    .zIndex(10)
                }
            }
        }
        .opacity(appeared ? 1 : 0.35)
        .scaleEffect(appeared ? 1 : 0.94, anchor: .bottom)
        .onAppear { withAnimation(.easeOut(duration: 0.6)) { appeared = true } }
        .onChange(of: growth.phase) { _, _ in replayGrowthAnimation() }
        .onChange(of: thoughtCount) { _, _ in replayGrowthAnimation() }
        .onChange(of: favoriteCount) { _, _ in replayGrowthAnimation() }
        .onChange(of: season) { _, _ in replayGrowthAnimation() }
    }
    
    private func replayGrowthAnimation() {
        appeared = false
        withAnimation(.spring(response: 0.76, dampingFraction: 0.58).delay(0.08)) {
            appeared = true
        }
    }
    
    private var branchLabelCount: Int {
        if growth.phase == .sprout { return 0 }
        return growth.stage.rawValue < ThoughtTreeGrowthStage.leafyTree.rawValue ? 1 : 3
    }
    
    private func decorationPosition(_ point: TreeDecorationPoint, in size: CGSize) -> CGPoint {
        let original = point.position(in: size)
        let anchor = CGPoint(x: size.width * 0.5, y: size.height * 0.88)
        return CGPoint(
            x: anchor.x + (original.x - anchor.x) * stageScale,
            y: anchor.y + (original.y - anchor.y) * stageScale
        )
    }
    
    private func tappablePositions(leafCount: Int, fruitCount: Int, in size: CGSize) -> [CGPoint] {
        let spacing: CGFloat = 60
        let columns = max(1, Int((size.width - 54) / spacing) + 1)
        let rows = max(1, Int((size.height * 0.62 - 54) / spacing) + 1)
        let left = (size.width - CGFloat(columns - 1) * spacing) / 2
        let top = max(27, size.height * 0.36 - CGFloat(rows - 1) * spacing / 2)
        var available = (0..<rows).flatMap { row in
            (0..<columns).map { column in
                CGPoint(x: left + CGFloat(column) * spacing, y: top + CGFloat(row) * spacing)
            }
        }
        let points = Array(TreeDecorationLayout.leaves.prefix(leafCount))
            + Array(TreeDecorationLayout.fruits.prefix(fruitCount))
        return points.map { point in
            let preferred = decorationPosition(point, in: size)
            guard let index = available.indices.min(by: {
                hypot(available[$0].x - preferred.x, available[$0].y - preferred.y)
                    < hypot(available[$1].x - preferred.x, available[$1].y - preferred.y)
            }) else { return preferred }
            return available.remove(at: index)
        }
    }

    private func branchLabelPoint(_ index: Int, in size: CGSize) -> CGPoint {
        let left = index.isMultiple(of: 2)
        let row = CGFloat(index / 2)
        return CGPoint(x: size.width / 2 + (left ? -1 : 1) * (82 + row * 10), y: size.height * 0.48 - row * 53)
    }
    private func shortTheme(_ title: String) -> String {
        let cleaned = title.replacingOccurrences(of: "とは何か？", with: "").replacingOccurrences(of: "とは何？", with: "")
        return String(cleaned.prefix(child ? 8 : 10))
    }
}

//繋がり
private struct ThoughtConnectionPath: View {
    let child: Bool
    private var labels: [String] {
        child
        ? ["とい", "さいしょの かんがえ", "りゆう", "べつの みかた", "いまの かんがえ"]
        : ["問い", "最初の考え", "理由", "別の見方", "今の考え"]
    }
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                    VStack(spacing: 5) {
                        Circle().fill(color(index)).frame(width: 38, height: 38)
                            .overlay(Image(systemName: icon(index)).font(.caption.bold()).foregroundStyle(.white))
                        Text(label)
                            .font(.caption2.bold())
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(width: child ? 86 : 76)
                            .frame(minHeight: 30, alignment: .top)
                    }
                    if index < labels.count - 1 {
                        Image(systemName: "arrow.right").font(.caption.bold()).foregroundStyle(.indigo.opacity(0.65))
                            .padding(.horizontal, 2)
                    }
                }
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 3)
        }
    }
    private func color(_ index: Int) -> Color { [.indigo, .blue, .teal, .brown, .orange, .purple][index] }
    private func icon(_ index: Int) -> String { ["questionmark", "lightbulb", "arrow.right", "tree", "arrow.triangle.branch", "sparkles"][index] }
}

//実から木や芽
private struct TreeBirthConnectionMark: View {
    let season: ThoughtTreeSeason
    @State private var appeared = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(season.fruitImageName)
                .resizable()
                .scaledToFit()
                .frame(width: 34, height: 34)
                .rotationEffect(.degrees(appeared ? 7 : -7))
                .offset(y: appeared ? 5 : -4)
            Image(systemName: "arrow.right")
                .font(.caption.bold())
                .foregroundStyle(season.cardAccessoryColor)
            Image(season.sproutImageName)
                .resizable()
                .scaledToFit()
                .frame(width: 42, height: 42)
                .scaleEffect(appeared ? 1 : 0.45, anchor: .bottom)
                .opacity(appeared ? 1 : 0.35)
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            withAnimation(.spring(response: 0.75, dampingFraction: 0.6).delay(0.12)) {
                appeared = true
            }
        }
        .accessibilityHidden(true)
    }
}

//実・葉ボタン設定
private struct TreeDecorationButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 1.08 : 1)
            .shadow(color: .white.opacity(configuration.isPressed ? 0.75 : 0.28), radius: configuration.isPressed ? 7 : 3)
            .animation(.spring(response: 0.24, dampingFraction: 0.55), value: configuration.isPressed)
    }
}

//芽
struct SeasonalSproutArtwork: View {
    let season: ThoughtTreeSeason
    let appeared: Bool
    
    var body: some View {
        Image(season.sproutImageName)
            .resizable()
            .scaledToFit()
            .scaleEffect(appeared ? 1 : 0.5, anchor: .bottom)
            .rotationEffect(.degrees(appeared ? 0 : -5), anchor: .bottom)
            .opacity(appeared ? 1 : 0.2)
            .animation(.spring(response: 0.72, dampingFraction: 0.58), value: appeared)
            .accessibilityLabel("\(season.japaneseName)の芽")
    }
    
    
    
}
