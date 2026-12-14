import SwiftUI
import UIKit

//ダジャレカード
struct PhilosopherPunCardView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    @AppStorage("philosopherPunCardLastDrawDate") private var lastDrawDate: Double = 0
    @AppStorage("philosopherPunCardLastCardID") private var lastCardID = ""
    @AppStorage(PhilosopherPunCardCollectionStorage.userDefaultsKey) private var collectedCardIDs = "[]"
    @State private var item: PhilosopherPunCardItem?
    @State private var isOpening = false
    @State private var cardRotation = 0.0
    @State private var sparkleScale = 0.5
    
    var body: some View {
        FunBookScreen(
            title: copy.text("哲学者ダジャレカード", preschool: "てつがくしゃカード"),
            subtitle: item == nil
            ? copy.text("今日の1枚を引いてみよう", preschool: "きょうの カードを ひいてみよう")
            : copy.text("今日だけの哲学者に会えました", preschool: "きょうの てつがくしゃに あえたよ"),
            icon: "rectangle.stack.badge.plus"
        ) {
            if let item {
                punCard(item)
                    .transition(.scale(scale: 0.72).combined(with: .opacity))
            } else {
                PunCardBackView(isOpening: isOpening, rotation: cardRotation)
                    .overlay { sparkles }
            }
        } actions: {
            if item == nil || allowsRepeatedDailyAction {
                Button { drawToday() } label: {
                    Label(copy.text("今日のカードを引く", preschool: "きょうの カードを ひく"), systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SeasonalPrimaryButtonStyle())
                .disabled(isOpening)
            }
            if let item {
#if !DEBUG
                dailyLimitMessage(
                    title: copy.text("今日はもう引きました", preschool: "きょうは もう ひいたよ"),
                    subtitle: copy.text("また明日、新しいカードが引けます", preschool: "また あした")
                )
#endif
                if let philosopher = philosopher(for: item) {
                    NavigationLink { PhilosopherDetailView(philosopher: philosopher) } label: {
                        Label(copy.text("この人をもっと知る", preschool: "この ひとを もっと しる"), systemImage: "person.text.rectangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SeasonalPrimaryButtonStyle())
                }
            }
            
            NavigationLink { PhilosopherPunCardCollectionView() } label: {
                Label(copy.text("カード図鑑を見る", preschool: "カードずかんを みる"), systemImage: "rectangle.grid.2x2.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SeasonalSecondaryButtonStyle())
            
            Button { dismiss() } label: {
                Label(copy.text("本棚へ戻る", preschool: "ほんだなへ もどる"), systemImage: "books.vertical.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SeasonalSecondaryButtonStyle())
        }
        .navigationTitle(copy.text("哲学者ダジャレカード", preschool: "てつがくしゃカード"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: restoreTodayResult)
    }
    
    private func punCard(_ item: PhilosopherPunCardItem) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text(String(format: "カード No.%02d", item.cardNumber))
                    .font(.caption2.weight(.black)).tracking(1.2)
                Spacer()
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { rank in
                        Image(systemName: rank <= item.starRank ? "star.fill" : "star")
                    }
                }
                .font(.caption.bold())
                .foregroundStyle(season.accentTextColor)
            }
            
            ZStack {
                collectiblePattern
                Group {
                    if UIImage(named: item.imageName) != nil {
                        Image(item.imageName).resizable().scaledToFit()
                    } else {
                        Image(systemName: "person.crop.square.fill").resizable().scaledToFit()
                            .foregroundStyle(season.cardAccessoryColor)
                    }
                }
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, minHeight: 210, maxHeight: 226)
            .background(season.subButtonBackgroundColor.opacity(0.66), in: RoundedRectangle(cornerRadius: 22))
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay { RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.72), lineWidth: 2) }
            
            Text(item.philosopherName)
                .font(.system(size: 22, weight: .black, design: .rounded))
            Text("「\(child ? item.preschoolPun : item.pun)」")
                .font(.title3.bold()).multilineTextAlignment(.center)
                .lineSpacing(5).fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 8)
            HStack {
                Label(child ? item.preschoolType : item.type, systemImage: "bolt.fill")
                    .font(.caption.bold())
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(season.buttonBackgroundColor, in: Capsule())
                Spacer()
                todayBadge(copy.text("今日の1枚", preschool: "きょうの 1まい"))
            }
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(season.contentCardBackgroundColor)
                .overlay {
                    LinearGradient(colors: [.white.opacity(0.44), season.cardAccessoryColor.opacity(0.13), .clear], startPoint: .topLeading, endPoint: .bottomTrailing)
                        .clipShape(RoundedRectangle(cornerRadius: 28))
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 28)
                .stroke(LinearGradient(colors: [.white, season.cardAccessoryColor, .white.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 3)
        }
        .shadow(color: season.cardAccessoryColor.opacity(0.28), radius: 12, y: 7)
    }
    
    private var collectiblePattern: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(0..<14, id: \.self) { index in
                    Image(systemName: index.isMultiple(of: 3) ? "star.fill" : "sparkle")
                        .font(.system(size: CGFloat(9 + index % 4 * 3)))
                        .foregroundStyle(index.isMultiple(of: 2) ? .white.opacity(0.62) : season.cardAccessoryColor.opacity(0.28))
                        .position(
                            x: geometry.size.width * CGFloat((index * 37) % 100) / 100,
                            y: geometry.size.height * CGFloat((index * 53 + 11) % 100) / 100
                        )
                }
                LinearGradient(colors: [.clear, .white.opacity(0.23), .clear], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .rotationEffect(.degrees(-12))
            }
        }
    }
    
    private var sparkles: some View {
        ZStack {
            ForEach(0..<6, id: \.self) { index in
                Image(systemName: "sparkle")
                    .foregroundStyle(season.cardAccessoryColor)
                    .offset(x: CGFloat([-105, -76, 82, 108, -22, 30][index]),
                            y: CGFloat([-80, 72, -66, 54, -116, 108][index]))
            }
        }
        .scaleEffect(sparkleScale)
        .opacity(isOpening ? 1 : 0)
    }
    
    private func philosopher(for item: PhilosopherPunCardItem) -> Philosopher? {
        SampleData.philosophers.first { $0.name == item.philosopherName }
    }
    
    private func restoreTodayResult() {
#if DEBUG
        item = nil
        isOpening = false
        cardRotation = 0
        sparkleScale = 0.5
        return
#else
        guard Calendar.current.isDateInToday(Date(timeIntervalSince1970: lastDrawDate)),
              let saved = FunBookSampleData.philosopherPunCards.first(where: { $0.id == lastCardID }) else {
            item = nil
            return
        }
        item = saved
        collect(saved.id)
#endif
    }
    
    private func drawToday() {
#if DEBUG
        guard !isOpening else { return }
        item = nil
        cardRotation = 0
        sparkleScale = 0.5
#else
        guard item == nil, !isOpening else { return }
#endif
        let candidates = FunBookSampleData.philosopherPunCards.filter { $0.id != lastCardID }
        guard let drawn = (candidates.isEmpty ? FunBookSampleData.philosopherPunCards : candidates).randomElement() else { return }
        lastDrawDate = Date().timeIntervalSince1970
        lastCardID = drawn.id
        collect(drawn.id)
        isOpening = true
        withAnimation(.easeInOut(duration: 0.14).repeatCount(4, autoreverses: true)) { cardRotation = 12 }
        withAnimation(.easeOut(duration: 0.45)) { sparkleScale = 1.25 }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(580))
            withAnimation(.easeInOut(duration: 0.38)) { cardRotation = 180 }
            try? await Task.sleep(for: .milliseconds(280))
            withAnimation(.spring(response: 0.55, dampingFraction: 0.68)) {
                item = drawn
                isOpening = false
                sparkleScale = 0.5
            }
        }
    }
    
    private func collect(_ id: String) {
        var ids = PhilosopherPunCardCollectionStorage.ids(from: collectedCardIDs)
        ids.insert(id)
        collectedCardIDs = PhilosopherPunCardCollectionStorage.storedValue(from: ids)
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var allowsRepeatedDailyAction: Bool {
#if DEBUG
        true
#else
        false
#endif
    }
}

//ヘンテコスロット
struct WackyPhilosophySlotView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    @AppStorage("wackyPhilosophySlotLastSpinDate") private var lastSpinDate: Double = 0
    @AppStorage("wackyPhilosophySlotLastResultID") private var lastResultID = ""
    @State private var item: WackyPhilosophySlotItem?
    @State private var previewWords = ["？", "？", "？"]
    @State private var isSpinning = false
    @State private var stoppedReelCount = 0
    
    var body: some View {
        FunBookScreen(
            title: copy.text("へんてこ問いスロット", preschool: "へんてこ といスロット"),
            subtitle: copy.text("今日だけの変な組み合わせを回そう", preschool: "きょうの へんな ことばを まわそう"),
            icon: "die.face.5.fill"
        ) {
            VStack(spacing: 18) {
                SlotReelsView(words: displayedWords, isSpinning: isSpinning, stoppedReelCount: stoppedReelCount)
                if let item {
                    VStack(spacing: 10) {
                        Label(copy.text("今日のへんてこ問い", preschool: "きょうの へんてこ とい"), systemImage: "party.popper.fill")
                            .font(.caption.bold()).foregroundStyle(season.cardAccessoryColor)
                        Text(child ? item.preschoolQuestion : item.question)
                            .font(.title3.bold()).multilineTextAlignment(.center)
                            .lineSpacing(5).fixedSize(horizontal: false, vertical: true)
                        Divider().opacity(0.45)
                        HStack(alignment: .top, spacing: 7) {
                            Image(systemName: "bubble.left.fill")
                            VStack(alignment: .leading, spacing: 3) {
                                Text(copy.text("今日のツッコミ", preschool: "きょうの ツッコミ")).font(.caption2.bold())
                                Text(child ? item.preschoolComeback : item.comeback).font(.subheadline.bold())
                            }
                        }
                        .foregroundStyle(season.cardSecondaryTextColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(11)
                        .background(season.subButtonBackgroundColor.opacity(0.72), in: RoundedRectangle(cornerRadius: 14))
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    Text(copy.text("今日はどんな問いができるかな？", preschool: "どんな といが できるかな？"))
                        .font(.subheadline).foregroundStyle(season.cardMutedTextColor)
                }
            }
        } actions: {
            if item == nil || allowsRepeatedDailyAction {
                Button { spinToday() } label: {
                    Label(copy.text("今日のスロットを回す", preschool: "きょうの スロットを まわす"), systemImage: "arrow.triangle.2.circlepath")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SeasonalPrimaryButtonStyle())
                .disabled(isSpinning)
            }
#if !DEBUG
            if item != nil {
                dailyLimitMessage(
                    title: copy.text("今日はもう回しました", preschool: "きょうは もう まわしたよ"),
                    subtitle: copy.text("また明日、へんな問いに出会えます", preschool: "また あした")
                )
            }
#endif
            
            Button { dismiss() } label: {
                Label(copy.text("本棚へ戻る", preschool: "ほんだなへ もどる"), systemImage: "books.vertical.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SeasonalSecondaryButtonStyle())
        }
        .navigationTitle(copy.text("へんてこ問いスロット", preschool: "へんてこ といスロット"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: restoreTodayResult)
    }
    
    private var displayedWords: [String] {
        if let item { return child ? item.preschoolWords : item.words }
        return previewWords
    }
    
    private func restoreTodayResult() {
#if DEBUG
        item = nil
        previewWords = ["？", "？", "？"]
        isSpinning = false
        stoppedReelCount = 0
        return
#else
        guard Calendar.current.isDateInToday(Date(timeIntervalSince1970: lastSpinDate)),
              let saved = FunBookSampleData.wackySlots.first(where: { $0.id == lastResultID }) else {
            item = nil
            previewWords = ["？", "？", "？"]
            stoppedReelCount = 0
            return
        }
        item = saved
        previewWords = child ? saved.preschoolWords : saved.words
        stoppedReelCount = 3
#endif
    }
    
    private func spinToday() {
#if DEBUG
        guard !isSpinning else { return }
        item = nil
        previewWords = ["？", "？", "？"]
        stoppedReelCount = 0
#else
        guard item == nil, !isSpinning else { return }
#endif
        let candidates = FunBookSampleData.wackySlots.filter { $0.id != lastResultID }
        guard let result = (candidates.isEmpty ? FunBookSampleData.wackySlots : candidates).randomElement() else { return }
        lastSpinDate = Date().timeIntervalSince1970
        lastResultID = result.id
        isSpinning = true
        stoppedReelCount = 0
        Task { @MainActor in
            for _ in 0..<8 {
                if let sample = FunBookSampleData.wackySlots.randomElement() {
                    withAnimation(.easeOut(duration: 0.08)) {
                        previewWords = child ? sample.preschoolWords : sample.words
                    }
                }
                try? await Task.sleep(for: .milliseconds(90))
            }
            let resultWords = child ? result.preschoolWords : result.words
            for index in 0..<3 {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.58)) {
                    previewWords[index] = resultWords[index]
                    stoppedReelCount = index + 1
                }
                try? await Task.sleep(for: .milliseconds(220))
            }
            withAnimation(.spring(response: 0.52, dampingFraction: 0.72)) {
                item = result
                isSpinning = false
            }
        }
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var allowsRepeatedDailyAction: Bool {
#if DEBUG
        true
#else
        false
#endif
    }
}

private struct PunCardBackView: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let isOpening: Bool
    let rotation: Double
    
    var body: some View {
        ZStack {
            ForEach(0..<5, id: \.self) { index in
                Image(systemName: "sparkle")
                    .foregroundStyle(season.cardAccessoryColor)
                    .offset(x: CGFloat([-86, -54, 58, 82, 0][index]), y: CGFloat([-64, 62, -70, 42, -98][index]))
                    .opacity(isOpening ? 1 : 0.52)
            }
            RoundedRectangle(cornerRadius: 24)
                .fill(season.buttonBackgroundColor)
                .frame(width: 172, height: 232)
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(style: StrokeStyle(lineWidth: 3, dash: [7, 5]))
                        .foregroundStyle(season.cardAccessoryColor.opacity(0.62))
                        .padding(10)
                }
                .overlay {
                    VStack(spacing: 13) {
                        Image(systemName: "person.fill.questionmark")
                            .font(.system(size: 47, weight: .bold))
                        Text("きょうのカード").font(.caption2.bold())
                    }
                    .foregroundStyle(season.buttonTextColor)
                }
                .shadow(color: season.cardAccessoryColor.opacity(0.22), radius: 12, y: 7)
                .rotationEffect(.degrees(isOpening ? 5 : -3))
                .rotation3DEffect(.degrees(rotation), axis: (x: 0, y: 1, z: 0))
                .offset(x: isOpening ? 4 : 0)
        }
        .frame(minHeight: 255)
        .accessibilityLabel("未開封の哲学者カード")
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

private struct SlotReelsView: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let words: [String]
    let isSpinning: Bool
    let stoppedReelCount: Int
    
    var body: some View {
        HStack(spacing: 7) {
            ForEach(Array(words.prefix(3).enumerated()), id: \.offset) { index, word in
                Text(word)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.68)
                    .frame(maxWidth: .infinity, minHeight: 82)
                    .padding(.horizontal, 4)
                    .background(index == 1 ? season.buttonBackgroundColor : season.subButtonBackgroundColor, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(season.cardAccessoryColor.opacity(0.5), lineWidth: 2))
                    .shadow(color: season.cardAccessoryColor.opacity(index < stoppedReelCount ? 0.24 : 0.1), radius: 6, y: 3)
                    .offset(y: isSpinning && index >= stoppedReelCount ? CGFloat([-5, 6, -4][index]) : 0)
                    .rotationEffect(.degrees(isSpinning && index >= stoppedReelCount ? Double([-2, 2, -1][index]) : 0))
                    .scaleEffect(index < stoppedReelCount ? 1.04 : 1)
            }
        }
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

private func todayBadge(_ text: String) -> some View {
    Label(text, systemImage: "star.fill")
        .font(.caption.bold())
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.white.opacity(0.48), in: Capsule())
}

private func dailyLimitMessage(title: String, subtitle: String) -> some View {
    VStack(spacing: 3) {
        Label(title, systemImage: "checkmark.seal.fill").font(.subheadline.bold())
        Text(subtitle).font(.caption)
    }
    .seasonalSurfacePrimaryText()
    .frame(maxWidth: .infinity)
    .padding(.vertical, 8)
}

private struct FunBookScreen<Card: View, Actions: View>: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let title: String
    let subtitle: String
    let icon: String
    @ViewBuilder let card: Card
    @ViewBuilder let actions: Actions
    
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Image(systemName: icon).font(.system(size: 36)).foregroundStyle(season.primaryTextColor)
                Text(title).font(.title.bold()).seasonalPrimaryText()
                Text(subtitle).font(.subheadline).multilineTextAlignment(.center).seasonalSecondaryText()
                card
                    .seasonalSurfacePrimaryText()
                    .padding(18)
                    .frame(maxWidth: .infinity, minHeight: 286)
                    .background(season.contentCardBackgroundColor.opacity(0.96), in: RoundedRectangle(cornerRadius: 26))
                    .overlay { RoundedRectangle(cornerRadius: 26).stroke(season.cardAccessoryColor.opacity(0.2), lineWidth: 1) }
                    .shadow(color: Color.black.opacity(0.13), radius: 13, y: 6)
                VStack(spacing: 11) { actions }
            }
            .padding()
        }
        .screenBackground()
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}
