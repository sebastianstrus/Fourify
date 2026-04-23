//
//  ContentView.swift
//  QuadLine
//
//  Created by Sebastian Strus on 4/22/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var showSplash = true
    @State private var showGame = false
    @State private var showSettings = false
    @State private var showOnboardingAgain = false
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashScreenView(isActive: $showSplash)
            } else if !hasSeenOnboarding {
                OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
            } else if showOnboardingAgain {
                OnboardingView(hasSeenOnboarding: Binding(
                    get: { true },
                    set: { newValue in
                        if newValue {
                            showOnboardingAgain = false
                        }
                    }
                ))
            } else if showSettings {
                SettingsView(isPresented: $showSettings, showOnboarding: $showOnboardingAgain)
            } else if showGame {
                GameBoardView(showGame: $showGame)
            } else {
                WelcomeView(showGame: $showGame, showSettings: $showSettings)
            }
        }
        .animation(.easeInOut, value: showSplash)
        .animation(.easeInOut, value: hasSeenOnboarding)
        .animation(.easeInOut, value: showGame)
        .animation(.easeInOut, value: showSettings)
        .animation(.easeInOut, value: showOnboardingAgain)
    }
}

#Preview {
    ContentView()
}
