import SwiftUI
import UIKit

//ダジャレカード図鑑
struct PhilosopherPunCardCollectionView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    @AppStorage(PhilosopherPunCardCollectionStorage.userDefaultsKey)
    private var collectedCardIDs = "[]"
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(spacing: 6) {
                    Image(systemName: "sparkles.rectangle.stack.fill")
                        .font(.title2)
                        .foregroundStyle(season.accentTextColor)
                    Text(copy.text("哲学者ダジャレカード図鑑", preschool: "てつがくしゃ カードずかん"))
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                    Text(copy.text("集めたカードを見てみよう", preschool: "あつめた カードを みてみよう"))
                        .font(.subheadline)
                        .foregroundStyle(season.secondaryTextColor)
                    Text("\(ownedIDs.count) / \(FunBookSampleData.philosopherPunCards.count)")
                        .font(.headline.monospacedDigit())
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(.thinMaterial, in: Capsule())
                }
                
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(FunBookSampleData.philosopherPunCards.sorted { $0.cardNumber < $1.cardNumber }) { card in
                        if ownedIDs.contains(card.id) {
                            NavigationLink { PhilosopherPunCardDetailView(item: card) } label: {
                                PhilosopherPunCardThumbnail(item: card, isOwned: true, child: child)
                            }
                            .buttonStyle(.plain)
                        } else {
                            PhilosopherPunCardThumbnail(item: card, isOwned: false, child: child)
                                .accessibilityLabel(copy.text("未所持のカード", preschool: "まだ もっていない カード"))
                        }
                    }
                }
            }
            .padding(16)
        }
        .screenBackground()
        .navigationTitle(copy.text("カード図鑑", preschool: "カードずかん"))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var ownedIDs: Set<String> {
        PhilosopherPunCardCollectionStorage.ids(from: collectedCardIDs)
    }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var child: Bool { appSettings.ageMode == .preschool }
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
}

//哲学者カード
private struct PhilosopherPunCardThumbnail: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let item: PhilosopherPunCardItem
    let isOwned: Bool
    let child: Bool
    
    var body: some View {
        VStack(spacing: 7) {
            HStack {
                Text(String(format: "No.%02d", item.cardNumber))
                Spacer()
                Text(isOwned ? String(repeating: "★", count: item.starRank) : "？？？")
            }
            .font(.system(size: 9, weight: .black, design: .rounded))
            
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(isOwned ? season.subButtonBackgroundColor.opacity(0.72) : Color(red: 0.55, green: 0.61, blue: 0.70).opacity(0.24))
                if isOwned, UIImage(named: item.imageName) != nil {
                    Image(item.imageName)
                        .resizable()
                        .scaledToFit()
                        .padding(4)
                } else {
                    Text("?")
                        .font(.system(size: 58, weight: .black, design: .rounded))
                        .foregroundStyle(season.cardSecondaryTextColor.opacity(0.58))
                }
            }
            .frame(height: 128)
            
            Text(isOwned ? item.philosopherName : "？？？")
                .font(.subheadline.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.72)
            Text(isOwned ? (child ? item.preschoolType : item.type) : "まだ ひみつ")
                .font(.caption2.bold())
                .foregroundStyle(season.cardSecondaryTextColor)
                .lineLimit(1)
            if isOwned {
                Text(child ? item.preschoolPun : item.pun)
                    .font(.caption2)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(minHeight: 30, alignment: .top)
            } else {
                Text("カードを引くと開きます")
                    .font(.caption2)
                    .foregroundStyle(season.cardMutedTextColor)
                    .frame(minHeight: 30, alignment: .top)
            }
        }
        .seasonalSurfacePrimaryText()
        .padding(10)
        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 21))
        .overlay {
            RoundedRectangle(cornerRadius: 21)
                .stroke(isOwned ? season.cardAccessoryColor.opacity(0.55) : Color.white.opacity(0.5), lineWidth: 2)
        }
        .shadow(color: isOwned ? season.cardAccessoryColor.opacity(0.18) : .clear, radius: 8, y: 4)
        .saturation(isOwned ? 1 : 0.15)
        .opacity(isOwned ? 1 : 0.72)
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

private struct PhilosopherPunCardDetailView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let item: PhilosopherPunCardItem
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(String(format: "カード No.%02d", item.cardNumber))
                    .font(.caption.bold().monospaced())
                Text(String(repeating: "★", count: item.starRank) + String(repeating: "☆", count: 5 - item.starRank))
                    .foregroundStyle(season.accentTextColor)
                Group {
                    if UIImage(named: item.imageName) != nil {
                        Image(item.imageName).resizable().scaledToFit()
                    } else {
                        Image(systemName: "person.crop.square.fill").resizable().scaledToFit()
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 260, maxHeight: 320)
                .background(season.subButtonBackgroundColor.opacity(0.7), in: RoundedRectangle(cornerRadius: 24))
                Text(item.philosopherName).font(.title.bold())
                Text("「\(child ? item.preschoolPun : item.pun)」")
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)
                Text(child ? item.preschoolType : item.type)
                    .font(.caption.bold())
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(season.buttonBackgroundColor, in: Capsule())
                
                if let philosopher = SampleData.philosophers.first(where: { $0.name == item.philosopherName }) {
                    NavigationLink { PhilosopherDetailView(philosopher: philosopher) } label: {
                        Label(copy.text("この人をもっと知る", preschool: "この ひとを もっと しる"), systemImage: "person.text.rectangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SeasonalPrimaryButtonStyle())
                }
            }
            .seasonalSurfacePrimaryText()
            .padding(18)
            .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 28))
            .padding(16)
        }
        .screenBackground()
        .navigationTitle(item.philosopherName)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var child: Bool { appSettings.ageMode == .preschool }
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}
