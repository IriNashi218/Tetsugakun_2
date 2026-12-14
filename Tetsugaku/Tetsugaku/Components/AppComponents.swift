import SwiftUI
import UIKit

// MARK: - 季節
enum ThoughtTreeSeason: String, CaseIterable {
    case spring, summer, autumn, winter
    
    static func season(for date: Date = Date(), calendar: Calendar = .current) -> Self {
        switch calendar.component(.month, from: date) {
        case 3...5: .spring
        case 6...8: .summer
        case 9...11: .autumn
        default: .winter
        }
    }
    
    var nextSeason: Self {
        switch self {
        case .spring: .summer
        case .summer: .autumn
        case .autumn: .winter
        case .winter: .spring
        }
    }
    
    var japaneseName: String {
        switch self {
        case .spring: "春"
        case .summer: "夏"
        case .autumn: "秋"
        case .winter: "冬"
        }
    }
    
    // MARK: - 季節ごとの画像
    var treeImageName: String {
        switch self {
        case .spring: "harunoki"
        case .summer: "natunoki"
        case .autumn: "akinoki"
        case .winter: "huyunoki"
        }
    }
    
    var sproutImageName: String {
        switch self {
        case .spring: "harunome"
        case .summer: "natunome"
        case .autumn: "akinome"
        case .winter: "huyunome"
        }
    }
    
    var leafImageName: String {
        switch self {
        case .spring: "harunohappa"
        case .summer: "natunohappa"
        case .autumn: "akinohappa"
        case .winter: "huyunohappa"
        }
    }
    
    var fruitImageName: String {
        switch self {
        case .spring: "harunomi"
        case .summer: "natunomi"
        case .autumn: "akinomi"
        case .winter: "huyunomi"
        }
    }
    
    var themeButtonImageName: String {
        switch self {
        case .spring: "harunozimen"
        case .summer: "natunozimen"
        case .autumn: "akinozimen"
        case .winter: "huyunozimen"
        }
    }
    
    var bottomQuestionIconName: String {
        switch self {
        case .spring: "toiharu"
        case .summer: "toinatu"
        case .autumn: "toiaki"
        case .winter: "toihuyu"
        }
    }
    
    var bottomWordIconName: String {
        switch self {
        case .spring: "kotobaharu"
        case .summer: "kotobanatu"
        case .autumn: "kotobaaki"
        case .winter: "kotobahuyu"
        }
    }
    
    var bottomLearnIconName: String {
        switch self {
        case .spring: "manabuharu"
        case .summer: "manabunatu"
        case .autumn: "manabuaki"
        case .winter: "manabuhuyu"
        }
    }
    
    var bottomShelfIconName: String {
        switch self {
        case .spring: "myrironharu"
        case .summer: "myriron"
        case .autumn: "myrironaki"
        case .winter: "myrironhuyu"
        }
    }
    
    var bottomPlazaIconName: String {
        switch self {
        case .spring: "taimurainharu"
        case .summer: "taimurainnatu"
        case .autumn: "taimurainaki"
        case .winter: "taimurainhuyu"
        }
    }
    
    var hasThemeButtonImage: Bool {
        UIImage(named: themeButtonImageName) != nil
    }
    
    var hasCompleteArtwork: Bool {
        UIImage(named: treeImageName) != nil
        && UIImage(named: leafImageName) != nil
        && UIImage(named: fruitImageName) != nil
    }
    
    var hasSproutArtwork: Bool {
        UIImage(named: sproutImageName) != nil
    }
    
    // MARK: - 背景と配色
    var treeBackgroundGradient: LinearGradient {
        let colors: [Color]
        switch self {
        case .spring:
            colors = [
                Color(red: 0.75, green: 0.93, blue: 0.89),
                Color(red: 0.83, green: 0.95, blue: 0.93),
                Color(red: 0.99, green: 0.85, blue: 0.90)
            ]
        case .summer:
            colors = [
                Color(red: 0.68, green: 0.88, blue: 0.98),
                Color(red: 0.84, green: 0.95, blue: 1.00),
                Color(red: 1.00, green: 0.97, blue: 0.78)
            ]
        case .autumn:
            colors = [
                Color(red: 0.94, green: 0.69, blue: 0.49),
                Color(red: 0.98, green: 0.86, blue: 0.67),
                Color(red: 0.84, green: 0.84, blue: 0.67)
            ]
        case .winter:
            colors = [
                Color(red: 0.08, green: 0.13, blue: 0.30),
                Color(red: 0.14, green: 0.23, blue: 0.44),
                Color(red: 0.10, green: 0.16, blue: 0.34)
            ]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    var homeBackgroundGradient: LinearGradient {
        let colors: [Color]
        switch self {
        case .spring:
            colors = [
                Color(red: 0.76, green: 0.94, blue: 0.91),
                Color(red: 0.84, green: 0.96, blue: 0.94),
                Color(red: 1.00, green: 0.89, blue: 0.93)
            ]
        case .summer:
            colors = [
                Color(red: 0.68, green: 0.87, blue: 0.98),
                Color(red: 0.82, green: 0.94, blue: 1.00),
                Color(red: 0.96, green: 0.98, blue: 0.91),
                Color(red: 1.00, green: 0.96, blue: 0.75)
            ]
        case .autumn:
            colors = [
                Color(red: 0.96, green: 0.76, blue: 0.58),
                Color(red: 1.00, green: 0.91, blue: 0.75),
                Color(red: 0.94, green: 0.91, blue: 0.76),
                Color(red: 0.82, green: 0.84, blue: 0.68)
            ]
        case .winter:
            colors = [
                Color(red: 0.40, green: 0.51, blue: 0.70),
                Color(red: 0.27, green: 0.40, blue: 0.62),
                Color(red: 0.16, green: 0.26, blue: 0.48),
                Color(red: 0.09, green: 0.15, blue: 0.34)
            ]
        }
        let usesVerticalGradient = self == .spring || self == .winter
        return LinearGradient(
            colors: colors,
            startPoint: usesVerticalGradient ? .top : .topLeading,
            endPoint: usesVerticalGradient ? .bottom : .bottomTrailing
        )
    }
    
    var secondaryScreenBackgroundGradient: LinearGradient {
        let colors: [Color]
        switch self {
        case .spring:
            colors = [
                Color(red: 0.76, green: 0.94, blue: 0.89),
                Color(red: 0.88, green: 0.93, blue: 0.93),
                Color(red: 0.99, green: 0.84, blue: 0.90)
            ]
        case .summer:
            colors = [
                Color(red: 0.70, green: 0.88, blue: 0.98),
                Color(red: 0.86, green: 0.95, blue: 1.00),
                Color(red: 0.99, green: 0.98, blue: 0.86)
            ]
        case .autumn:
            colors = [
                Color(red: 0.96, green: 0.77, blue: 0.60),
                Color(red: 0.99, green: 0.91, blue: 0.77),
                Color(red: 0.90, green: 0.90, blue: 0.76)
            ]
        case .winter:
            colors = [
                Color(red: 0.43, green: 0.53, blue: 0.72),
                Color(red: 0.28, green: 0.39, blue: 0.61),
                Color(red: 0.12, green: 0.19, blue: 0.40)
            ]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    var usesDarkTreeBackground: Bool { self == .winter }
    
    var accentColor: Color {
        switch self {
        case .spring: Color(red: 0.58, green: 0.32, blue: 0.40)
        case .summer: Color(red: 0.08, green: 0.34, blue: 0.43)
        case .autumn: Color(red: 0.66, green: 0.25, blue: 0.14)
        case .winter: Color(red: 0.43, green: 0.59, blue: 0.78)
        }
    }
    
    var subAccentColor: Color {
        switch self {
        case .spring: Color(red: 0.73, green: 0.90, blue: 0.86)
        case .summer: Color(red: 0.98, green: 0.88, blue: 0.45)
        case .autumn: Color(red: 0.42, green: 0.45, blue: 0.23)
        case .winter: Color(red: 0.36, green: 0.48, blue: 0.68)
        }
    }
    
    var homeLeafAccentColor: Color {
        switch self {
        case .spring: Color(red: 0.32, green: 0.56, blue: 0.50)
        case .summer: Color(red: 0.12, green: 0.43, blue: 0.50)
        case .autumn: Color(red: 0.38, green: 0.43, blue: 0.22)
        case .winter: Color(red: 0.68, green: 0.82, blue: 0.92)
        }
    }
    
    var homeFruitAccentColor: Color {
        switch self {
        case .spring: Color(red: 0.60, green: 0.35, blue: 0.42)
        case .summer: Color(red: 0.55, green: 0.45, blue: 0.16)
        case .autumn: Color(red: 0.60, green: 0.28, blue: 0.18)
        case .winter: Color(red: 0.72, green: 0.78, blue: 0.92)
        }
    }
    
    var accentTextColor: Color {
        switch self {
        case .spring: Color(red: 0.39, green: 0.24, blue: 0.29)
        case .summer: Color(red: 0.04, green: 0.25, blue: 0.31)
        case .autumn: Color(red: 0.35, green: 0.15, blue: 0.09)
        case .winter: Color(red: 0.90, green: 0.94, blue: 1.00)
        }
    }
    
    var primaryTextColor: Color {
        switch self {
        case .spring: Color(red: 0.15, green: 0.24, blue: 0.23)
        case .summer: Color(red: 0.04, green: 0.18, blue: 0.24)
        case .autumn: Color(red: 0.23, green: 0.12, blue: 0.08)
        case .winter: Color(red: 0.94, green: 0.97, blue: 1.00)
        }
    }
    
    var secondaryTextColor: Color {
        switch self {
        case .spring: Color(red: 0.46, green: 0.34, blue: 0.37)
        case .summer: Color(red: 0.25, green: 0.35, blue: 0.40)
        case .autumn: Color(red: 0.40, green: 0.28, blue: 0.21)
        case .winter: Color(red: 0.78, green: 0.85, blue: 0.94)
        }
    }
    
    var linkTextColor: Color {
        switch self {
        case .spring: Color(red: 0.55, green: 0.30, blue: 0.39)
        case .summer: Color(red: 0.05, green: 0.31, blue: 0.40)
        case .autumn: Color(red: 0.58, green: 0.24, blue: 0.13)
        case .winter: Color(red: 0.70, green: 0.82, blue: 0.96)
        }
    }
    
    var disabledTextColor: Color {
        self == .winter
        ? Color(red: 0.25, green: 0.32, blue: 0.46)
        : secondaryTextColor.opacity(0.52)
    }
    
    var buttonBackgroundColor: Color {
        switch self {
        case .spring: Color(red: 0.95, green: 0.78, blue: 0.84)
        case .summer: Color(red: 1.00, green: 0.91, blue: 0.55)
        case .autumn: Color(red: 0.94, green: 0.67, blue: 0.50)
        case .winter: Color(red: 0.88, green: 0.92, blue: 0.97)
        }
    }
    
    var buttonTextColor: Color {
        switch self {
        case .spring: Color(red: 0.43, green: 0.23, blue: 0.31)
        case .summer: Color(red: 0.04, green: 0.23, blue: 0.29)
        case .autumn: Color(red: 0.31, green: 0.14, blue: 0.08)
        case .winter: Color(red: 0.09, green: 0.16, blue: 0.34)
        }
    }
    
    var subButtonBackgroundColor: Color {
        switch self {
        case .spring: Color(red: 0.79, green: 0.92, blue: 0.89)
        case .summer: Color(red: 0.95, green: 0.98, blue: 1.00)
        case .autumn: Color(red: 0.90, green: 0.90, blue: 0.76)
        case .winter: Color(red: 0.92, green: 0.95, blue: 0.98)
        }
    }
    
    var subButtonTextColor: Color { buttonTextColor.opacity(0.92) }
    var selectedBackgroundColor: Color { buttonBackgroundColor.opacity(0.92) }
    var selectedTextColor: Color { buttonTextColor }
    var disabledBackgroundColor: Color {
        self == .winter
        ? Color(red: 0.73, green: 0.79, blue: 0.88)
        : subButtonBackgroundColor.opacity(0.46)
    }
    
    var cardPrimaryTextColor: Color {
        self == .winter ? Color(red: 0.09, green: 0.16, blue: 0.34) : primaryTextColor
    }
    var cardSecondaryTextColor: Color {
        self == .winter ? Color(red: 0.37, green: 0.44, blue: 0.58) : secondaryTextColor
    }
    
    
    var cardBodyTextColor: Color {
        self == .winter ? Color(red: 0.14, green: 0.21, blue: 0.44) : cardPrimaryTextColor
    }
    
    var cardMutedTextColor: Color {
        self == .winter ? Color(red: 0.37, green: 0.44, blue: 0.58) : cardSecondaryTextColor
    }
    
    var cardAccessoryColor: Color {
        self == .winter ? Color(red: 0.14, green: 0.21, blue: 0.44) : linkTextColor
    }
    
    var learningAccentColors: [Color] {
        switch self {
        case .spring:
            [
                Color(red: 0.48, green: 0.67, blue: 0.62),
                Color(red: 0.68, green: 0.48, blue: 0.55),
                Color(red: 0.39, green: 0.62, blue: 0.58),
                Color(red: 0.63, green: 0.43, blue: 0.51),
                Color(red: 0.53, green: 0.65, blue: 0.61)
            ]
        case .summer:
            [
                Color(red: 0.08, green: 0.35, blue: 0.45),
                Color(red: 0.22, green: 0.52, blue: 0.64),
                Color(red: 0.68, green: 0.53, blue: 0.12),
                Color(red: 0.12, green: 0.41, blue: 0.39),
                Color(red: 0.10, green: 0.27, blue: 0.43)
            ]
        case .autumn:
            [
                Color(red: 0.60, green: 0.24, blue: 0.14),
                Color(red: 0.43, green: 0.46, blue: 0.24),
                Color(red: 0.50, green: 0.27, blue: 0.16),
                Color(red: 0.72, green: 0.38, blue: 0.20),
                Color(red: 0.35, green: 0.39, blue: 0.22)
            ]
        case .winter:
            [
                Color(red: 0.14, green: 0.25, blue: 0.48),
                Color(red: 0.32, green: 0.48, blue: 0.67),
                Color(red: 0.23, green: 0.38, blue: 0.60),
                Color(red: 0.43, green: 0.57, blue: 0.73),
                Color(red: 0.18, green: 0.31, blue: 0.55)
            ]
        }
    }

    func learningAccentColor(at index: Int) -> Color {
        learningAccentColors[index % learningAccentColors.count]
    }
    
    var surfacePrimaryTextColor: Color { cardPrimaryTextColor }
    var surfaceSecondaryTextColor: Color { cardSecondaryTextColor }
    
    var contentCardBackgroundColor: Color {
        switch self {
        case .spring: Color(red: 0.88, green: 0.95, blue: 0.93)
        case .summer: Color(red: 0.96, green: 0.98, blue: 0.99)
        case .autumn: Color(red: 0.99, green: 0.94, blue: 0.84)
        case .winter: Color(red: 0.88, green: 0.92, blue: 0.97)
        }
    }
    
    var inputBackgroundColor: Color {
        switch self {
        case .spring: Color(red: 0.95, green: 0.91, blue: 0.93)
        case .summer: Color(red: 0.98, green: 0.99, blue: 0.96)
        case .autumn: Color(red: 0.98, green: 0.95, blue: 0.87)
        case .winter: Color(red: 0.96, green: 0.98, blue: 1.00)
        }
    }
    
    var choiceChipBackgroundColor: Color { subButtonBackgroundColor.opacity(self == .winter ? 0.94 : 0.72) }
    var choiceChipSelectedBackgroundColor: Color { buttonBackgroundColor.opacity(0.94) }
    
    // MARK: - 別の見方
    var differentViewCardBackgrounds: [Color] {
        switch self {
        case .summer:
            [
                Color(red: 0.94, green: 0.98, blue: 1.00),
                Color(red: 1.00, green: 0.97, blue: 0.78),
                Color(red: 0.89, green: 0.96, blue: 0.97)
            ]
        case .autumn:
            [
                Color(red: 0.99, green: 0.94, blue: 0.84),
                Color(red: 0.97, green: 0.84, blue: 0.72),
                Color(red: 0.91, green: 0.91, blue: 0.78)
            ]
        case .winter:
            [
                Color(red: 0.93, green: 0.96, blue: 0.99),
                Color(red: 0.88, green: 0.93, blue: 0.98),
                Color(red: 0.82, green: 0.88, blue: 0.95)
            ]
        default:
            [Color.blue.opacity(0.14), Color.orange.opacity(0.14), Color.purple.opacity(0.14)]
        }
    }
    
    var differentViewAccentColors: [Color] {
        switch self {
        case .summer:
            [
                Color(red: 0.08, green: 0.36, blue: 0.48),
                Color(red: 0.66, green: 0.50, blue: 0.08),
                Color(red: 0.08, green: 0.35, blue: 0.34)
            ]
        case .autumn:
            [
                Color(red: 0.57, green: 0.23, blue: 0.13),
                Color(red: 0.70, green: 0.34, blue: 0.17),
                Color(red: 0.38, green: 0.42, blue: 0.22)
            ]
        case .winter:
            [
                Color(red: 0.31, green: 0.48, blue: 0.70),
                Color(red: 0.42, green: 0.57, blue: 0.75),
                Color(red: 0.25, green: 0.37, blue: 0.61)
            ]
        default: [.blue, .orange, .purple]
        }
    }
    
    // MARK: - 広場
    
    var plazaSimilarIconName: String {
        switch self {
        case .spring: "harunoonazi"
        case .summer: "natunoonazi"
        case .autumn: "akinoonazi"
        case .winter: "huyunoonazi"
        }
    }
    
    var plazaDifferentIconName: String {
        switch self {
        case .spring: "harunotigau"
        case .summer: "natunotigau"
        case .autumn: "akinotigau"
        case .winter: "huyunotigau"
        }
    }
    
    var plazaPhilosopherIconName: String {
        switch self {
        case .spring: "harunoizin"
        case .summer: "natunoizin"
        case .autumn: "akinoizin"
        case .winter: "huyunoizin"
        }
    }
    
    var plazaSelfIconName: String {
        switch self {
        case .spring: "harunozibun"
        case .summer: "natunozibun"
        case .autumn: "akinozibun"
        case .winter: "huyunozibun"
        }
    }
    
    var plazaPrimaryColor: Color { accentColor }
    var plazaSecondaryColor: Color { subAccentColor }
    var plazaTextColor: Color { accentTextColor }
    
    var plazaThemeCardBackgroundColors: [Color] {
        switch self {
        case .spring:
            [Color.white.opacity(0.86), Color(red: 0.88, green: 0.96, blue: 0.94).opacity(0.82)]
        case .summer:
            [Color.white.opacity(0.92), Color(red: 1.00, green: 0.97, blue: 0.79).opacity(0.84)]
        case .autumn:
            [Color(red: 1.00, green: 0.97, blue: 0.91).opacity(0.92), Color(red: 0.91, green: 0.91, blue: 0.78).opacity(0.84)]
        case .winter:
            [Color(red: 0.96, green: 0.98, blue: 1.00).opacity(0.92), Color(red: 0.84, green: 0.89, blue: 0.96).opacity(0.88)]
        }
    }
    
    var plazaThemeCardBorderColor: Color {
        switch self {
        case .spring: Color(red: 0.55, green: 0.69, blue: 0.66)
        case .summer: Color(red: 0.13, green: 0.43, blue: 0.55)
        case .autumn: Color(red: 0.64, green: 0.29, blue: 0.16)
        case .winter: Color(red: 0.48, green: 0.63, blue: 0.82)
        }
    }
    
    var plazaThemeCardShadowColor: Color {
        self == .winter ? Color(red: 0.04, green: 0.09, blue: 0.22) : plazaThemeCardBorderColor
    }
    
    var plazaTabColors: [Color] {
        switch self {
        case .spring:
            [
                Color(red: 0.18, green: 0.45, blue: 0.40),
                Color(red: 0.51, green: 0.34, blue: 0.27),
                Color(red: 0.58, green: 0.32, blue: 0.40),
                Color(red: 0.30, green: 0.50, blue: 0.45)
            ]
        case .summer:
            [
                Color(red: 0.06, green: 0.34, blue: 0.45),
                Color(red: 0.65, green: 0.49, blue: 0.08),
                Color(red: 0.08, green: 0.26, blue: 0.42),
                Color(red: 0.08, green: 0.38, blue: 0.36)
            ]
        case .autumn:
            [
                Color(red: 0.57, green: 0.23, blue: 0.13),
                Color(red: 0.42, green: 0.45, blue: 0.23),
                Color(red: 0.67, green: 0.32, blue: 0.17),
                Color(red: 0.32, green: 0.37, blue: 0.20)
            ]
        case .winter:
            [
                Color(red: 0.49, green: 0.65, blue: 0.84),
                Color(red: 0.56, green: 0.70, blue: 0.87),
                Color(red: 0.68, green: 0.78, blue: 0.91),
                Color(red: 0.46, green: 0.59, blue: 0.78)
            ]
        }
    }
    
    var plazaBubbleTextColor: Color {
        switch self {
        case .spring: Color(red: 0.48, green: 0.25, blue: 0.32)
        default: speechBubbleTextColor
        }
    }

    var plazaBubbleBrightnessOverlayOpacity: Double {
        switch self {
        case .spring: 0.12
        case .summer, .autumn: 0.06
        case .winter: 0.08
        }
    }
    
    // MARK: - 考えの木と吹き出し
    var treePrimaryTextColor: Color {
        usesDarkTreeBackground ? .white : .primary
    }

    var treeSecondaryTextColor: Color {
        usesDarkTreeBackground ? .white.opacity(0.78) : .secondary
    }

    var treeChipBackgroundColor: Color {
        usesDarkTreeBackground ? .white.opacity(0.92) : Color(.systemBackground).opacity(0.82)
    }

    var speechBubbleImageName: String {
        switch self {
        case .spring: "harunohukidasi"
        case .summer: "natunohukidasi"
        case .autumn: "akinohukidasi"
        case .winter: "huyunohukidasi"
        }
    }
    
    var hasSpeechBubbleImage: Bool {
        UIImage(named: speechBubbleImageName) != nil
    }
    
    var speechBubbleTextColor: Color {
        switch self {
        case .summer: .white
        case .spring: Color(red: 0.10, green: 0.24, blue: 0.28)
        case .autumn: Color(red: 0.27, green: 0.17, blue: 0.07)
        case .winter: Color(red: 0.22, green: 0.14, blue: 0.10)
        }
    }
    
    var speechBubbleSecondaryTextColor: Color {
        speechBubbleTextColor.opacity(0.76)
    }
    
    var quoteBubbleTextColor: Color {
        switch self {
        case .summer: Color(red: 0.043, green: 0.184, blue: 0.169)
        default: speechBubbleTextColor
        }
    }
    
    var quoteCardBackgroundGradient: LinearGradient {
        let colors: [Color]
        switch self {
        case .summer:
            colors = [
                Color.white.opacity(0.94),
                Color(red: 0.98, green: 0.98, blue: 0.88).opacity(0.90)
            ]
        default:
            colors = [.clear, .clear]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    
    var quoteCardBorderColor: Color {
        self == .summer ? Color(red: 0.12, green: 0.43, blue: 0.54).opacity(0.36) : .clear
    }
    
    var quoteAuthorTextColor: Color {
        switch self {
        case .spring: Color(red: 0.47, green: 0.29, blue: 0.32)
        case .summer: Color(red: 0.09, green: 0.31, blue: 0.29)
        case .autumn: Color(red: 0.38, green: 0.20, blue: 0.12)
        case .winter: Color(red: 0.79, green: 0.87, blue: 0.95)
        }
    }
    
    var speechBubbleBrightnessAdjustment: Double { -0.04 }
}

// MARK: - 共通の表示スタイル
private struct SeasonalAppBackgroundModifier: ViewModifier {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    func body(content: Content) -> some View {
        ZStack {
            seasonSelection.resolvedSeason.secondaryScreenBackgroundGradient
                .ignoresSafeArea()
            
            content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(seasonSelection.resolvedSeason.primaryTextColor)
        .tint(seasonSelection.resolvedSeason.linkTextColor)
    }
}

private enum SeasonalTextRole {
    case primary, secondary, accent, link, disabled, surfacePrimary, surfaceSecondary
}

private struct SeasonalTextColorModifier: ViewModifier {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    let role: SeasonalTextRole
    
    func body(content: Content) -> some View {
        let season = seasonSelection.resolvedSeason
        let color: Color = switch role {
        case .primary: season.primaryTextColor
        case .secondary: season.secondaryTextColor
        case .accent: season.accentTextColor
        case .link: season.linkTextColor
        case .disabled: season.disabledTextColor
        case .surfacePrimary: season.surfacePrimaryTextColor
        case .surfaceSecondary: season.surfaceSecondaryTextColor
        }
        content.foregroundStyle(color)
    }
}

private struct SeasonalAccentModifier: ViewModifier {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    func body(content: Content) -> some View {
        content.tint(seasonSelection.resolvedSeason.accentColor)
    }
}

struct SeasonalPrimaryButtonStyle: ButtonStyle {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        let season = seasonSelection.resolvedSeason
        configuration.label
            .foregroundStyle(isEnabled ? season.buttonTextColor : season.disabledTextColor)
            .frame(minHeight: 48)
            .background(
                isEnabled ? season.selectedBackgroundColor : season.disabledBackgroundColor,
                in: RoundedRectangle(cornerRadius: 14)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(season.buttonTextColor.opacity(isEnabled ? 0.16 : 0.06), lineWidth: 1)
            }
            .shadow(color: season.buttonTextColor.opacity(configuration.isPressed ? 0.05 : 0.14), radius: configuration.isPressed ? 2 : 5, y: 2)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

struct SeasonalSecondaryButtonStyle: ButtonStyle {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        let season = seasonSelection.resolvedSeason
        configuration.label
            .foregroundStyle(isEnabled ? season.subButtonTextColor : season.disabledTextColor)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                isEnabled ? season.subButtonBackgroundColor.opacity(0.78) : season.disabledBackgroundColor,
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(season.subButtonTextColor.opacity(isEnabled ? 0.13 : 0.05), lineWidth: 1)
            }
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

extension View {
    func seasonalAppBackground() -> some View {
        modifier(SeasonalAppBackgroundModifier())
    }
    
    func seasonalAccent() -> some View {
        modifier(SeasonalAccentModifier())
    }
    
    func seasonalPrimaryText() -> some View { modifier(SeasonalTextColorModifier(role: .primary)) }
    func seasonalSecondaryText() -> some View { modifier(SeasonalTextColorModifier(role: .secondary)) }
    func seasonalAccentText() -> some View { modifier(SeasonalTextColorModifier(role: .accent)) }
    func seasonalLinkText() -> some View { modifier(SeasonalTextColorModifier(role: .link)) }
    func seasonalDisabledText() -> some View { modifier(SeasonalTextColorModifier(role: .disabled)) }
    func seasonalSurfacePrimaryText() -> some View { modifier(SeasonalTextColorModifier(role: .surfacePrimary)) }
    func seasonalSurfaceSecondaryText() -> some View { modifier(SeasonalTextColorModifier(role: .surfaceSecondary)) }
}

// MARK: - 季節の設定
enum ThoughtTreeSeasonSelection: String, CaseIterable, Identifiable {
    case automatic, spring, summer, autumn, winter
    
    static let userDefaultsKey = "thoughtTreeSeasonSelection"
    var id: Self { self }
    
    var displayName: String {
        switch self {
        case .automatic: "自動"
        case .spring: "春"
        case .summer: "夏"
        case .autumn: "秋"
        case .winter: "冬"
        }
    }
    
    var resolvedSeason: ThoughtTreeSeason {
        switch self {
        case .automatic: .season()
        case .spring: .spring
        case .summer: .summer
        case .autumn: .autumn
        case .winter: .winter
        }
    }
}

// MARK: - 葉と実の配置
struct TreeDecorationPoint {
    let x: CGFloat
    let y: CGFloat
    let scale: CGFloat
    let rotation: Double
    let zIndex: Double
    
    func position(in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * x, y: size.height * y)
    }
}

enum TreeDecorationLayout {
    // 葉が少なくても片側に偏らないよう、左右と上の枝に分けて配置する。
    static let leaves: [TreeDecorationPoint] = [
        .init(x: 0.23, y: 0.32, scale: 1.08, rotation: -32, zIndex: 2),
        .init(x: 0.77, y: 0.29, scale: 0.96, rotation: 28, zIndex: 3),
        .init(x: 0.34, y: 0.18, scale: 0.88, rotation: -14, zIndex: 2),
        .init(x: 0.68, y: 0.16, scale: 1.12, rotation: 36, zIndex: 3),
        .init(x: 0.16, y: 0.24, scale: 0.82, rotation: -48, zIndex: 1),
        .init(x: 0.85, y: 0.23, scale: 1.02, rotation: 48, zIndex: 2),
        .init(x: 0.28, y: 0.43, scale: 1.16, rotation: -8, zIndex: 4),
        .init(x: 0.73, y: 0.42, scale: 0.90, rotation: 18, zIndex: 2),
        .init(x: 0.43, y: 0.10, scale: 1.00, rotation: -24, zIndex: 3),
        .init(x: 0.58, y: 0.11, scale: 0.84, rotation: 22, zIndex: 2),
        .init(x: 0.12, y: 0.37, scale: 0.94, rotation: -38, zIndex: 2),
        .init(x: 0.89, y: 0.35, scale: 1.10, rotation: 34, zIndex: 3),
        .init(x: 0.37, y: 0.31, scale: 0.80, rotation: 12, zIndex: 1),
        .init(x: 0.63, y: 0.33, scale: 1.04, rotation: -18, zIndex: 3),
        .init(x: 0.20, y: 0.48, scale: 0.86, rotation: -54, zIndex: 2),
        .init(x: 0.81, y: 0.47, scale: 0.98, rotation: 52, zIndex: 2),
        .init(x: 0.30, y: 0.09, scale: 0.78, rotation: -6, zIndex: 1),
        .init(x: 0.75, y: 0.10, scale: 0.92, rotation: 8, zIndex: 2),
        .init(x: 0.22, y: 0.17, scale: 1.06, rotation: -26, zIndex: 3),
        .init(x: 0.80, y: 0.16, scale: 0.84, rotation: 30, zIndex: 1),
        .init(x: 0.42, y: 0.42, scale: 0.90, rotation: -40, zIndex: 2),
        .init(x: 0.59, y: 0.45, scale: 1.08, rotation: 42, zIndex: 4),
        .init(x: 0.09, y: 0.29, scale: 0.76, rotation: -18, zIndex: 1),
        .init(x: 0.92, y: 0.28, scale: 0.88, rotation: 16, zIndex: 1),
        .init(x: 0.48, y: 0.18, scale: 0.82, rotation: -30, zIndex: 2),
        .init(x: 0.55, y: 0.29, scale: 0.94, rotation: 26, zIndex: 3)
    ]
    
    static let fruits: [TreeDecorationPoint] = [
        .init(x: 0.31, y: 0.34, scale: 1.08, rotation: -8, zIndex: 6),
        .init(x: 0.70, y: 0.30, scale: 1.18, rotation: 7, zIndex: 6),
        .init(x: 0.21, y: 0.43, scale: 0.94, rotation: -5, zIndex: 6),
        .init(x: 0.79, y: 0.42, scale: 1.10, rotation: 9, zIndex: 6),
        .init(x: 0.41, y: 0.22, scale: 1.00, rotation: -10, zIndex: 6),
        .init(x: 0.62, y: 0.39, scale: 1.14, rotation: 5, zIndex: 6),
        .init(x: 0.35, y: 0.48, scale: 0.98, rotation: -4, zIndex: 6),
        .init(x: 0.68, y: 0.49, scale: 1.06, rotation: 8, zIndex: 6),
        .init(x: 0.57, y: 0.18, scale: 0.92, rotation: 3, zIndex: 6)
    ]
    
}

struct SeasonalSpeechBubble<Content: View>: View {
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    let compact: Bool
    let fallbackColor: Color
    let brightnessOverlayOpacity: Double
    let minimumHeight: CGFloat?
    let verticalInsetAdjustment: CGFloat
    let horizontalInsetAdjustment: CGFloat
    private let content: Content
    
    init(
        compact: Bool = false,
        fallbackColor: Color = Color(.secondarySystemBackground),
        brightnessOverlayOpacity: Double = 0,
        minimumHeight: CGFloat? = nil,
        verticalInsetAdjustment: CGFloat = 0,
        horizontalInsetAdjustment: CGFloat = 0,
        @ViewBuilder content: () -> Content
    ) {
        self.compact = compact
        self.fallbackColor = fallbackColor
        self.brightnessOverlayOpacity = brightnessOverlayOpacity
        self.minimumHeight = minimumHeight
        self.verticalInsetAdjustment = verticalInsetAdjustment
        self.horizontalInsetAdjustment = horizontalInsetAdjustment
        self.content = content()
    }
    
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var reservesLowerTrailingDecoration: Bool { season == .autumn || season == .winter }
    private var insets: EdgeInsets {
        EdgeInsets(
            top: (compact ? 15 : 20) + verticalInsetAdjustment,
            leading: (compact ? 25 : 36) + horizontalInsetAdjustment,
            bottom: (compact ? (reservesLowerTrailingDecoration ? 20 : 15) : (reservesLowerTrailingDecoration ? 30 : 20)) + verticalInsetAdjustment,
            trailing: (compact ? (reservesLowerTrailingDecoration ? 31 : 22) : (reservesLowerTrailingDecoration ? 46 : 30)) + horizontalInsetAdjustment
        )
    }
    
    var body: some View {
        content
            .foregroundStyle(season.speechBubbleTextColor)
            .padding(insets)
            .frame(maxWidth: .infinity, minHeight: minimumHeight ?? (compact ? 104 : nil), alignment: .leading)
            .background {
                if season.hasSpeechBubbleImage {
                    Image(season.speechBubbleImageName)
                        .resizable()
                        .interpolation(.high)
                        .brightness(brightnessOverlayOpacity + season.speechBubbleBrightnessAdjustment)
                } else {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(fallbackColor)
                }
            }
    }
}

// MARK: - 問いと見方
enum ThinkingRole {
    case firstThought, reason, root, viewpoints, doubtAI, reflection
    
    var icon: String {
        switch self {
        case .firstThought: "bubble.left.fill"
        case .reason: "questionmark.circle.fill"
        case .root: "tree.fill"
        case .viewpoints: "arrow.triangle.branch"
        case .doubtAI: "checkmark.shield.fill"
        case .reflection: "arrow.triangle.2.circlepath"
        }
    }
    
    var color: Color {
        switch self {
        case .firstThought: .blue
        case .reason: .orange
        case .root: .brown
        case .viewpoints: .purple
        case .doubtAI: .red
        case .reflection: .green
        }
    }
    
    func title(child: Bool) -> String {
        switch self {
        case .firstThought: child ? "さいしょの かんがえ" : "最初の考え"
        case .reason: child ? "どうして？" : "理由"
        case .root: child ? "もう ひとつの とい" : "問いを深める"
        case .viewpoints: child ? "べつの みかた" : "別の見方"
        case .doubtAI: child ? "AIを たしかめる" : "AIを疑う"
        case .reflection: child ? "もういちど かんがえる" : "振り返り"
        }
    }
}

struct ThinkingRoleHeader: View {
    let role: ThinkingRole
    let child: Bool
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        Label(role.title(child: child), systemImage: role.icon)
            .font(.headline)
            .foregroundStyle(displayColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(displayColor.opacity(seasonSelection.resolvedSeason == .winter ? 0.22 : 0.11), in: Capsule())
            .accessibilityAddTraits(.isHeader)
    }
    
    private var displayColor: Color {
        guard seasonSelection.resolvedSeason == .winter else { return role.color }
        switch role {
        case .firstThought, .reason, .root, .doubtAI, .reflection:
            return seasonSelection.resolvedSeason.linkTextColor
        case .viewpoints:
            return seasonSelection.resolvedSeason.differentViewAccentColors[1]
        }
    }
}

struct ThoughtBranchDiagram: View {
    let child: Bool
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    var body: some View {
        HStack(spacing: 0) {
            branch("1", child ? "ちかい" : "近い", color(0))
            connector
            branch("2", child ? "ちがう" : "違う", color(1))
            connector
            branch("3", child ? "はんたい" : "反対", color(2))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(child ? "ちかい、ちがう、はんたいの みかた" : "近い、違う、反対の3つの見方")
    }
    
    private func branch(_ number: String, _ title: String, _ color: Color) -> some View {
        VStack(spacing: 5) {
            Text(number).font(.caption.bold()).foregroundStyle(seasonSelection.resolvedSeason == .winter ? seasonSelection.resolvedSeason.cardPrimaryTextColor : .white)
                .frame(width: 28, height: 28).background(color, in: Circle())
            Text(title).font(.caption.bold()).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func color(_ index: Int) -> Color {
        seasonSelection.resolvedSeason.differentViewAccentColors[index]
    }
    
    private var connector: some View {
        Image(systemName: "arrow.right").font(.caption.bold()).foregroundStyle(.tertiary)
    }
}

// MARK: - 共通のカードとボタン
struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content
        }
        .seasonalSurfacePrimaryText()
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

struct PrimaryNavigationLink<Destination: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder let destination: Destination
    
    var body: some View {
        NavigationLink(destination: destination) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(SeasonalPrimaryButtonStyle())
        .controlSize(.large)
    }
}

struct ScreenBackground: ViewModifier {
    func body(content: Content) -> some View {
        content.seasonalAppBackground()
    }
}

extension View {
    func screenBackground() -> some View {
        modifier(ScreenBackground())
    }
}
