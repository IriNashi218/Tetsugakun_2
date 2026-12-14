//
//  CharacterCustomizeSheet.swift
//  Tetsugaku
//

import SwiftUI

struct CharacterCustomizeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var style: CharacterStyle
    var season: ThoughtTreeSeason = .winter
    @State private var previewAction: CharacterAction = .walk
    
    private let skinPalette: [(name: String, hex: String)] = [
        ("ライト", "#FFF0E5"),
        ("ナチュラル", "#FFDFC4"),
        ("ウォーム", "#F0C8A0"),
        ("タン", "#D19C72"),
        ("ディープ", "#8D5524")
    ]
    
    private let hairPalette: [(name: String, hex: String)] = [
        ("ダークブラウン", "#4A3B32"),
        ("ブラック", "#2B2D42"),
        ("キャラメル", "#A97142"),
        ("ミルクティー", "#C8A98E"),
        ("アッシュ", "#6C757D")
    ]
    
    private var seasonalPalette: [(name: String, hex: String)] {
        switch season {
        case .spring:
            return [
                ("サクラ", "#F4ACB7"),
                ("若草", "#84A98C"),
                ("菜の花", "#F6BD60"),
                ("春空", "#8ECAE6"),
                ("ラベンダー", "#BDB2FF"),
                ("ミルク", "#F5EBE0")
            ]
        case .summer:
            return [
                ("マリン", "#219EBC"),
                ("ひまわり", "#FFB703"),
                ("ミント", "#52B788"),
                ("コーラル", "#FF758F"),
                ("ホワイト", "#F8F9FA"),
                ("インディゴ", "#1D3557")
            ]
        case .autumn:
            return [
                ("紅葉", "#D65A31"),
                ("マスタード", "#E9C46A"),
                ("マロン", "#7F5539"),
                ("オリーブ", "#606C38"),
                ("ボルドー", "#800F2F"),
                ("ベージュ", "#DDB892")
            ]
        case .winter:
            return [
                ("森グリーン", "#5E8B7E"),
                ("テラコッタ", "#E07A5F"),
                ("ネイビー", "#3D5A80"),
                ("チャコール", "#4A4E69"),
                ("スノー", "#EAE4E9"),
                ("プラム", "#6D597A")
            ]
        }
    }
    
    private var seasonTitle: String {
        switch season {
        case .spring: return "春（Spring）の装い"
        case .summer: return "夏（Summer）の装い"
        case .autumn: return "秋（Autumn）の装い"
        case .winter: return "冬（Winter）の装い"
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color(red: 0.96, green: 0.95, blue: 0.91))
                                .frame(height: 130)
                            
                            PhilosophyCharacterView(action: previewAction, isFacingRight: true, style: style)
                                .scaleEffect(1.65)
                        }
                        
                        HStack(spacing: 8) {
                            ForEach(CharacterAction.allCases, id: \.self) { act in
                                Button(act.rawValue) { previewAction = act }
                                    .font(.caption.bold())
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(previewAction == act ? Color.brown : Color.gray.opacity(0.18))
                                    .foregroundStyle(previewAction == act ? Color.white : Color.primary)
                                    .clipShape(Capsule())
                                    .buttonStyle(.plain)
                            }
                        }
                        
                        Button {
                            applySeasonalRecommendedOutfit()
                        } label: {
                            Label("\(seasonTitle)のおすすめコーデに着替える", systemImage: "sparkles")
                                .font(.caption.bold())
                                .padding(.horizontal, 14).padding(.vertical, 7)
                                .background(Color.orange.opacity(0.16), in: Capsule())
                                .foregroundStyle(Color.orange)
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("ヘアスタイル・顔")) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("髪型").font(.caption).foregroundStyle(.secondary)
                        Picker("髪型", selection: $style.hairStyle) {
                            ForEach(HairStyle.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }.pickerStyle(.segmented)
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("前髪").font(.caption).foregroundStyle(.secondary)
                        Picker("前髪", selection: $style.bangsStyle) {
                            ForEach(BangsStyle.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }.pickerStyle(.segmented)
                    }
                    
                    colorRow(title: "肌の色", colors: skinPalette, selection: $style.skinColorHex)
                    colorRow(title: "髪の色", colors: hairPalette, selection: $style.hairColorHex)
                }
                
                Section(header: Text("ファッション・小物（\(seasonTitle)）")) {
                    Picker("服装", selection: $style.outfitStyle) {
                        ForEach(OutfitStyle.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.segmented)
                    
                    Picker("帽子", selection: $style.hatStyle) {
                        ForEach(HatStyle.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.segmented)
                    
                    Picker("靴", selection: $style.shoeStyle) {
                        ForEach(ShoeStyle.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.segmented)
                    
                    Toggle("哲学の本を持つ（歩く・座る時）", isOn: $style.holdsBook)
                }
                
                Section(header: Text("\(seasonTitle)のカラーパレット")) {
                    colorRow(
                        title: style.outfitStyle == .onepiece ? "ワンピースの色" : "トップスの色",
                        colors: seasonalPalette,
                        selection: $style.topColorHex
                    )
                    
                    if style.outfitStyle != .onepiece {
                        colorRow(
                            title: style.outfitStyle == .pants ? "ズボンの色" : "スカートの色",
                            colors: seasonalPalette,
                            selection: $style.bottomColorHex
                        )
                    }
                    
                    colorRow(title: "帽子・スカーフ", colors: seasonalPalette, selection: $style.scarfColorHex)
                }
            }
            .foregroundStyle(Color.primary)
            .navigationTitle("主人公の着せ替え")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") { dismiss() }
                        .bold()
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
        .preferredColorScheme(.light)
    }
    
    private func applySeasonalRecommendedOutfit() {
        withAnimation(.spring()) {
            switch season {
            case .spring:
                style.hatStyle = .beret
                style.shoeStyle = .loafers
                style.topColorHex = "#F4ACB7"
                style.bottomColorHex = "#F5EBE0"
                style.scarfColorHex = "#84A98C"
            case .summer:
                style.hatStyle = .none
                style.shoeStyle = .sneakers
                style.topColorHex = "#F8F9FA"
                style.bottomColorHex = "#219EBC"
                style.scarfColorHex = "#FFB703"
            case .autumn:
                style.hatStyle = .beret
                style.shoeStyle = .boots
                style.topColorHex = "#E9C46A"
                style.bottomColorHex = "#7F5539"
                style.scarfColorHex = "#D65A31"
            case .winter:
                style.hatStyle = .knit
                style.shoeStyle = .boots
                style.topColorHex = "#5E8B7E"
                style.bottomColorHex = "#3D5A80"
                style.scarfColorHex = "#E07A5F"
            }
        }
    }
    
    private func colorRow(title: String, colors: [(name: String, hex: String)], selection: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.subheadline)
            HStack(spacing: 10) {
                ForEach(colors, id: \.hex) { item in
                    Circle()
                        .fill(Color(hex: item.hex) ?? .gray)
                        .frame(width: 26, height: 26)
                        .overlay(Circle().stroke(Color.primary, lineWidth: selection.wrappedValue == item.hex ? 2.5 : 0.5))
                        .scaleEffect(selection.wrappedValue == item.hex ? 1.12 : 1.0)
                        .onTapGesture {
                            withAnimation(.spring()) { selection.wrappedValue = item.hex }
                        }
                }
            }
        }
        .padding(.vertical, 2)
    }
}
