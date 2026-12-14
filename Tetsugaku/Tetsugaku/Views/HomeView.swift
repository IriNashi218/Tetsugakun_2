import SwiftUI
import UIKit

//ホーム
struct HomeView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @EnvironmentObject private var aiSettings: AISettingsStore
    @EnvironmentObject private var sessionStore: ThinkingSessionStore
    @EnvironmentObject private var definitionStore: DefinitionStore
    @State private var showsAgePicker = false
    @State private var showsAISettings = false
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    @State private var decorationsVisible = false
    @AppStorage("savedCharacterStyleJSON") private var savedCharacterStyleJSON: String = ""
    @State private var dummyTrigger = false

    
    var body: some View {
        ZStack {
            homeSeason.homeBackgroundGradient
                .ignoresSafeArea()
            
            GeometryReader { screen in
                if screen.size.height >= 720 {
                    homeContent(treeHeight: max(300, screen.size.height - 466))
                } else {
                    ScrollView {
                        homeContent(treeHeight: 300)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsAgePicker) {
            AgeModeSelectionView()
                .environmentObject(appSettings)
        }
        .sheet(isPresented: $showsAISettings) {
            AIProviderSettingsView()
                .environmentObject(aiSettings)
                .environmentObject(appSettings)
        }
    }
    
    private var monthlyTheme: PhilosophyTheme { MonthlyThemeProvider.theme(for: appSettings.ageMode) }
    private var homeSeason: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private var todayQuote: QuoteOfTheDay { QuoteOfTheDayProvider.quote() }
    private var quotePhilosopher: Philosopher? {
        SampleData.philosophers.first { $0.name == todayQuote.authorName }
    }
    
    private var treeClusters: [ThoughtTreeCluster] {
        ThoughtTreeClusterBuilder.make(sessions: sessionStore.sessions, definitions: definitionStore.definitions)
    }
    
    private func homeContent(treeHeight: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            header
                .frame(height: 70, alignment: .top)
                .padding(.horizontal, 16)
            HomeHeroSection(
                treeHeight: treeHeight,
                clusters: treeClusters,
                theme: monthlyTheme,
                child: copy.isPreschool
            )
            QuoteCardView(quote: todayQuote, ageMode: appSettings.ageMode, philosopher: quotePhilosopher, compact: true)
                .frame(height: 126)
                .padding(.horizontal, 10)
            mainMenu
                .frame(height: 86, alignment: .top)
                .padding(.horizontal, 10)
        }
        .padding(.top, 8)
        .padding(.bottom, 14)
    }
    
    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tetsugaku")
                    .font(.caption.bold())
                    .foregroundStyle(homeSeason.usesDarkTreeBackground ? Color.white.opacity(0.86) : homeSeason.linkTextColor.opacity(0.88))
                Text(copy.text("考えを、育てよう。", preschool: "きょうは、なにを かんがえる？"))
                    .font(.title2.bold())
                    .foregroundStyle(homeSeason.primaryTextColor)
            }
            Spacer()
            Button { showsAgePicker = true } label: {
                Label(appSettings.ageMode.displayName, systemImage: "person.crop.circle.fill")
                    .font(.caption.bold())
                    .padding(.horizontal, 10).padding(.vertical, 7)
                    .background(.thinMaterial, in: Capsule())
            }
            Button { showsAISettings = true } label: {
                Image(systemName: "gearshape.fill").frame(width: 32, height: 32)
            }
            .foregroundStyle(homeSeason.usesDarkTreeBackground ? Color.white.opacity(0.88) : Color.secondary)
            .accessibilityLabel(copy.text("設定", preschool: "せってい"))
        }
    }
    
    private var mainMenu: some View {
        HStack(alignment: .top, spacing: 2) {
            menuItem("questionmark.bubble.fill", imageName: homeSeason.bottomQuestionIconName, fallbackImageName: "toi", copy.text("問い", preschool: "とい"), ThemeListView())
            menuItem("character.book.closed.fill", imageName: homeSeason.bottomWordIconName, fallbackImageName: "kotoba", copy.text("ことば", preschool: "ことば"), DefinitionLabView())
            menuItem("graduationcap.fill", imageName: homeSeason.bottomLearnIconName, fallbackImageName: "manabu", copy.text("学ぶ", preschool: "まなぶ"), LearnView())
            menuItem("books.vertical.fill", imageName: homeSeason.bottomShelfIconName, fallbackImageName: "myriron", copy.text("本棚", preschool: "ほんだな"), MyPhilosophyView())
            menuItem("person.3.fill", imageName: homeSeason.bottomPlazaIconName, fallbackImageName: "taimurain", copy.text("広場", preschool: "ひろば"), TimelineView())
        }
        .frame(maxWidth: .infinity)
    }
    
    private func menuItem<Destination: View>(_ icon: String, imageName: String, fallbackImageName: String, _ title: String, _ destination: Destination) -> some View {
        NavigationLink { destination } label: {
            VStack(spacing: 6) {
                if UIImage(named: imageName) != nil {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 58, height: 58)
                        .hueRotation(.degrees(homeSeason == .spring ? -15 : 0))
                        .saturation(homeSeason == .spring ? 0.80 : 1)
                        .brightness(homeSeason == .spring ? 0.035 : 0)
                        .opacity(homeSeason == .spring ? 0.94 : 1)
                } else if UIImage(named: fallbackImageName) != nil {
                    Image(fallbackImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 58, height: 58)
                } else {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundStyle(homeSeason.buttonTextColor)
                        .frame(width: 54, height: 54)
                        .background(homeSeason.buttonBackgroundColor, in: Circle())
                }
                Text(title)
                    .font(.caption2.bold())
                    .foregroundStyle(homeSeason.usesDarkTreeBackground ? homeSeason.linkTextColor : homeSeason.accentTextColor)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 80, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct HomeHeroSection: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    let treeHeight: CGFloat
    let clusters: [ThoughtTreeCluster]
    let theme: PhilosophyTheme
    let child: Bool
    
    private let themeHeight: CGFloat = 132
    private let themeOverlap: CGFloat = 12
    
    private var season: ThoughtTreeSeason {
        seasonSelection.resolvedSeason
    }
    @State private var selectedClusterID = "overall"
    
    var body: some View {
        VStack(spacing: -themeOverlap) {
            TabView(selection: $selectedClusterID) {
                ForEach(clusters) { cluster in
                    NavigationLink { ThinkingTreeView(initialTreeID: cluster.id) } label: {
                        HomeTreePreviewView(cluster: cluster, child: child)
                    }
                    .buttonStyle(ForestTreeButtonStyle())
                    .tag(cluster.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: clusters.count > 1 ? .always : .never))
            .animation(.spring(response: 0.62, dampingFraction: 0.76), value: clusters.count)
            .frame(height: treeHeight)
            
            themeCard
                .frame(height: themeHeight)
                .padding(.horizontal, 16)
                .zIndex(1)
        }
        .frame(height: treeHeight + themeHeight - themeOverlap)
    }
    
    private var themeCard: some View {
        NavigationLink { OpinionInputView(theme: theme) } label: {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    themeCardBackground(size: proxy.size)
                    
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Label(child ? "こんげつの テーマ" : "今月のテーマ", systemImage: "calendar.badge.sparkles")
                                .font(.caption.bold())
                                .foregroundStyle(season.accentTextColor)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .background(.white.opacity(0.42), in: Capsule())
                            
                            Spacer(minLength: 0)
                        }
                        .frame(height: proxy.size.height * 0.43, alignment: .center)
                        
                        HStack(spacing: 10) {
                            Text(theme.title)
                                .font(.title2.bold())
                                .foregroundStyle(Color(red: 0.18, green: 0.22, blue: 0.18))
                                .lineLimit(2)
                                .minimumScaleFactor(0.86)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    Color.white.opacity(0.88),
                                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                                )
                                .shadow(color: .black.opacity(0.10), radius: 4, y: 2)
                                .frame(maxWidth: proxy.size.width * 0.68, alignment: .leading)

                            
                            Spacer(minLength: 4)
                            
                            if !season.hasThemeButtonImage {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 31, weight: .semibold))
                                    .foregroundStyle(season.homeLeafAccentColor)
                                    .accessibilityHidden(true)
                            }
                        }
                        .frame(height: proxy.size.height * 0.57, alignment: .center)
                    }
                    .padding(.horizontal, 16)
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func themeCardBackground(size: CGSize) -> some View {
        if season.hasThemeButtonImage {
            Image(season.themeButtonImageName)
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipped()
        } else {
            Rectangle()
                .fill(
                    LinearGradient(colors: [.indigo, .purple], startPoint: .topLeading, endPoint: .bottomTrailing),
                )
        }
    }
}

private struct HomeTreePreviewView: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let cluster: ThoughtTreeCluster
    let child: Bool
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var growth: ThoughtTreeGrowthState { cluster.growthState(season: season) }
    @State private var decorationsVisible = false
    @AppStorage("savedCharacterStyleJSON") private var savedCharacterStyleJSON: String = ""
    @State private var dummyTrigger = false
    
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                UnevenRoundedRectangle(
                    bottomLeadingRadius: proxy.size.width * 0.08,
                    bottomTrailingRadius: proxy.size.width * 0.08
                )
                .fill(season.treeBackgroundGradient)
                
                treeArtwork(in: proxy.size)
                
                LogicLadderOverlayView(

                    triggerClimb: $dummyTrigger,
                    characterStyle: CharacterStyle.fromJSONString(savedCharacterStyleJSON),
                    season: season,
                    child: child,
                    isHomePreviewMode: true,
                    isSprout: growth.phase == .sprout

                )
                .allowsHitTesting(false) // 木のタップを遮らない

                
                Text(cluster.title(preschool: child))
                    .font(.caption.bold())
                    .foregroundStyle(season.treePrimaryTextColor)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(season.treeChipBackgroundColor.opacity(0.9), in: Capsule())
                    .position(x: proxy.size.width * 0.50, y: proxy.size.height * 0.10)
                growthLabel(icon: "leaf.fill", text: child ? "はっぱ \(cluster.leafCount)" : "葉っぱ \(cluster.leafCount)", color: season.homeLeafAccentColor)
                    .position(x: proxy.size.width * 0.17, y: proxy.size.height * 0.16)
                growthLabel(icon: "circle.fill", text: child ? "み \(cluster.fruitCount)" : "実 \(cluster.fruitCount)", color: season.homeFruitAccentColor)
                    .position(x: proxy.size.width * 0.82, y: proxy.size.height * 0.16)

                
                Image(systemName: "chevron.right.circle.fill")
                    .font(.system(size: proxy.size.width * 0.055))
                    .foregroundStyle(season.usesDarkTreeBackground ? Color.white.opacity(0.92) : season.homeLeafAccentColor)
                    .position(x: proxy.size.width * 0.93, y: proxy.size.height * 0.10)
            }
        }
        .onAppear { withAnimation(.easeOut(duration: 0.55)) { decorationsVisible = true } }
        .onChange(of: growth.phase) { _, _ in replayGrowthAnimation() }
        .onChange(of: cluster.leafCount) { _, _ in replayGrowthAnimation() }
        .onChange(of: cluster.fruitCount) { _, _ in replayGrowthAnimation() }
        .onChange(of: season) { _, _ in replayGrowthAnimation() }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(cluster.title(preschool: child))。葉っぱ\(cluster.leafCount)、実\(cluster.fruitCount)")
    }
    
    private func replayGrowthAnimation() {
        decorationsVisible = false
        withAnimation(.spring(response: 0.7, dampingFraction: 0.58).delay(0.08)) {
            decorationsVisible = true
        }
    }
    
    // MARK: - ホームの木
    @ViewBuilder private func treeArtwork(in size: CGSize) -> some View {
        if growth.phase == .sprout {
            SeasonalSproutArtwork(season: season, appeared: decorationsVisible)
                .frame(width: size.width * 0.48, height: size.height * 0.62)
                .position(x: size.width * 0.5, y: size.height * 0.61)
                .id("\(season.rawValue)-sprout")
                .transition(.scale(scale: 0.55, anchor: .bottom).combined(with: .opacity))
        } else {
            seasonalTreeArtwork(in: size, season: season)
        }
    }
    
    private func seasonalTreeArtwork(in size: CGSize, season: ThoughtTreeSeason) -> some View {
        let treeWidth = size.width * 0.94
        let treeHeight = size.height * 0.92
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.51)
        let verticalOffset = season == .winter ? size.height * 0.025 : 0
        return ZStack {
            Image(cluster.treeImageName(for: season))
                .resizable()
                .scaledToFit()
                .frame(width: treeWidth, height: treeHeight)
                .position(center)
                .scaleEffect(treeScale, anchor: .bottom)
                .shadow(color: season.cardAccessoryColor.opacity(0.14), radius: 8, y: 5)
            
            ForEach(Array(TreeDecorationLayout.leaves.prefix(min(cluster.leafCount, 12)).enumerated()), id: \.offset) { index, point in
                Image(season.leafImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: max(25, size.width * 0.088) * point.scale)
                    .rotationEffect(.degrees(point.rotation))
                    .position(decorationPosition(point, in: size))
                    .zIndex(point.zIndex)
                    .scaleEffect(decorationsVisible ? 1 : 0.05)
                    .animation(.spring(response: 0.45, dampingFraction: 0.62).delay(Double(index) * 0.025), value: decorationsVisible)
            }
            
            ForEach(Array(TreeDecorationLayout.fruits.prefix(min(cluster.fruitCount, 4)).enumerated()), id: \.offset) { index, point in
                Image(season.fruitImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: max(24, size.width * 0.075) * point.scale)
                    .rotationEffect(.degrees(point.rotation))
                    .shadow(color: .black.opacity(0.14), radius: 3, y: 2)
                    .position(decorationPosition(point, in: size))
                    .zIndex(point.zIndex)
                    .scaleEffect(decorationsVisible ? 1 : 0.1)
                    .animation(.spring(response: 0.5, dampingFraction: 0.45).delay(Double(index) * 0.07), value: decorationsVisible)
            }
            
            if cluster.kind == .important, cluster.fruitCount > 0 {
                Image(systemName: "sparkles")
                    .font(.title3)
                    .foregroundStyle(season.homeFruitAccentColor)
                    .position(x: size.width * 0.70, y: size.height * 0.30)
                    .scaleEffect(decorationsVisible ? 1 : 0.3)
                    .animation(.spring(response: 0.55, dampingFraction: 0.55).delay(0.35), value: decorationsVisible)
            }
            
        }
        .offset(y: verticalOffset)
    }
    
    private var treeScale: CGFloat {
        if growth.phase == .sprout { return 0.55 }
        if growth.totalThoughtCount <= 3 { return 0.72 }
        if growth.totalThoughtCount == 4 { return 0.86 }
        if growth.totalThoughtCount < ThoughtTreeGrowthState.nextSeasonThoughtThreshold { return 0.94 }
        return 1
    }
    
    private func decorationPosition(_ point: TreeDecorationPoint, in size: CGSize) -> CGPoint {
        let original = point.position(in: size)
        let anchor = CGPoint(x: size.width * 0.5, y: size.height * 0.88)
        return CGPoint(
            x: anchor.x + (original.x - anchor.x) * treeScale,
            y: anchor.y + (original.y - anchor.y) * treeScale
        )
    }
    
    private func growthLabel(icon: String, text: String, color: Color) -> some View {
        Label(text, systemImage: icon)
            .font(.caption.bold()).foregroundStyle(color)
            .padding(.horizontal, 9).padding(.vertical, 6)
            .background(season.treeChipBackgroundColor, in: Capsule())
            .shadow(color: .black.opacity(season.usesDarkTreeBackground ? 0.18 : 0.06), radius: 3, y: 1)
    }
}

private struct ForestTreeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

private struct AIProviderSettingsView: View {
    @EnvironmentObject private var aiSettings: AISettingsStore
    @EnvironmentObject private var appSettings: AppSettingsStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        NavigationStack {
            Form {
                Section(appSettings.ageMode == .preschool ? "おてつだい" : "AIの接続先") {
                    Picker("AIの接続先", selection: $aiSettings.providerType) {
                        ForEach(AIProviderType.allCases) { provider in
                            Text(provider.displayName).tag(provider)
                        }
                    }
                    .pickerStyle(.segmented)
                    Text(appSettings.ageMode == .preschool
                         ? "サーバーを えらぶと、といと こたえと りゆうを おくって、AIが つぎの といを かんがえるよ。"
                         : "最初の選択肢は共通です。サーバーを選ぶと、問い・回答・理由・年齢モードを分析サーバーに送信し、OpenAIで次の問いを作ります。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if aiSettings.providerType == .server {
                    Section("サーバーのアドレス") {
                        TextField("http://localhost:3000/analyze", text: $aiSettings.serverURLString)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                    }
                }
                
                Section {
                    Picker("季節", selection: $seasonSelection) {
                        ForEach(ThoughtTreeSeasonSelection.allCases) { selection in
                            Text(selection.displayName).tag(selection)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                } header: {
                    Text("考えの木の季節")
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle(appSettings.ageMode == .preschool ? "おてつだいを かえる" : "AI設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(appSettings.ageMode == .preschool ? "できた" : "完了") { dismiss() }
                }
            }
        }
        .seasonalAppBackground()
        .presentationDetents([.medium])
    }
}

private struct AgeModeSelectionView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List(AgeMode.allCases) { mode in
                Button {
                    appSettings.ageMode = mode
                    dismiss()
                } label: {
                    HStack {
                        Text(mode.displayName)
                        Spacer()
                        if mode == appSettings.ageMode { Image(systemName: "checkmark").foregroundStyle(.tint) }
                    }
                }
                .seasonalPrimaryText()
            }
            .scrollContentBackground(.hidden)
            .navigationTitle(appSettings.ageMode.uiText.text("年代モード", preschool: "どれに する？"))
            .navigationBarTitleDisplayMode(.inline)
        }
        .seasonalAppBackground()
        .presentationDetents([.medium])
    }
}
