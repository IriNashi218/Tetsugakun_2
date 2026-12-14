//
//  LogicLadderOverlayView.swift
//  Tetsugaku
//
import SwiftUI
import Combine

struct LogicLadderOverlayView: View {
    @Binding var triggerClimb: Bool
    var characterStyle: CharacterStyle = CharacterStyle()
    var season: ThoughtTreeSeason = .winter
    var child: Bool = false
    var isHomePreviewMode: Bool = false
    var isSprout: Bool = false
    
    var targetSteps: [String] = []
    var climbsToFruit = false
    
    var customEndOffset: CGSize = CGSize(width: 45, height: -55)

    
    @State private var characterAction: CharacterAction = .sit
    @State private var charOffsetX: CGFloat = -75
    @State private var charOffsetY: CGFloat = 104
    @State private var isFacingRight: Bool = true
    @State private var activeStepIndex: Int? = nil
    @State private var visibleStepCount: Int = 0
    @State private var isBusyInLifeCycle: Bool = false
    @State private var speechBubbleText: String? = nil
    @State private var showConfetti: Bool = false
    @State private var showHarvestRoulette: Bool = false
    
    
    private let lifeTimer = Timer.publish(every: 30.0, on: .main, in: .common).autoconnect()
    
    private let groundY: CGFloat = 104
    private let stairStartX: CGFloat = -105
    private let stairStartY: CGFloat = 108
  
    // 別の記録を開いても、再生中の段や到着位置は変えない。
    @State private var playingSteps: [String] = []
    @State private var destination: CGSize = .zero
    private var stairEndX: CGFloat { destination.width }
    private var stairEndY: CGFloat { destination.height }
    

    
    var body: some View {
        ZStack {
            if isSprout && !isHomePreviewMode && !isBusyInLifeCycle {
                HStack(spacing: 4) {
                    Image(systemName: "drop.fill")
                        .foregroundStyle(.cyan)
                    Text(child ? "タップで みずやり" : "タップで水やり")
                }
                .font(.system(size: 10.5, weight: .bold))
                .foregroundStyle(season.cardPrimaryTextColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(season.contentCardBackgroundColor.opacity(0.92), in: Capsule())
                .shadow(color: .black.opacity(0.12), radius: 3, y: 1)
                .offset(x: 35, y: 45)
                .onTapGesture {
                    performSproutWatering()
                }
            }
            
            if !isHomePreviewMode && !isSprout && visibleStepCount > 0 {
                diagonalFineStairs
            }
            
            if showConfetti {
                CelebrationConfettiView()
                    .offset(x: stairEndX + 12, y: stairEndY - 10)
                    .allowsHitTesting(false)
            }
            
            characterWithBubbleView
                .offset(x: charOffsetX, y: isHomePreviewMode ? 88 : charOffsetY)
                .onTapGesture {
                    if isSprout {
                        performSproutWatering()
                    } else {
                        sayNaturalMurmur()
                    }
                }
            
            if showHarvestRoulette {
                HarvestRouletteOverlay(
                    seasonFruitImageName: season.fruitImageName,
                    child: child
                ) { isSuccess in
                    handleRouletteFinished(isSuccess: isSuccess)
                }
                .transition(.scale(scale: 0.7).combined(with: .opacity))
                .zIndex(20)
            }
        }
        .onAppear {
            if isSprout {
                performSproutWatering()
            } else {
                characterAction = .walk
                isFacingRight = true
                withAnimation(.easeInOut(duration: 4.5)) {
                    charOffsetX = -35
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 4.7) {
                    if !isBusyInLifeCycle {
                        withAnimation(.spring()) { characterAction = .sit }
                    }
                }
            }
        }
        .onReceive(lifeTimer) { _ in
            performCalmAutonomousAction()
        }
        .onChange(of: triggerClimb && !isBusyInLifeCycle, initial: true) { _, ready in
            guard ready, !isSprout, !targetSteps.isEmpty else { return }
            triggerClimb = false
            playingSteps = targetSteps
            destination = customEndOffset
            climbStairs()
        }
    }

    // MARK: - 芽の水やり
    private func performSproutWatering() {
        guard !isBusyInLifeCycle else { return }
        isBusyInLifeCycle = true
        isFacingRight = true
        characterAction = .walk
        withAnimation(.easeInOut(duration: 1.5)) {
            charOffsetX = -24
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.spring()) {
                characterAction = .water
                showSpeech(child ? "おおきく なあれ♪" : "じっくり考えを育てよう…♪")
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.2) {
            withAnimation(.spring()) {
                characterAction = .sit
                showSpeech(nil)
            }
            isBusyInLifeCycle = false
        }
    }
    
    private var seasonalStairColor: Color {
        switch season {
        case .spring: return Color(red: 0.96, green: 0.65, blue: 0.74)
        case .summer: return Color(red: 0.35, green: 0.78, blue: 0.85)
        case .autumn: return Color(red: 0.92, green: 0.62, blue: 0.30)
        case .winter: return Color(red: 0.75, green: 0.88, blue: 0.98)
        }
    }
    
    private var diagonalFineStairs: some View {
        let steps = playingSteps
        let reasonCount = max(steps.count, 1)
        let totalFineSteps = reasonCount * 2 + 1
        
        return ZStack {
            ForEach(0..<totalFineSteps, id: \.self) { stepIdx in
                if stepIdx < visibleStepCount {
                    fineStepItem(stepIdx: stepIdx, totalSteps: totalFineSteps, steps: steps)
                }
            }
        }
    }
    
    private func fineStepItem(stepIdx: Int, totalSteps: Int, steps: [String]) -> some View {
        let progress = CGFloat(stepIdx + 1) / CGFloat(totalSteps + 1)
        let stepX = stairStartX + (stairEndX - stairStartX) * progress
        let stepY = stairStartY + (stairEndY - stairStartY) * progress
        
        let reasonIndex = stepIdx / 2
        let isMilestone = (stepIdx % 2 == 1) && steps.indices.contains(reasonIndex)
        let isHighlighted = isMilestone && (activeStepIndex == reasonIndex)
        
        return HStack(spacing: 5) {
            Capsule()
                .fill(seasonalStairColor.opacity(isHighlighted ? 0.92 : (isMilestone ? 0.72 : 0.45)))
                .frame(width: isMilestone ? 28 : 22, height: 5.5)
                .overlay(Capsule().stroke(Color.white.opacity(0.85), lineWidth: 1))
                .shadow(color: seasonalStairColor.opacity(0.4), radius: 3, y: 1)
            
            if isMilestone {
                if isHighlighted {
                    Text(steps[reasonIndex])
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color(red: 0.18, green: 0.15, blue: 0.12))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 9))
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(seasonalStairColor, lineWidth: 1.2))
                        .lineLimit(2)
                        .frame(maxWidth: 135, alignment: .leading)
                } else {
                    Text("\(reasonIndex + 1)")
                        .font(.system(size: 9.5, weight: .bold).monospacedDigit())
                        .foregroundStyle(.white)
                        .frame(width: 17, height: 17)
                        .background(seasonalStairColor.opacity(0.85), in: Circle())
                        .fixedSize()
                }
            }
        }
        .offset(x: stepX + (isHighlighted ? 52 : (isMilestone ? 18 : 0)), y: stepY)
        .transition(.scale(scale: 0.5).combined(with: .opacity))
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: isHighlighted)
    }
    
    // MARK: - 記録の再生と収穫
    private func climbStairs() {
        guard !isBusyInLifeCycle else { return }
        isBusyInLifeCycle = true
        let validCount = max(targetSteps.count, 1)
        let totalFineSteps = validCount * 2 + 1
        
        showSpeech("…！")
        characterAction = .walk
        isFacingRight = (stairStartX >= charOffsetX)
        withAnimation(.easeInOut(duration: 1.4)) {
            charOffsetX = stairStartX - 6
            charOffsetY = groundY
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            showSpeech(nil)
            isFacingRight = true
            characterAction = .walk
            
            for stepIdx in 0..<totalFineSteps {
                let progress = CGFloat(stepIdx + 1) / CGFloat(totalFineSteps + 1)
                let targetX = stairStartX + (stairEndX - stairStartX) * progress - 4
                let targetY = stairStartY + (stairEndY - stairStartY) * progress - 34
                let reasonIdx = stepIdx / 2
                let isMilestone = (stepIdx % 2 == 1) && (reasonIdx < validCount)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(stepIdx) * 0.55) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        visibleStepCount = stepIdx + 1
                        if isMilestone { activeStepIndex = reasonIdx }
                    }
                    withAnimation(.easeOut(duration: 0.45)) {
                        charOffsetX = targetX
                        charOffsetY = targetY
                    }
                }
            }
            let reachTime = Double(totalFineSteps) * 0.55 + 0.2
            DispatchQueue.main.asyncAfter(deadline: .now() + reachTime) {
                withAnimation(.easeOut(duration: 0.5)) {
                    charOffsetX = stairEndX - 4
                    charOffsetY = stairEndY - 34
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + reachTime + 0.6) {
                withAnimation(.spring()) {
                    activeStepIndex = nil
                    showHarvestRoulette = climbsToFruit
                    if !climbsToFruit { visibleStepCount = 0 }
                }
                if !climbsToFruit {
                    finishAndReturnToGround(ateFruit: false, isBugEaten: false)
                }
            }
        }
    }

    private func handleRouletteFinished(isSuccess: Bool) {
        withAnimation(.spring()) {
            showHarvestRoulette = false
            if isSuccess {
                showConfetti = true
                showSpeech(child ? "やった！とれたよ！" : "収穫できた…！")
            } else {
                showSpeech(child ? "あ…むしに たべられちゃった…" : "残念…虫に食べられちゃった…")
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            showConfetti = false
            isFacingRight = false
            withAnimation(.easeInOut(duration: 1.8)) {
                charOffsetX = stairStartX - 6
                charOffsetY = groundY
                visibleStepCount = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            finishAndReturnToGround(ateFruit: isSuccess, isBugEaten: !isSuccess)
        }
    }
    private func finishAndReturnToGround(ateFruit: Bool, isBugEaten: Bool) {
        isFacingRight = true
        withAnimation(.easeInOut(duration: 1.1)) {
            charOffsetX = -65
            charOffsetY = groundY
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            if ateFruit {
                withAnimation(.spring()) {
                    characterAction = .eat
                    showSpeech("もぐもぐ…♪")
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
                    withAnimation(.spring()) {
                        characterAction = .sit
                        showSpeech(nil)
                    }
                    isBusyInLifeCycle = false
                }
            } else if isBugEaten {
                withAnimation(.spring()) {
                    characterAction = .sit
                    showSpeech(child ? "しょんぼり…また そだてよう" : "思い通りにいかないこともあるね…")
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.4) {
                    showSpeech(nil)
                    isBusyInLifeCycle = false
                }
            } else {
                withAnimation(.spring()) {
                    characterAction = .sit
                    showSpeech("ふぅ、ひとやすみ")
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
                    showSpeech(nil)
                    isBusyInLifeCycle = false
                }
            }
        }
    }
    private func performCalmAutonomousAction() {
        guard !isBusyInLifeCycle else { return }
        if isSprout {
            if Bool.random() {
                characterAction = .walk
                let targetX = CGFloat.random(in: -65...(-25))
                isFacingRight = (targetX >= charOffsetX)
                withAnimation(.easeInOut(duration: 4.5)) { charOffsetX = targetX }
                DispatchQueue.main.asyncAfter(deadline: .now() + 4.7) {
                    withAnimation(.spring()) { characterAction = .sit }
                }
            } else {
                performSproutWatering()
            }
            return
        }
        if isHomePreviewMode {
            if Bool.random() {
                sayNaturalMurmur()
            } else {
                characterAction = .walk
                let targetX = CGFloat.random(in: -85...30)
                isFacingRight = (targetX >= charOffsetX)
                withAnimation(.easeInOut(duration: 5.5)) { charOffsetX = targetX }
                DispatchQueue.main.asyncAfter(deadline: .now() + 5.7) {
                    withAnimation(.spring()) { characterAction = .sit }
                }
            }
            return
        }
        if Int.random(in: 0...9) <= 5 {
            characterAction = .walk
            let targetX = CGFloat.random(in: -85...40)
            isFacingRight = (targetX >= charOffsetX)
            withAnimation(.easeInOut(duration: 6.0)) {
                charOffsetX = targetX
                charOffsetY = groundY
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 6.2) {
                withAnimation(.spring()) { characterAction = .sit }
            }
        } else {
            withAnimation(.spring()) { characterAction = .sit }
            sayNaturalMurmur()
        }
    }
    private func showSpeech(_ text: String?) {
        withAnimation(.spring()) { speechBubbleText = text }
    }
    private func sayNaturalMurmur() {
        let seasonMurmur: String = {
            switch season {
            case .spring: return child ? "ぽかぽかするね" : "いい風だなあ"
            case .summer: return child ? "すずしいね" : "木陰が気持ちいい"
            case .autumn: return child ? "はっぱがきれい" : "空が高いなあ"
            case .winter: return child ? "さむいね" : "静かだなあ"
            }
        }()
        let lines = child ? [
            seasonMurmur,
            "うーん…？",
            "へぇ",
            "もうすこし よもうっと",
            "ふんふん♪"
        ] : [
            seasonMurmur,
            "うーん…？",
            "へぇ",
            "もう少し読んでみよう",
            "なるほど…？"
        ]
        showSpeech(lines.randomElement())
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            if !isBusyInLifeCycle { showSpeech(nil) }
        }
    }
    private var characterWithBubbleView: some View {
        ZStack(alignment: .top) {
            PhilosophyCharacterView(
                action: characterAction,
                isFacingRight: isFacingRight,
                style: characterStyle
            )
            .scaleEffect(isHomePreviewMode ? 1.05 : 1.25)
            if let speech = speechBubbleText {
                Text(speech)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color(red: 0.18, green: 0.15, blue: 0.12))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.96), in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(seasonalStairColor, lineWidth: 1.5))
                    .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
                    .fixedSize()
                    .offset(y: -42)
                    .transition(.scale(scale: 0.7).combined(with: .opacity))
            }
        }
    }
}
struct HarvestRouletteOverlay: View {
    let seasonFruitImageName: String
    let child: Bool
    let onResult: (Bool) -> Void
    @State private var rotationDegrees: Double = 0
    @State private var resultText: String? = nil
    @State private var isSuccessResult: Bool = true
    var body: some View {
        VStack(spacing: 10) {
            Text(child ? "しゅうかく ルーレット！" : "収穫ルーレット")
                .font(.caption.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.black.opacity(0.65), in: Capsule())
            ZStack {
                ZStack {
                    rouletteSlice(startAngle: 0, endAngle: 90, color: Color(red: 0.98, green: 0.82, blue: 0.45))
                    rouletteSlice(startAngle: 90, endAngle: 180, color: Color(red: 0.72, green: 0.82, blue: 0.76))
                    rouletteSlice(startAngle: 180, endAngle: 270, color: Color(red: 0.98, green: 0.82, blue: 0.45))
                    rouletteSlice(startAngle: 270, endAngle: 360, color: Color(red: 0.72, green: 0.82, blue: 0.76))
                    Image(seasonFruitImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 26, height: 26)
                        .offset(x: 26, y: 26)
                    Image(seasonFruitImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 26, height: 26)
                        .offset(x: -26, y: -26)
                    Image(systemName: "ant.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(Color(red: 0.35, green: 0.48, blue: 0.32))
                        .offset(x: -26, y: 26)
                    Image(systemName: "ant.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(Color(red: 0.35, green: 0.48, blue: 0.32))
                        .offset(x: 26, y: -26)
                }
                .frame(width: 130, height: 130)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white, lineWidth: 3))
                .shadow(color: .black.opacity(0.25), radius: 8)
                .rotationEffect(.degrees(rotationDegrees))
                Circle()
                    .fill(Color.white)
                    .frame(width: 18, height: 18)
                    .shadow(radius: 2)
                Image(systemName: "arrowtriangle.down.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.red)
                    .offset(y: -70)
            }
            if let resultText {
                Text(resultText)
                    .font(.subheadline.bold())
                    .foregroundStyle(isSuccessResult ? Color.orange : Color.secondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.95), in: Capsule())
                    .shadow(radius: 4)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        .onAppear {
            spinRoulette()
        }
    }
    private func rouletteSlice(startAngle: Double, endAngle: Double, color: Color) -> some View {
        Path { path in
            let center = CGPoint(x: 65, y: 65)
            path.move(to: center)
            path.addArc(
                center: center,
                radius: 65,
                startAngle: .degrees(startAngle),
                endAngle: .degrees(endAngle),
                clockwise: false
            )
            path.closeSubpath()
        }
        .fill(color)
    }
    private func spinRoulette() {
        let win = Bool.random()
        isSuccessResult = win
        let baseSpins = 360.0 * 4.0
        let targetAngle = win ? (baseSpins + 225.0) : (baseSpins + 135.0)
        withAnimation(.timingCurve(0.15, 0.85, 0.25, 1.0, duration: 2.2)) {
            rotationDegrees = targetAngle
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            withAnimation(.spring()) {
                resultText = win
                ? (child ? "あたり！しゅうかく せいこう！" : "収穫成功！")
                : (child ? "ざんねん…むしに たべられちゃった" : "残念…虫に食べられちゃった…")
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.8) {
            onResult(win)
        }
    }
}
struct CelebrationConfettiView: View {
    @State private var animate = false
    private let colors: [Color] = [.yellow, .orange, .pink, .mint, .cyan]
    var body: some View {
        ZStack {
            ForEach(0..<14) { i in
                confettiDot(index: i)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2)) { animate = true }
        }
    }
    private func confettiDot(index: Int) -> some View {
        let angle = Double(index) * (360.0 / 14.0) * .pi / 180.0
        let targetX: CGFloat = animate ? CGFloat(cos(angle)) * 55.0 : 0.0
        let targetY: CGFloat = animate ? CGFloat(sin(angle)) * 55.0 : 0.0
        return Circle()
            .fill(colors[index % colors.count])
            .frame(width: 6, height: 6)
            .offset(x: targetX, y: targetY)
            .opacity(animate ? 0.0 : 1.0)
    }
}

