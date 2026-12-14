import SwiftUI

//今日の名言カード
struct QuoteCardView: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    let quote: QuoteOfTheDay
    let ageMode: AgeMode
    let philosopher: Philosopher?
    var compact = false
    
    private var child: Bool { ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    
    var body: some View {
        Group {
            if let philosopher {
                NavigationLink { PhilosopherDetailView(philosopher: philosopher) } label: { cardContent }
                    .buttonStyle(.plain)
            } else {
                cardContent
            }
        }
    }
    
    @ViewBuilder private var cardContent: some View {
        if compact {
            compactContent
        } else {
            regularContent
        }
    }
    
    //小名言カード
    private var compactContent: some View {
        HStack(alignment: .center, spacing: 6) {
            VStack(spacing: 4) {
                portrait(size: 78, cornerRadius: 22)
                Text(quote.authorName)
                    .font(.caption.bold())
                    .foregroundStyle(season.quoteAuthorTextColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .frame(width: 82)
            
            SeasonalSpeechBubble(
                compact: true,
                fallbackColor: Color.indigo.opacity(0.07),
                brightnessOverlayOpacity: 0.28,
                minimumHeight: 118,
                verticalInsetAdjustment: 1,
                horizontalInsetAdjustment: 1
            ) {
                HStack(spacing: 5) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(quote.formattedQuote(for: ageMode))
                            .font(.body.weight(.semibold))
                            .lineLimit(3)
                            .minimumScaleFactor(0.86)
                            .lineSpacing(3)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if let attribution = quote.displayedAttribution(for: ageMode) {
                            Text(attribution)
                                .font(.caption2)
                                .lineLimit(2)
                        }
                    }
                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                }
                .foregroundStyle(season.quoteBubbleTextColor)
            }
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(season.quoteCardBackgroundGradient, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(season.quoteCardBorderColor.opacity(0.65), lineWidth: 0.7)
        }
    }
    
    //名言カード
    private var regularContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(child ? "きょうの ことば" : "今日の名言", systemImage: "quote.bubble.fill")
                    .font(.caption.bold()).foregroundStyle(.indigo)
                Spacer()
                Text(child ? "この ひとの みかたから" : "この人の視点から")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            
            HStack(alignment: .center, spacing: 13) {
                portrait(size: 76, cornerRadius: 24)
                VStack(alignment: .leading, spacing: 4) {
                    Text(quote.authorName)
                        .font(.headline).foregroundStyle(.indigo)
                    Text(child ? "かんがえた ひと" : "哲学者・思想家")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Text(quote.formattedQuote(for: ageMode))
                .font(.headline)
                .lineSpacing(4)
                .foregroundStyle(.primary)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            if quote.displayedKind(for: ageMode) == .directQuote {
                Text("― \(quote.authorName)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if let attribution = quote.displayedAttribution(for: ageMode) {
                Text(attribution)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            SeasonalSpeechBubble(fallbackColor: Color.indigo.opacity(0.07)) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("ひとこと")
                        .font(.caption.bold())
                        .foregroundStyle(season.speechBubbleSecondaryTextColor)
                    Text(quote.displayedDescription(for: ageMode))
                        .font(.subheadline)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            
            if philosopher != nil {
                HStack {
                    Spacer()
                    Label(
                        child ? "この ひとを もっと しる" : "\(quote.authorName)をもっと知る",
                        systemImage: "chevron.right"
                    )
                    .font(.caption.bold()).foregroundStyle(.indigo)
                }
            }
        }
        
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color.indigo.opacity(0.1), Color.purple.opacity(0.05), Color(.systemBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 22)
        )
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.indigo.opacity(0.12)))
    }
    
    
    @ViewBuilder private func portrait(size: CGFloat, cornerRadius: CGFloat) -> some View {
        if !quote.imageName.isEmpty {
            Image(quote.imageName)
                .resizable()
                .scaledToFit()
                .padding(3)
                .frame(width: size, height: size)
                .background(
                    quote.imageAccentColor ?? Color.white.opacity(0.82),
                    in: RoundedRectangle(cornerRadius: cornerRadius)
                )
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(season.cardAccessoryColor.opacity(0.16), lineWidth: 1))
        } else {
            Text(quote.placeholderEmoji)
                .font(.system(size: 32))
                .frame(width: size, height: size)
                .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: cornerRadius))
                .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(season.cardAccessoryColor.opacity(0.14), lineWidth: 0.8))
        }
    }
}
