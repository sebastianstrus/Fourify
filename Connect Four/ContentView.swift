//
//  ContentView.swift
//  Connect Four
//
//  Created by Sebastian Strus on 4/22/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashScreenView(isActive: $showSplash)
            } else if !hasSeenOnboarding {
                OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
            } else {
                GameBoardView()
            }
        }
        .animation(.easeInOut, value: showSplash)
        .animation(.easeInOut, value: hasSeenOnboarding)
    }
}

#Preview {
    ContentView()
}
