//
//  PhilosophyCharacterView.swift
//  Tetsugaku
//

import SwiftUI

enum CharacterAction: String, CaseIterable {
    case walk = "歩く"
    case climb = "登る"
    case eat = "食べる"
    case sit = "座る"
    case water = "水やり"
}

enum HairStyle: String, CaseIterable, Codable {
    case short = "ショート"
    case mash = "マッシュ"
    case bob = "ボブ"
    case ponytail = "ポニー"
    case twintail = "ツイン"
}

enum BangsStyle: String, CaseIterable, Codable {
    case side = "斜め"
    case straight = "ぱっつん"
    case parted = "おでこ出し"
}

enum OutfitStyle: String, CaseIterable, Codable {
    case onepiece = "ワンピース"
    case pants = "ズボン"
    case skirt = "スカート"
}

enum ShoeStyle: String, CaseIterable, Codable {
    case loafers = "革靴"
    case boots = "ブーツ"
    case sneakers = "スニーカー"
}

enum HatStyle: String, CaseIterable, Codable {
    case none = "なし"
    case beret = "ベレー帽"
    case knit = "ニット帽"
}

struct CharacterStyle: Codable, Equatable {
    var hairStyle: HairStyle = .mash
    var bangsStyle: BangsStyle = .side
    var outfitStyle: OutfitStyle = .pants
    var shoeStyle: ShoeStyle = .loafers
    var hatStyle: HatStyle = .beret
    
    var skinColorHex: String = "#FFDFC4"
    var topColorHex: String = "#5E8B7E"
    var bottomColorHex: String = "#3D5A80"
    var scarfColorHex: String = "#E07A5F"
    var hairColorHex: String = "#4A3B32"
    var holdsBook: Bool = true
    
    var skinColor: Color { Color(hex: skinColorHex) ?? Color(red: 1.0, green: 0.94, blue: 0.88) }
    var topColor: Color { Color(hex: topColorHex) ?? Color(red: 0.37, green: 0.55, blue: 0.49) }
    var bottomColor: Color { Color(hex: bottomColorHex) ?? Color(red: 0.24, green: 0.35, blue: 0.50) }
    var scarfColor: Color { Color(hex: scarfColorHex) ?? Color(red: 0.88, green: 0.48, blue: 0.37) }
    var hairColor: Color { Color(hex: hairColorHex) ?? Color(red: 0.29, green: 0.23, blue: 0.20) }
    
    func toJSONString() -> String {
        guard let data = try? JSONEncoder().encode(self),
              let str = String(data: data, encoding: .utf8) else { return "" }
        return str
    }
    
    static func fromJSONString(_ str: String) -> CharacterStyle {
        guard let data = str.data(using: .utf8),
              let decoded = try? JSONDecoder().decode(CharacterStyle.self, from: data) else {
            return CharacterStyle()
        }
        return decoded
    }
    
    mutating func applySeason(_ season: ThoughtTreeSeason) {
        switch season {
        case .spring:
            hatStyle = .beret
            shoeStyle = .loafers
            topColorHex = "#F4ACB7"
            bottomColorHex = "#F5EBE0"
            scarfColorHex = "#84A98C"
        case .summer:
            hatStyle = .none
            shoeStyle = .sneakers
            topColorHex = "#F8F9FA"
            bottomColorHex = "#219EBC"
            scarfColorHex = "#FFB703"
        case .autumn:
            hatStyle = .beret
            shoeStyle = .boots
            topColorHex = "#E9C46A"
            bottomColorHex = "#7F5539"
            scarfColorHex = "#D65A31"
        case .winter:
            hatStyle = .knit
            shoeStyle = .boots
            topColorHex = "#5E8B7E"
            bottomColorHex = "#3D5A80"
            scarfColorHex = "#E07A5F"
        }
    }
}

struct PhilosophyCharacterView: View {
    var action: CharacterAction
    var isFacingRight: Bool = true
    var style: CharacterStyle = CharacterStyle()
    
    var body: some View {
        SwiftUI.TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            if action == .climb {
                climbingBackBody(time: time)
            } else {
                sideCharacterBody(time: time)
            }
        }
        .scaleEffect(x: (action == .climb || isFacingRight) ? 1 : -1, y: 1)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: action)
    }
    
    @ViewBuilder
    private func climbingBackBody(time: TimeInterval) -> some View {
        let phase = sin(time * 2.2)
        let leftArmY = phase * 5.0
        let rightArmY = -phase * 5.0
        let leftLegY = -phase * 4.0
        let rightLegY = phase * 4.0
        let legColor = (style.outfitStyle == .pants) ? style.bottomColor : style.skinColor
        
        ZStack {
            limbWithHand(color: style.topColor, width: 6.5, height: 18)
                .rotationEffect(.degrees(165))
                .offset(x: -11, y: 12 + leftArmY)
            
            limbWithHand(color: style.topColor, width: 6.5, height: 18)
                .rotationEffect(.degrees(-165))
                .offset(x: 11, y: 12 + rightArmY)
            
            legWithShoe(legColor: legColor, isBackView: true)
                .offset(x: -5.5, y: 27 + leftLegY)
            
            legWithShoe(legColor: legColor, isBackView: true)
                .offset(x: 5.5, y: 27 + rightLegY)
            
            outfitBody
            
            ZStack {
                Capsule().fill(style.scarfColor).frame(width: 21, height: 7).offset(y: 6)
                RoundedRectangle(cornerRadius: 3).fill(style.scarfColor.opacity(0.9)).frame(width: 5.5, height: 12)
                    .rotationEffect(.degrees(-10 + phase * 5)).offset(x: -3, y: 12)
                RoundedRectangle(cornerRadius: 3).fill(style.scarfColor.opacity(0.9)).frame(width: 5.5, height: 11)
                    .rotationEffect(.degrees(12 - phase * 5)).offset(x: 3, y: 12)
            }
            
            ZStack {
                Circle().fill(style.hairColor).frame(width: 25, height: 25)
                if style.hairStyle == .bob {
                    RoundedRectangle(cornerRadius: 11).fill(style.hairColor).frame(width: 26, height: 27).offset(y: 2)
                } else if style.hairStyle == .ponytail {
                    Capsule().fill(style.hairColor).frame(width: 8, height: 18)
                        .rotationEffect(.degrees(phase * 12), anchor: .top).offset(y: 8)
                } else if style.hairStyle == .twintail {
                    Capsule().fill(style.hairColor).frame(width: 6.5, height: 16).offset(x: -11, y: 6)
                    Capsule().fill(style.hairColor).frame(width: 6.5, height: 16).offset(x: 11, y: 6)
                }
                
                if style.hatStyle == .beret {
                    Ellipse().fill(style.scarfColor).frame(width: 25, height: 11).offset(y: -10)
                } else if style.hatStyle == .knit {
                    Path { p in
                        p.addArc(center: CGPoint(x: 12, y: 12), radius: 12, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
                    }
                    .fill(style.scarfColor).frame(width: 24, height: 20).offset(y: -3)
                    Circle().fill(Color.white.opacity(0.9)).frame(width: 7, height: 7).offset(y: -15)
                }
            }
            .rotationEffect(.degrees(phase * 3))
            .offset(y: -5)
        }
        .frame(width: 60, height: 80)
    }
    
    @ViewBuilder
    private func sideCharacterBody(time: TimeInterval) -> some View {
        let walkPhase = sin(time * 1.8)
        let eatPhase = sin(time * 2.5)
        let breathePhase = sin(time * 1.2)
        
        let verticalBounce: CGFloat = {
            switch action {
            case .walk: return abs(walkPhase) * -3.0
            case .eat, .water: return abs(eatPhase) * -1.2
            case .sit: return breathePhase * 0.8 + 11.0
            case .climb: return 0
            }
        }()
        
        let legColor = (style.outfitStyle == .pants) ? style.bottomColor : style.skinColor
        
        ZStack {
            limbWithHand(color: style.topColor.opacity(0.8), width: 6.5, height: 19)
                .rotationEffect(armAngle(isFront: false, walk: walkPhase, eat: eatPhase), anchor: .top)
                .offset(x: 2, y: 12)
            
            legWithShoe(legColor: legColor.opacity(0.88), isBackView: false)
                .rotationEffect(legAngle(isFront: false, walk: walkPhase), anchor: .top)
                .offset(x: 2, y: 27)
            
            outfitBody
            
            ZStack {
                Capsule().fill(style.scarfColor).frame(width: 20, height: 7).offset(y: 6)
                RoundedRectangle(cornerRadius: 3).fill(style.scarfColor.opacity(0.9)).frame(width: 6, height: 13)
                    .rotationEffect(.degrees(12 + walkPhase * 6), anchor: .top).offset(x: -7, y: 11)
            }
            
            headView(walk: walkPhase, eat: eatPhase, breathe: breathePhase)
                .offset(y: -5)
            
            legWithShoe(legColor: legColor, isBackView: false)
                .rotationEffect(legAngle(isFront: true, walk: walkPhase), anchor: .top)
                .offset(x: -2, y: 27)
            
            if style.holdsBook {
                if action == .walk {
                    bookProp(isOpen: false)
                        .rotationEffect(.degrees(-12 + walkPhase * 4))
                        .offset(x: 4, y: 21)
                } else if action == .sit {
                    bookProp(isOpen: true)
                        .rotationEffect(.degrees(-18))
                        .offset(x: 13, y: 24 + breathePhase * 0.5)
                }
            }
            
            if action == .eat {
                ZStack {
                    Circle().fill(Color.orange).frame(width: 11, height: 11)
                    Circle().fill(Color.yellow.opacity(0.7)).frame(width: 3.5, height: 3.5).offset(x: -2, y: -2)
                }
                .offset(x: 11, y: 11 + eatPhase * 1.5)
            }
            
            if action == .water {
                WateringCanView(phase: eatPhase)
                    .offset(x: 16, y: 12)
            }
            
            limbWithHand(color: style.topColor, width: 6.5, height: 19)
                .rotationEffect(armAngle(isFront: true, walk: walkPhase, eat: eatPhase), anchor: .top)
                .offset(x: -2, y: 12)
        }
        .offset(y: verticalBounce)
        .frame(width: 60, height: 80)
    }
    @ViewBuilder
    private var outfitBody: some View {
        switch style.outfitStyle {
        case .onepiece:
            Path { p in
                p.move(to: CGPoint(x: 4, y: 0))
                p.addLine(to: CGPoint(x: 20, y: 0))
                p.addLine(to: CGPoint(x: 24, y: 31))
                p.addLine(to: CGPoint(x: 0, y: 31))
                p.closeSubpath()
            }
            .fill(style.topColor)
            .frame(width: 24, height: 31)
            .offset(y: 19)
        case .pants:
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 9).fill(style.topColor).frame(width: 22, height: 28)
                Rectangle().fill(style.bottomColor).frame(width: 22, height: 12)
            }
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .offset(y: 18)
        case .skirt:
            ZStack(alignment: .bottom) {
                Path { p in
                    p.move(to: CGPoint(x: 4, y: 0))
                    p.addLine(to: CGPoint(x: 20, y: 0))
                    p.addLine(to: CGPoint(x: 25, y: 30))
                    p.addLine(to: CGPoint(x: -1, y: 30))
                    p.closeSubpath()
                }
                .fill(style.topColor)
                Rectangle().fill(style.bottomColor).frame(width: 26, height: 15)
            }
            .frame(width: 24, height: 30)
            .clipShape(
                Path { p in
                    p.move(to: CGPoint(x: 4, y: 0))
                    p.addLine(to: CGPoint(x: 20, y: 0))
                    p.addLine(to: CGPoint(x: 25, y: 30))
                    p.addLine(to: CGPoint(x: -1, y: 30))
                    p.closeSubpath()
                }
            )
            .offset(y: 19)
        }
    }
    private func headView(walk: Double, eat: Double, breathe: Double) -> some View {
        ZStack {
            switch style.hairStyle {
            case .short:
                Circle().fill(style.hairColor).frame(width: 24, height: 24).offset(x: -1, y: -1)
            case .mash:
                Circle().fill(style.hairColor).frame(width: 26, height: 25).offset(x: -1.5, y: -0.5)
            case .bob:
                RoundedRectangle(cornerRadius: 11).fill(style.hairColor).frame(width: 26, height: 28).offset(x: -2, y: 2)
            case .ponytail:
                ZStack {
                    Circle().fill(style.hairColor).frame(width: 25, height: 25).offset(x: -1.5, y: -0.5)
                    Capsule().fill(style.hairColor).frame(width: 8, height: 18)
                        .rotationEffect(.degrees(28 + walk * 10), anchor: .top).offset(x: -13, y: 3)
                }
            case .twintail:
                ZStack {
                    Circle().fill(style.hairColor).frame(width: 25, height: 25).offset(x: -1.5, y: -0.5)
                    Capsule().fill(style.hairColor).frame(width: 6.5, height: 16)
                        .rotationEffect(.degrees(20 + walk * 8), anchor: .top).offset(x: -12, y: 5)
                    Capsule().fill(style.hairColor).frame(width: 6.5, height: 15)
                        .rotationEffect(.degrees(-12 - walk * 6), anchor: .top).offset(x: -3, y: 6)
                }
            }
            Circle().fill(style.skinColor).frame(width: 23, height: 23)
            switch style.bangsStyle {
            case .side:
                Path { path in
                    path.addArc(center: CGPoint(x: 11.5, y: 11.5), radius: 11.5, startAngle: .degrees(190), endAngle: .degrees(350), clockwise: false)
                }.fill(style.hairColor).frame(width: 23, height: 23)
            case .straight:
                Path { path in
                    path.addArc(center: CGPoint(x: 11.5, y: 11.5), radius: 11.5, startAngle: .degrees(185), endAngle: .degrees(355), clockwise: false)
                    path.closeSubpath()
                }.fill(style.hairColor).frame(width: 23, height: 23).offset(y: 1.5)
            case .parted:
                Path { path in
                    path.addArc(center: CGPoint(x: 11.5, y: 11.5), radius: 11.5, startAngle: .degrees(180), endAngle: .degrees(295), clockwise: false)
                }.fill(style.hairColor).frame(width: 23, height: 23)
            }
            if action == .eat || action == .water {
                Path { p in
                    p.addArc(center: CGPoint(x: 2, y: 2), radius: 2.2, startAngle: .degrees(190), endAngle: .degrees(350), clockwise: false)
                }
                .stroke(Color(red: 0.2, green: 0.18, blue: 0.16), lineWidth: 1.6)
                .frame(width: 4, height: 4)
                .offset(x: 5.5, y: 1)
            } else {
                Circle()
                    .fill(Color(red: 0.2, green: 0.18, blue: 0.16))
                    .frame(width: 2.8, height: 2.8)
                    .offset(x: 5.5, y: 0.5)
            }
            Circle()
                .fill(Color.pink.opacity(action == .eat ? 0.55 : 0.25))
                .frame(width: 4.5, height: 3.5)
                .offset(x: 4.5, y: 3.8)
            switch style.hatStyle {
            case .none: EmptyView()
            case .beret:
                Ellipse().fill(style.scarfColor).frame(width: 24, height: 10).rotationEffect(.degrees(-14)).offset(x: -1, y: -11)
            case .knit:
                ZStack {
                    Path { p in
                        p.addArc(center: CGPoint(x: 12, y: 12), radius: 12, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
                    }.fill(style.scarfColor).frame(width: 24, height: 20).offset(y: -3)
                    Circle().fill(Color.white.opacity(0.9)).frame(width: 7, height: 7).offset(x: -2, y: -15)
                }
            }
        }
        .rotationEffect(headAngle(eat: eat, breathe: breathe))
    }
    private func legWithShoe(legColor: Color, isBackView: Bool) -> some View {
        let shoeOffsetX: CGFloat = isBackView ? 0 : 1.5
        return VStack(spacing: -2) {
            Capsule().fill(legColor).frame(width: 7.5, height: 19)
            switch style.shoeStyle {
            case .loafers:
                Capsule().fill(Color(red: 0.36, green: 0.25, blue: 0.20)).frame(width: isBackView ? 8.5 : 10, height: 5.5).offset(x: shoeOffsetX)
            case .boots:
                RoundedRectangle(cornerRadius: 2.5).fill(Color(red: 0.30, green: 0.20, blue: 0.15)).frame(width: isBackView ? 9 : 10.5, height: 9).offset(x: shoeOffsetX, y: -2)
            case .sneakers:
                ZStack(alignment: .bottom) {
                    Capsule().fill(style.scarfColor).frame(width: isBackView ? 9 : 10.5, height: 5.5)
                    Capsule().fill(Color.white).frame(width: isBackView ? 9 : 10.5, height: 2)
                }
                .offset(x: shoeOffsetX)
            }
        }
        .offset(y: 10)
    }
    private func bookProp(isOpen: Bool) -> some View {
        Group {
            if isOpen {
                HStack(spacing: 1) {
                    RoundedRectangle(cornerRadius: 1.5).fill(Color(red: 0.99, green: 0.97, blue: 0.92)).frame(width: 8, height: 11).rotationEffect(.degrees(-12))
                    RoundedRectangle(cornerRadius: 1.5).fill(Color(red: 0.96, green: 0.94, blue: 0.88)).frame(width: 8, height: 11).rotationEffect(.degrees(12))
                }
                .padding(1.5)
                .background(Color.brown, in: RoundedRectangle(cornerRadius: 2))
            } else {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(red: 0.55, green: 0.34, blue: 0.24))
                    .frame(width: 9, height: 12)
                    .overlay(Rectangle().fill(Color(red: 0.98, green: 0.95, blue: 0.88)).frame(width: 2, height: 10).offset(x: 3))
            }
        }
    }
    private func limbWithHand(color: Color, width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: -2) {
            Capsule().fill(color).frame(width: width, height: height)
            Circle().fill(style.skinColor).frame(width: width * 0.9, height: width * 0.9)
        }
        .offset(y: height / 2)
    }
    private func legAngle(isFront: Bool, walk: Double) -> Angle {
        let sign = isFront ? 1.0 : -1.0
        switch action {
        case .walk: return .degrees(walk * 24.0 * sign)
        case .eat, .water: return .degrees(isFront ? -4 : 4)
        case .sit: return .degrees(-85.0 + (isFront ? 5 : -5))
        case .climb: return .zero
        }
    }
    private func armAngle(isFront: Bool, walk: Double, eat: Double) -> Angle {
        let sign = isFront ? -1.0 : 1.0
        switch action {
        case .walk:
            if isFront && style.holdsBook { return .degrees(-28.0 + walk * 5.0) }
            return .degrees(walk * 20.0 * sign)
        case .eat:
            return isFront ? .degrees(-52.0 + eat * 6.0) : .degrees(-42.0 - eat * 6.0)
        case .water:
            return isFront ? .degrees(-55.0 + eat * 6.0) : .degrees(-35.0)
        case .sit:
            return style.holdsBook ? .degrees(-55.0) : .degrees(-32.0)
        case .climb:
            return .zero
        }
    }
    private func headAngle(eat: Double, breathe: Double) -> Angle {
        switch action {
        case .walk: return .degrees(2)
        case .eat: return .degrees(6.0 + eat * 4.0)
        case .water: return .degrees(8.0 + eat * 4.0)
        case .sit: return .degrees(style.holdsBook ? 14.0 : breathe * 3.0 + 4.0)
        case .climb: return .zero
        }
    }
}
struct WateringCanView: View {
    let phase: Double
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(red: 0.45, green: 0.68, blue: 0.72))
                .frame(width: 11, height: 9)
            Capsule()
                .fill(Color(red: 0.45, green: 0.68, blue: 0.72))
                .frame(width: 10, height: 2.5)
                .rotationEffect(.degrees(-25))
                .offset(x: 7, y: -2)
            HStack(spacing: 3) {
                Circle().fill(Color.cyan.opacity(0.85)).frame(width: 3, height: 3)
                    .offset(y: abs(phase) * 5)
                Circle().fill(Color.blue.opacity(0.65)).frame(width: 2.5, height: 2.5)
                    .offset(y: abs(sin(phase + 1)) * 7)
            }
            .offset(x: 13, y: 4)
        }
    }
}
extension Color {
    init?(hex: String) {
        let hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
