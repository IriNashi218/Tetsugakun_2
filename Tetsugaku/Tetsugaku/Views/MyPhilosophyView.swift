import SwiftUI

//本棚
struct MyPhilosophyView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    private enum Book: String, Identifiable {
        case pastPlaza, recent, themes, mystery, changed, definitions, favorites, secret
        
        var id: String { rawValue }
    }
    
    private let upperBooks: [Book] = [.pastPlaza, .recent, .themes, .mystery]
    private let lowerBooks: [Book] = [.changed, .definitions, .favorites, .secret]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                NavigationLink {
                    StillThinkingSessionsView()
                } label: {
                    Label(StillThinkingCopy(ageMode: appSettings.ageMode).title, systemImage: "hourglass")
                        .font(.headline)
                        .foregroundStyle(season.subButtonTextColor)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(season.subButtonBackgroundColor, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                
                BookshelfView(season: season) {
                    shelfRow(upperBooks, height: 212, tiltedBook: .mystery)
                    shelfRow(lowerBooks, height: 198)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 4)
        }
        .screenBackground()
        .navigationTitle(copy.myPhilosophy)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var header: some View {
        HStack(spacing: 14) {
            Image(systemName: "books.vertical.fill")
                .font(.system(size: 28))
                .foregroundStyle(season.buttonTextColor)
                .frame(width: 54, height: 54)
                .background(season.buttonBackgroundColor, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(copy.text("わたしの考えの本棚", preschool: "わたしの ほんだな"))
                    .font(.title3.bold())
                    .seasonalPrimaryText()
                Text(copy.text("考えを選んで、考えを読み返そう", preschool: "ほんを えらんで みてみよう"))
                    .font(.caption)
                    .seasonalSecondaryText()
            }
            Spacer(minLength: 0)
        }
    }
    
    private func shelfRow(_ books: [Book], height: CGFloat, tiltedBook: Book? = nil) -> some View {
        BookshelfRowView(shelfColor: shelfColor) {
            ForEach(Array(books.enumerated()), id: \.element.id) { index, book in
                NavigationLink {
                    destination(for: book)
                } label: {
                    let style = bookStyle(for: book, index: index)
                    SpineBookCardView(
                        title: bookSpineTitle(book),
                        icon: bookIcon(book),
                        colors: style.colors,
                        textColor: style.textColor,
                        height: height - CGFloat(index % 2) * 9,
                        specialSymbol: specialSymbol(for: book)
                    )
                }
                .buttonStyle(BookPressButtonStyle())
                .rotationEffect(.degrees(book == tiltedBook ? 7 : 0), anchor: .bottomLeading)
                .zIndex(book == tiltedBook ? 1 : 0)
                .accessibilityLabel(bookTitle(book))
            }
        }
    }
    
    @ViewBuilder
    private func destination(for book: Book) -> some View {
        switch book {
        case .pastPlaza: PastThemePlazaListView()
        case .recent: RecentThinkingSessionsView()
        case .themes: ThemeShelfView(onlyRepeatedThemes: false)
        case .mystery: PhilosopherPunCardView()
        case .changed: ThemeShelfView(onlyRepeatedThemes: true)
        case .definitions: DefinitionHistoryView()
        case .favorites: FavoriteItemsView()
        case .secret: WackyPhilosophySlotView()
        }
    }
    
    private func bookTitle(_ book: Book) -> String {
        switch book {
        case .pastPlaza: copy.text("これまでのテーマ広場", preschool: "これまでの テーマ")
        case .recent: copy.text("最近考えたこと", preschool: "さいきんの かんがえ")
        case .themes: copy.text("テーマ別に見る", preschool: "といごとに みる")
        case .mystery: copy.text("ふしぎな本", preschool: "ふしぎな ほん")
        case .changed: copy.text("考えが変わったテーマ", preschool: "かわった かんがえ")
        case .definitions: copy.text("ことばの定義", preschool: "ことばの いみ")
        case .favorites: copy.text("お気に入り", preschool: "おきにいり")
        case .secret: copy.text("ひみつの本", preschool: "ひみつの ほん")
        }
    }
    
    private func bookSpineTitle(_ book: Book) -> String {
        switch book {
        case .pastPlaza: copy.text("これまでの\nテーマ広場", preschool: "これまでの\nテーマ")
        case .recent: copy.text("最近\n考えたこと", preschool: "さいきんの\nかんがえ")
        case .themes: copy.text("テーマ別に\n見る", preschool: "といごとに\nみる")
        case .mystery: copy.text("ふしぎな\n本", preschool: "ふしぎな\nほん")
        case .changed: copy.text("考えが変わった\nテーマ", preschool: "かわった\nかんがえ")
        case .definitions: copy.text("ことばの\n定義", preschool: "ことばの\nいみ")
        case .favorites: copy.text("お気に入り", preschool: "おきにいり")
        case .secret: copy.text("ひみつの\n本", preschool: "ひみつの\nほん")
        }
    }
    
    private func bookIcon(_ book: Book) -> String {
        switch book {
        case .pastPlaza: "calendar.badge.clock"
        case .recent: "clock.fill"
        case .themes: "square.grid.2x2.fill"
        case .mystery: "questionmark.diamond.fill"
        case .changed: "arrow.triangle.2.circlepath"
        case .definitions: "text.book.closed.fill"
        case .favorites: "star.fill"
        case .secret: "key.fill"
        }
    }
    
    private func specialSymbol(for book: Book) -> String? {
        switch book {
        case .mystery: "sparkles"
        case .secret: "moon.stars.fill"
        default: nil
        }
    }
    
    private func bookStyle(for book: Book, index: Int) -> (colors: [Color], textColor: Color) {
        if season == .winter {
            let palettes: [([Color], Color)] = [
                ([Color(red: 0.72, green: 0.84, blue: 0.96), Color(red: 0.54, green: 0.70, blue: 0.88)], season.cardPrimaryTextColor),
                ([Color(red: 0.82, green: 0.77, blue: 0.93), Color(red: 0.65, green: 0.61, blue: 0.83)], season.cardPrimaryTextColor),
                ([Color(red: 0.72, green: 0.91, blue: 0.91), Color(red: 0.50, green: 0.77, blue: 0.80)], season.cardPrimaryTextColor),
                ([Color(red: 0.94, green: 0.78, blue: 0.86), Color(red: 0.82, green: 0.61, blue: 0.74)], season.cardPrimaryTextColor),
                ([Color(red: 0.30, green: 0.40, blue: 0.64), Color(red: 0.16, green: 0.24, blue: 0.47)], Color(red: 0.94, green: 0.97, blue: 1.00))
            ]
            return palettes[(book == .secret ? 4 : index) % palettes.count]
        }
        if season == .summer {
            let palettes: [[Color]] = [
                [Color(red: 0.72, green: 0.90, blue: 0.98), Color(red: 0.51, green: 0.79, blue: 0.91)],
                [Color(red: 1.00, green: 0.94, blue: 0.65), Color(red: 0.94, green: 0.82, blue: 0.40)],
                [Color(red: 0.91, green: 0.97, blue: 0.97), Color(red: 0.71, green: 0.89, blue: 0.88)],
                [Color(red: 0.80, green: 0.89, blue: 0.96), Color(red: 0.56, green: 0.73, blue: 0.86)]
            ]
            return (palettes[index % palettes.count], season.cardPrimaryTextColor)
        }
        if season == .autumn {
            let palettes: [[Color]] = [
                [Color(red: 0.96, green: 0.74, blue: 0.57), Color(red: 0.82, green: 0.48, blue: 0.30)],
                [Color(red: 0.90, green: 0.90, blue: 0.70), Color(red: 0.66, green: 0.70, blue: 0.43)],
                [Color(red: 0.98, green: 0.90, blue: 0.75), Color(red: 0.88, green: 0.71, blue: 0.48)],
                [Color(red: 0.79, green: 0.55, blue: 0.45), Color(red: 0.61, green: 0.31, blue: 0.23)]
            ]
            let darkSpine = index % palettes.count == 3
            return (palettes[index % palettes.count], darkSpine ? Color(red: 1.00, green: 0.96, blue: 0.89) : season.cardPrimaryTextColor)
        }
        let base = [season.buttonBackgroundColor, season.subButtonBackgroundColor, season.contentCardBackgroundColor, season.inputBackgroundColor][index % 4]
        return ([base, base.opacity(0.72)], season.cardPrimaryTextColor)
    }
    
    private var shelfColor: Color {
        season == .winter ? Color(red: 0.34, green: 0.39, blue: 0.52) : Color(red: 0.52, green: 0.35, blue: 0.24)
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

//本棚パーツ
private struct BookshelfView<Content: View>: View {
    let season: ThoughtTreeSeason
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(spacing: 17) {
            content
        }
        .padding(.horizontal, 12)
        .padding(.top, 22)
        .padding(.bottom, 18)
        .background(
            LinearGradient(
                colors: [season.contentCardBackgroundColor.opacity(0.52), season.subButtonBackgroundColor.opacity(0.28)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(season == .winter ? 0.22 : 0.34), lineWidth: 1)
        }
    }
}

private struct BookshelfRowView<Content: View>: View {
    let shelfColor: Color
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 7) {
                content
            }
            .padding(.horizontal, 5)
            
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [shelfColor.opacity(0.82), shelfColor, shelfColor.opacity(0.68)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 15)
                .overlay(alignment: .top) {
                    Rectangle().fill(Color.white.opacity(0.27)).frame(height: 2)
                }
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Color.black.opacity(0.12)).frame(height: 3)
                }
                .shadow(color: Color.black.opacity(0.22), radius: 5, y: 5)
        }
    }
}

private struct SpineBookCardView: View {
    let title: String
    let icon: String
    let colors: [Color]
    let textColor: Color
    let height: CGFloat
    let specialSymbol: String?
    
    var body: some View {
        ZStack {
            UnevenRoundedRectangle(topLeadingRadius: 9, bottomLeadingRadius: 2, bottomTrailingRadius: 2, topTrailingRadius: 9)
                .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
            
            HStack(spacing: 0) {
                Rectangle().fill(Color.black.opacity(0.09)).frame(width: 4)
                Spacer()
                Rectangle().fill(Color.white.opacity(0.18)).frame(width: 3)
            }
            
            VStack(spacing: 6) {
                spineBand
                Image(systemName: icon)
                    .font(.body.bold())
                Text(title)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .lineLimit(4)
                    .minimumScaleFactor(0.72)
                Spacer(minLength: 2)
                if let specialSymbol {
                    HStack(spacing: 3) {
                        Image(systemName: "sparkle")
                        Image(systemName: specialSymbol)
                    }
                    .font(.caption2)
                } else {
                    Image(systemName: "chevron.right")
                        .font(.caption2.bold())
                        .opacity(0.64)
                }
                spineBand
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 8)
        }
        .foregroundStyle(textColor)
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
        .overlay {
            UnevenRoundedRectangle(topLeadingRadius: 9, bottomLeadingRadius: 2, bottomTrailingRadius: 2, topTrailingRadius: 9)
                .stroke(textColor.opacity(0.22), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.18), radius: 3, x: 2, y: 2)
        .contentShape(Rectangle())
    }
    
    private var spineBand: some View {
        Capsule()
            .fill(textColor.opacity(0.22))
            .frame(height: 4)
            .overlay(Capsule().stroke(Color.white.opacity(0.22), lineWidth: 0.5))
    }
}

private struct BookPressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .brightness(configuration.isPressed ? -0.03 : 0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}
