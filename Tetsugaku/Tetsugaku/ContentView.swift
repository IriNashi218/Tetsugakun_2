//
//  ContentView.swift
//  Tetsugaku
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var navigationStore: AppNavigationStore
    @State private var showsSplash = true
    
    var body: some View {
        ZStack {
            if showsSplash {
                TetsugakuSplashView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        showsSplash = false
                    }
                }
                .transition(.opacity)
                .zIndex(1)
            } else {
                NavigationStack {
                    HomeView()
                }
                .seasonalAppBackground()
                .id(navigationStore.rootID)
                .transition(.opacity)
            }
        }
    }
}
