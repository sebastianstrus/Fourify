//
//  SettingsView.swift
//  Fourify
//
//  Created by Sebastian Strus on 4/22/26.
//

import SwiftUI

struct SettingsView: View {
    @Binding var isPresented: Bool
    @State private var settings = GameSettings.shared
    @State private var showingTutorial = false
    
    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button(action: {
                            SoundManager.shared.selectionHaptic()
                            withAnimation {
                                isPresented = false
                            }
                        }) {
                            HStack {
                                Image(systemName: "chevron.left")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                Text("Menu", comment: "Menu button")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white.opacity(0.8))

                        }
                        
                        Spacer()
                        
                        Text("Settings", comment: "Settings title")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white.opacity(0.8))
                        
                        Spacer()
                        
                        Color.clear
                            .frame(width: 60, height: 20)
                        
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    ScrollView {
                        VStack(spacing: 30) {
                            // Player Colors Section
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Player Colors", comment: "Player colors section")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                // Player 1 Color
                                VStack(alignment: .leading, spacing: 0) {
                                    Text("Player 1", comment: "Player 1 label")
                                        .font(.headline)
                                        .foregroundColor(.white.opacity(0.8))
                                        .padding(.horizontal)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 15) {
                                            ForEach(PlayerColor.allCases, id: \.self) { color in
                                                ColorSelectionButton(
                                                    color: color,
                                                    isSelected: settings.player1Color == color,
                                                    action: {
                                                        SoundManager.shared.selectionHaptic()
                                                        if color != settings.player2Color {
                                                            settings.player1Color = color
                                                        }
                                                    }
                                                )
                                                .opacity(color == settings.player2Color ? 0.3 : 1.0)
                                            }
                                        }
                                        .padding()
                                    }
                                }
                                
                                // Player 2 Color
                                VStack(alignment: .leading, spacing: 0) {
                                    Text("Player 2", comment: "Player 2 label")
                                        .font(.headline)
                                        .foregroundColor(.white.opacity(0.8))
                                        .padding(.horizontal)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 15) {
                                            ForEach(PlayerColor.allCases, id: \.self) { color in
                                                ColorSelectionButton(
                                                    color: color,
                                                    isSelected: settings.player2Color == color,
                                                    action: {
                                                        SoundManager.shared.selectionHaptic()
                                                        if color != settings.player1Color {
                                                            settings.player2Color = color
                                                        }
                                                    }
                                                )
                                                .opacity(color == settings.player1Color ? 0.3 : 1.0)
                                            }
                                        }
                                        .padding()
                                    }
                                }
                            }
                            .padding(.vertical)
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white.opacity(0.1))
                            )
                            .padding(.horizontal)
                            
                            // Language Section
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Language", comment: "Language section")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                Button(action: {
                                    SoundManager.shared.selectionHaptic()
                                    openAppSettings()
                                }) {
                                    HStack {
                                        Image(systemName: "globe")
                                            .font(.title3)
                                            .foregroundColor(.white)
                                        Text("App Language", comment: "App language button")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text(currentLanguageName)
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.7))
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 15)
                                            .fill(Color.white.opacity(0.1))
                                    )
                                }
                                .padding(.horizontal)
                            }
                            
                            // Sound Section
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Audio", comment: "Audio section")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                Toggle(isOn: $settings.soundEnabled) {
                                    HStack {
                                        Image(systemName: settings.soundEnabled ? "speaker.wave.3.fill" : "speaker.slash.fill")
                                            .font(.title3)
                                            .foregroundColor(.white)
                                        Text("Sound Effects", comment: "Sound effects toggle")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                    }
                                }
                                .tint(.blue)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 15)
                                        .fill(Color.white.opacity(0.1))
                                )
                                .padding(.horizontal)
                            }
                            
                            // About Section
                            VStack(alignment: .leading, spacing: 15) {
                                Text("About", comment: "About section")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)
                                
                                VStack(spacing: 12) {
                                    Button(action: {
                                        SoundManager.shared.selectionHaptic()
                                        withAnimation {
                                            showingTutorial = true
                                        }
                                    }) {
                                        HStack {
                                            Image(systemName: "info.circle.fill")
                                                .font(.title3)
                                                .foregroundColor(.white)
                                            Text("Intro Slides", comment: "Intro slides button")
                                                .font(.headline)
                                                .foregroundColor(.white)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .foregroundColor(.white.opacity(0.5))
                                        }
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 15)
                                                .fill(Color.white.opacity(0.1))
                                        )
                                    }
                                    
                                    // Version info
                                    HStack {
                                        Image(systemName: "app.badge")
                                            .font(.title3)
                                            .foregroundColor(.white)
                                        Text("Version", comment: "Version label")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text(appVersion)
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 15)
                                            .fill(Color.white.opacity(0.1))
                                    )
                                }
                                .padding(.horizontal)
                            }
                            
                            Spacer(minLength: 40)
                        }
                        .padding(.top, 15)
                    }
                }
            }
        }
        .statusBar(hidden: true)
        .fullScreenCover(isPresented: $showingTutorial) {
            OnboardingView(hasSeenOnboarding: Binding(
                get: { false },
                set: { newValue in
                    if newValue {
                        showingTutorial = false
                    }
                }
            ))
        }
    }
    
    // MARK: - Helper Methods
    private var currentLanguageName: String {
        let currentLocale = Locale.current
        let languageCode = currentLocale.language.languageCode?.identifier ?? "en"
        
        // Get the localized name in the current language
        if let localizedName = currentLocale.localizedString(forLanguageCode: languageCode) {
            return localizedName.capitalized
        }
        
        return "English"
    }
    
    private func openAppSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// Color Selection Button Component
struct ColorSelectionButton: View {
    let color: PlayerColor
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Circle()
                    .fill(color.color)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: isSelected ? 3 : 0)
                    )
                    .shadow(color: color.color.opacity(0.6), radius: isSelected ? 10 : 6)
                    .scaleEffect(isSelected ? 1.0 : 1.0)
                
                Text(color.localizedName)
                    .font(.caption2)
                    .fontWeight(isSelected ? .bold : .regular)
                    .foregroundColor(.white)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

#Preview {
    SettingsView(isPresented: .constant(true))
}
