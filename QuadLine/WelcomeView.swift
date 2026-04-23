//
//  WelcomeView.swift
//  QuadLine
//
//  Created by Sebastian Strus on 4/22/26.
//

import SwiftUI

struct WelcomeView: View {
    @Binding var showGame: Bool
    @Binding var showSettings: Bool
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e"), Color(hex: "0f3460")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack {
                    Spacer()
                    
                    // Logo/Title
                    VStack(spacing: 15) {
                        // Game pieces animation
                        HStack(spacing: 12) {
                            ForEach(0..<4) { index in
                                Circle()
                                    .fill(index % 2 == 0 ? Color.red : Color.yellow)
                                    .frame(width: 40, height: 40)
                                    .shadow(color: (index % 2 == 0 ? Color.red : Color.yellow).opacity(0.6), radius: 10)
                            }
                        }
                        
                        Text("QUADLINE", comment: "App title")
                            .font(.system(size: 52, weight: .bold))
                            .foregroundColor(.white)
                            .tracking(8)
                            .shadow(color: .blue.opacity(0.5), radius: 10)
                        
                        Text("Connect Four in a Row", comment: "App subtitle")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .tracking(2)
                    }
                    
                    Spacer()
                    
                    // Buttons
                    VStack(spacing: 20) {
                        // Start Playing Button
                        Button(action: {
                            SoundManager.shared.selectionHaptic()
                            withAnimation {
                                showGame = true
                            }
                        }) {
                            HStack {
                                Image(systemName: "play.fill")
                                    .font(.title3)
                                Text("Start Playing", comment: "Start playing button")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: 300)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(15)
                            .shadow(color: .blue.opacity(0.5), radius: 15, y: 5)
                        }
                        
                        // Settings Button
                        Button(action: {
                            SoundManager.shared.selectionHaptic()
                            withAnimation {
                                showSettings = true
                            }
                        }) {
                            HStack {
                                Image(systemName: "gearshape.fill")
                                    .font(.title3)
                                Text("Settings", comment: "Settings button")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: 300)
                            .padding(.vertical, 18)
                            .background(
                                Color.white.opacity(0.2)
                            )
                            .cornerRadius(15)
                        }
                    }
                    
                    Spacer()
                }
            }
        }
        .statusBar(hidden: true)
    }
}

#Preview {
    WelcomeView(showGame: .constant(false), showSettings: .constant(false))
}
