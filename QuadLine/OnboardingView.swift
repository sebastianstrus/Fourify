//
//  OnboardingView.swift
//  QuadLine
//
//  Created by Sebastian Strus on 4/22/26.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    @State private var currentPage = 0
    
    private var pages: [OnboardingPage] {
        [
            OnboardingPage(
                icon: "gamecontroller.fill",
                title: String(localized: "Welcome to QuadLine"),
                description: String(localized: "A classic strategy game for two players"),
                color: Color.blue
            ),
            OnboardingPage(
                icon: "circle.fill",
                title: String(localized: "How to Play"),
                description: String(localized: "Take turns dropping discs into columns. Connect four of your color in a row to win!"),
                color: Color.red
            ),
            OnboardingPage(
                icon: "line.diagonal",
                title: String(localized: "Win Conditions"),
                description: String(localized: "Connect four discs horizontally, vertically, or diagonally"),
                color: Color.yellow
            ),
            OnboardingPage(
                icon: "arrow.triangle.2.circlepath",
                title: String(localized: "Ready to Play?"),
                description: String(localized: "Tap anywhere on a column to drop your disc. Good luck!"),
                color: Color.green
            )
        ]
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                HStack(spacing: 0) {
                    // Left side - Content
                    VStack(spacing: 20) {
                        // Skip button
                        HStack {
                            Spacer()
                            Button(action: {
                                SoundManager.shared.selectionHaptic()
                                hasSeenOnboarding = true
                            }) {
                                Text("Skip", comment: "Skip onboarding button")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.7))
                                    .padding()
                            }
                        }
                        
                        Spacer()
                        
                        // Page content
                        OnboardingPageView(page: pages[currentPage])
                            .frame(maxWidth: .infinity)
                            .id(currentPage)
                        
                        // Page indicators
                        HStack(spacing: 8) {
                            ForEach(0..<pages.count, id: \.self) { index in
                                Circle()
                                    .fill(index == currentPage ? pages[currentPage].color : Color.white.opacity(0.3))
                                    .frame(width: 10, height: 10)
                                    .scaleEffect(index == currentPage ? 1.2 : 1.0)
                                    .animation(.spring(response: 0.3), value: currentPage)
                            }
                        }
                        .padding(.bottom, 10)
                        
                        Spacer()
                        
                        // Navigation buttons
                        HStack(spacing: 20) {
                            if currentPage > 0 {
                                Button(action: {
                                    SoundManager.shared.selectionHaptic()
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        currentPage -= 1
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "chevron.left")
                                        Text("Back", comment: "Back button")
                                    }
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 30)
                                    .padding(.vertical, 15)
                                    .background(
                                        Capsule()
                                            .fill(Color.white.opacity(0.2))
                                    )
                                }
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                SoundManager.shared.selectionHaptic()
                                if currentPage < pages.count - 1 {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        currentPage += 1
                                    }
                                } else {
                                    hasSeenOnboarding = true
                                }
                            }) {
                                HStack {
                                    Text(currentPage < pages.count - 1 ? String(localized: "Next") : String(localized: "Start"))
                                    Image(systemName: "chevron.right")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 15)
                                .background(
                                    Capsule()
                                        .fill(pages[currentPage].color)
                                )
                            }
                        }
                        .padding(.horizontal, 40)
                        .padding(.bottom, 30)
                    }
                }
            }
        }
        .statusBar(hidden: true)
    }
}

// MARK: - Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        HStack(spacing: 40) {
            // Icon on the left
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: page.icon)
                    .font(.system(size: 50))
                    .foregroundColor(page.color)
            }
            .shadow(color: page.color.opacity(0.5), radius: 20)
            
            // Text content on the right
            VStack(alignment: .leading, spacing: 15) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                
                Text(page.description)
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: 400, alignment: .leading)
            
            Spacer()
        }
        .padding(.horizontal, 60)
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        ))
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let color: Color
}

#Preview {
    OnboardingView(hasSeenOnboarding: .constant(false))
}
