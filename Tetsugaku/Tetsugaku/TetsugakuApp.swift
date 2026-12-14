//
//  TetsugakuApp.swift
//  Tetsugaku
//

import SwiftUI

@main
struct TetsugakuApp: App {
    @StateObject private var answerStore = AnswerStore()
    @StateObject private var definitionStore = DefinitionStore()
    @StateObject private var thinkingSessionStore = ThinkingSessionStore()
    @StateObject private var philosophyPostStore = MyPhilosophyPostStore()
    @StateObject private var appSettings = AppSettingsStore()
    @StateObject private var navigationStore = AppNavigationStore()
    @StateObject private var aiSettings = AISettingsStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(answerStore)
                .environmentObject(definitionStore)
                .environmentObject(thinkingSessionStore)
                .environmentObject(philosophyPostStore)
                .environmentObject(appSettings)
                .environmentObject(navigationStore)
                .environmentObject(aiSettings)
        }
    }
}
