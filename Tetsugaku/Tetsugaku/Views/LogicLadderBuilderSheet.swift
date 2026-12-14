//
//  LogicLadderBuilderSheet.swift
//  Tetsugaku
//
import SwiftUI

struct LogicLadderBuilderSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var ladder: LogicLadder
    let pastThoughts: [String]
    var child: Bool = false
    var onCompleteAndClimb: () -> Void
    
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    
    @State private var focusedSlot: SlotTarget = .reason(0)
    
    enum SlotTarget: Equatable {
        case reason(Int)
        case conclusion
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                season.treeBackgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        VStack(spacing: 8) {
                            HStack {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(season.homeFruitAccentColor)
                                Text(child ? "きの上の み（こたえ）" : "理想の実（たどり着く結論）")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(season.cardPrimaryTextColor)
                                Spacer()
                            }
                            
                            TextField(
                                child ? "こたえを かく（したの はっぱを おしても いいよ）" : "結論を一言で入力（または下の葉っぱをタップ）",
                                text: $ladder.conclusion
                            )
                            .foregroundStyle(season.cardPrimaryTextColor)
                            .padding(12)
                            .background(season.subButtonBackgroundColor.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(focusedSlot == .conclusion ? season.homeFruitAccentColor : Color.clear, lineWidth: 2)
                            )
                            .onTapGesture { focusedSlot = .conclusion }
                        }
                        .padding(15)
                        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(season.cardAccessoryColor.opacity(0.25)))
                        
                        VStack(spacing: 2) {
                            Image(systemName: "arrow.up")
                                .font(.headline.bold())
                            Text(child ? "だから（こたえに つながるよ）" : "だから（結論へつながる）")
                                .font(.caption2.bold())
                        }
                        .foregroundStyle(season.treePrimaryTextColor)
                        
                        VStack(spacing: 10) {
                            HStack {
                                Text(child ? "りゆうの かいだん（したから つみあげるよ）" : "思考のステップ（下から積み上げる）")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(season.cardPrimaryTextColor)
                                Spacer()
                                if ladder.reasons.count < 4 {
                                    Button {
                                        withAnimation {
                                            ladder.reasons.append("")
                                            focusedSlot = .reason(ladder.reasons.count - 1)
                                        }
                                    } label: {
                                        Label(child ? "ふやす" : "段を増やす", systemImage: "plus.circle.fill")
                                            .font(.caption.bold())
                                            .foregroundStyle(season.homeLeafAccentColor)
                                    }
                                }
                            }
                            
                            ForEach(ladder.reasons.indices.reversed(), id: \.self) { index in
                                HStack(spacing: 10) {
                                    Text("\(index + 1)")
                                        .font(.caption.bold())
                                        .foregroundStyle(season.buttonTextColor)
                                        .frame(width: 26, height: 26)
                                        .background(
                                            focusedSlot == .reason(index) ? season.homeFruitAccentColor : season.buttonBackgroundColor,
                                            in: Circle()
                                        )
                                    
                                    TextField(
                                        child ? "\(index + 1)だんめの りゆう" : "\(index + 1)段目の理由",
                                        text: $ladder.reasons[index]
                                    )
                                    .foregroundStyle(season.cardPrimaryTextColor)
                                    .padding(10)
                                    .background(season.subButtonBackgroundColor.opacity(0.75), in: RoundedRectangle(cornerRadius: 10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(focusedSlot == .reason(index) ? season.cardAccessoryColor : Color.clear, lineWidth: 1.5)
                                    )
                                    .onTapGesture { focusedSlot = .reason(index) }
                                }
                            }
                        }
                        .padding(15)
                        .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(season.cardAccessoryColor.opacity(0.25)))
                        
                        if !pastThoughts.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Label(
                                    child ? "これまでの はっぱを おして えらぶ" : "これまでの葉っぱからワンタップ入力",
                                    systemImage: "leaf.fill"
                                )
                                .font(.caption.bold())
                                .foregroundStyle(season.homeLeafAccentColor)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    LazyHStack(spacing: 8) {
                                        ForEach(pastThoughts.indices, id: \.self) { index in
                                            let thought = pastThoughts[index]
                                            Button {
                                                applyThought(thought)
                                            } label: {
                                                Text(thought)
                                                    .font(.caption)
                                                    .lineLimit(1)
                                                    .padding(.horizontal, 12)
                                                    .padding(.vertical, 7)
                                                    .background(season.subButtonBackgroundColor, in: Capsule())
                                                    .foregroundStyle(season.cardPrimaryTextColor)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }
                            .padding(15)
                            .background(season.contentCardBackgroundColor, in: RoundedRectangle(cornerRadius: 20))
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(season.cardAccessoryColor.opacity(0.25)))
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle(child ? "りゆうの かいだん" : "思考の階段を組む")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(child ? "とじる" : "閉じる") { dismiss() }
                        .foregroundStyle(season.treePrimaryTextColor)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(child ? "できた！" : "完成！") {
                        onCompleteAndClimb()
                        dismiss()
                    }
                    .disabled(!ladder.isReadyToClimb)
                    .bold()
                    .foregroundStyle(season.treePrimaryTextColor)
                }
            }
        }
    }
    
    private func applyThought(_ text: String) {
        withAnimation {
            switch focusedSlot {
            case .reason(let index):
                if ladder.reasons.indices.contains(index) {
                    ladder.reasons[index] = text
                    if index + 1 < ladder.reasons.count {
                        focusedSlot = .reason(index + 1)
                    } else {
                        focusedSlot = .conclusion
                    }
                }
            case .conclusion:
                ladder.conclusion = text
            }
        }
    }
}
