//
//  SplashScreenView.swift
//  QuadLine
//
//  Created by Sebastian Strus on 4/22/26.
//

import SwiftUI

struct SplashScreenView: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = 0
    @State private var showDiscs = false
    @Binding var isActive: Bool
    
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
                
                // Center content horizontally for landscape
                HStack {
                    Spacer()
                    
                    VStack(spacing: 15) {
                        // Animated logo
                        ZStack {
                            // Outer glow circle
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color.blue.opacity(0.3), Color.clear],
                                        center: .center,
                                        startRadius: 25,
                                        endRadius: 80
                                    )
                                )
                                .frame(width: 160, height: 160)
                                .scaleEffect(showDiscs ? 1.2 : 0.8)
                                .opacity(showDiscs ? 0.5 : 0)
                            
                            // Game pieces representation
                            HStack(spacing: 8) {
                                ForEach(0..<4) { index in
                                    Circle()
                                        .fill(index % 2 == 0 ? Color.red : Color.yellow)
                                        .frame(width: 28, height: 28)
                                        .shadow(color: (index % 2 == 0 ? Color.red : Color.yellow).opacity(0.6), radius: 8)
                                        .scaleEffect(showDiscs ? 1.0 : 0.3)
                                        .opacity(showDiscs ? 1.0 : 0)
                                        .animation(.spring(response: 0.6, dampingFraction: 0.6).delay(Double(index) * 0.1), value: showDiscs)
                                }
                            }
                            .rotationEffect(.degrees(rotation))
                        }
                        .scaleEffect(scale)
                        .opacity(opacity)
                        
                        // App title
                        VStack(spacing: 6) {
                            Text("QuadLine")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.white)
                                .tracking(5)
                            
//                            Text("FOUR")
//                                .font(.system(size: 36, weight: .bold))
//                                .foregroundColor(.blue)
//                                .tracking(5)
                        }
                        .opacity(opacity)
                        .offset(y: showDiscs ? 0 : 20)
                        
                        // Loading indicator
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.2)
                            .opacity(showDiscs ? 1.0 : 0)
                            .padding(.top, 8)
                    }
                    
                    Spacer()
                }
            }
        }
        .statusBar(hidden: true)
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        // Initial fade in and scale
        withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
            scale = 1.0
            opacity = 1.0
        }
        
        // Show discs after initial animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                showDiscs = true
            }
        }
        
        // Rotate animation
        withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
            rotation = 360
        }
        
        // Transition to main view
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation {
                isActive = false
            }
        }
    }
}

#Preview {
    SplashScreenView(isActive: .constant(true))
}
