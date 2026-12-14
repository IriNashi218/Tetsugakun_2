import SwiftUI
import UIKit

//アプリ起動時画像管理
enum SplashAssetNames {
    static let launchIllustrationImageName = "nitye2"
    static let appLogoImageName = "tetsugakuLogo"
}

//起動画面
struct TetsugakuSplashView: View {
    let onFinished: () -> Void
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsIllustration = false
    @State private var showsLogo = false
    @State private var showsTagline = false
    @State private var didStart = false
    @State private var didFinish = false
    
    var body: some View {
        ZStack {
            splashBackground
            
            VStack(spacing: 22) {
                Spacer(minLength: 70)
                
                launchIllustration
                    .frame(maxWidth: 285, maxHeight: 330)
                    .scaleEffect(showsIllustration ? 1 : 0.92)
                    .offset(y: showsIllustration ? 0 : 48)
                    .opacity(showsIllustration ? 1 : 0)
                
                logo
                    .scaleEffect(showsLogo ? 1 : 0.96)
                    .offset(y: showsLogo ? 0 : 28)
                    .opacity(showsLogo ? 1 : 0)
                
                Text("考えるって、おもしろい。")
                    .font(.system(.headline, design: .rounded, weight: .medium))
                    .foregroundStyle(Color(red: 0.24, green: 0.31, blue: 0.30).opacity(0.82))
                    .offset(y: showsTagline ? 0 : 18)
                    .opacity(showsTagline ? 1 : 0)
                
                Spacer(minLength: 64)
            }
            .padding(.horizontal, 28)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Tetsugaku。考えるって、おもしろい。")
        .task { await playAnimation() }
    }
    
    private var splashBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.97, blue: 0.92),
                    Color(red: 0.90, green: 0.97, blue: 0.94),
                    Color(red: 0.98, green: 0.91, blue: 0.93)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(.white.opacity(0.38))
                .frame(width: 330, height: 330)
                .blur(radius: 24)
                .offset(x: 120, y: -230)
            Circle()
                .fill(Color.pink.opacity(0.09))
                .frame(width: 280, height: 280)
                .blur(radius: 30)
                .offset(x: -130, y: 290)
        }
        .ignoresSafeArea()
    }
    
    @ViewBuilder private var launchIllustration: some View {
        if UIImage(named: SplashAssetNames.launchIllustrationImageName) != nil {
            Image(SplashAssetNames.launchIllustrationImageName)
                .resizable()
                .renderingMode(.original)
                .scaledToFit()
                .shadow(color: Color(red: 0.31, green: 0.24, blue: 0.36).opacity(0.12), radius: 18, y: 10)
        } else {
            Image(systemName: "face.smiling.inverse")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color.indigo.opacity(0.58))
                .padding(74)
        }
    }
    
    @ViewBuilder private var logo: some View {
        if UIImage(named: SplashAssetNames.appLogoImageName) != nil {
            Image(SplashAssetNames.appLogoImageName)
                .resizable()
                .renderingMode(.original)
                .scaledToFit()
                .frame(maxWidth: 230, maxHeight: 70)
        } else {
            Text("Tetsugaku")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.28, green: 0.24, blue: 0.42))
                .tracking(0.8)
        }
    }
    
    @MainActor
    private func playAnimation() async {
        guard !didStart else { return }
        didStart = true
        
        if reduceMotion {
            showsIllustration = true
            showsLogo = true
            showsTagline = true
            try? await Task.sleep(for: .milliseconds(1_300))
            finishIfNeeded()
            return
        }
        
        withAnimation(.easeOut(duration: 0.68)) {
            showsIllustration = true
        }
        try? await Task.sleep(for: .milliseconds(360))
        guard !Task.isCancelled else { return }
        
        withAnimation(.easeOut(duration: 0.56)) {
            showsLogo = true
        }
        try? await Task.sleep(for: .milliseconds(300))
        guard !Task.isCancelled else { return }
        
        withAnimation(.easeOut(duration: 0.46)) {
            showsTagline = true
        }
        try? await Task.sleep(for: .milliseconds(850))
        guard !Task.isCancelled else { return }
        finishIfNeeded()
    }
    
    @MainActor
    private func finishIfNeeded() {
        guard !didFinish else { return }
        didFinish = true
        onFinished()
    }
}
