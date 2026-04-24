//
//  GameBoardView.swift
//  Fourify
//
//  Created by Sebastian Strus on 4/22/26.
//

import SwiftUI

struct GameBoardView: View {
    @Binding var showGame: Bool
    @State private var game = GameModel()
    @State private var animatingDiscs: [AnimatedDisc] = []
    @State private var showWinAnimation = false
    @State private var showResetConfirmation = false
    
    var body: some View {
        GeometryReader { geometry in
            let availableHeight = geometry.size.height
            let availableWidth = geometry.size.width
            
            // Calculate optimal cell size - make board as large as possible
            let sidebarWidth: CGFloat = 250
            let boardAreaWidth = availableWidth - sidebarWidth - 40
            let boardAreaHeight = availableHeight - 40
            
            let maxCellFromHeight = (boardAreaHeight - 30) / CGFloat(GameModel.rows)
            let maxCellFromWidth = (boardAreaWidth - 30) / CGFloat(GameModel.columns)
            let cellSize = min(maxCellFromHeight, maxCellFromWidth, 140)
            let discSize = cellSize * 0.88
            
            ZStack {
                // Background gradient with debug long press
                LinearGradient(
                    colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                .onLongPressGesture(minimumDuration: 5.0) {
                    // Debug: Reset cache and crash app
                    resetAppCache()
                }
                
                // Centered content
                VStack {
                    Spacer()
                    HStack(spacing: 20) {
                        // Left sidebar with controls
                        sidebarView(cellSize: cellSize)
                            .frame(width: sidebarWidth)
                        
                        // Game board container with win overlay
                        gameBoard(cellSize: cellSize, discSize: discSize)
                            .overlay(
                                Group {
                                    if showWinAnimation {
                                        WinCelebrationView(winner: getWinner())
                                            .transition(.scale.combined(with: .opacity))
                                    }
                                }
                            )
                    }
                    .padding(.horizontal, 20)
                    Spacer()
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .statusBar(hidden: true)
    }
    
    // MARK: - Sidebar View
    private func sidebarView(cellSize: CGFloat) -> some View {
        VStack(spacing: 0) {
                // Back button
                HStack {
                    Button(action: {
                        SoundManager.shared.selectionHaptic()
                        withAnimation {
                            showGame = false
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
                }
                .padding(.bottom, 20)
                .padding(.leading, UIDevice.current.userInterfaceIdiom == .phone ? 0 : 22)
                .padding(.top, 10)
                
                Spacer(minLength: 20)
                
                // Current player indicator
                VStack(spacing: 10) {
                    Text("Current Player", comment: "Current player label")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Circle()
                        .fill(game.currentPlayer.color)
                        .frame(width: 60, height: 60)
                        .shadow(color: game.currentPlayer.color.opacity(0.6), radius: 10)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: 3)
                        )
                        .scaleEffect({
                            if case .playing = game.gameState {
                                return 1.0
                            } else {
                                return 0.8
                            }
                        }())
                        .animation(.easeInOut(duration: 0.3), value: game.currentPlayer)
                }
                
                Spacer(minLength: 15)
                
                // Status message - fixed height to prevent layout shift
                statusMessage
                    .frame(height: 90)
                
                Spacer(minLength: 15)
            
                // New Game button - only show during active gameplay, not when game is over
                if case .playing = game.gameState {
                    Button(action: {
                        SoundManager.shared.selectionHaptic()
                        // Only show confirmation if game has started (has moves)
                        if game.moveHistory.isEmpty {
                            // No moves made, just reset directly
                            resetGame()
                        } else {
                            // Game in progress, ask for confirmation
                            withAnimation {
                                showResetConfirmation = true
                            }
                        }
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("New Game", comment: "New game button")
                        }
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.2))
                        )
                    }
                    .alert(String(localized: "New Game"), isPresented: $showResetConfirmation) {
                        Button(String(localized: "Cancel"), role: .cancel) { }
                        Button(String(localized: "New Game"), role: .destructive) {
                            resetGame()
                        }
                    } message: {
                        Text("Are you sure you want to start a new game? Current progress will be lost.", comment: "New game confirmation message")
                    }
                }
                
                Spacer(minLength: 20)
            }
    }
    
    // MARK: - Game Board
    private func gameBoard(cellSize: CGFloat, discSize: CGFloat) -> some View {
        let spacing: CGFloat = cellSize > 60 ? 8 : 6
        let padding: CGFloat = cellSize > 60 ? 15 : 10
        
        return ZStack(alignment: .topLeading) {
            // Layer 1: Background area with discs (behind board)
            ZStack {
                // Background color
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color(hex: "16213e"))
                
                // All discs (both animated and static)
                VStack(spacing: spacing) {
                    ForEach(0..<GameModel.rows, id: \.self) { row in
                        HStack(spacing: spacing) {
                            ForEach(0..<GameModel.columns, id: \.self) { col in
                                // Static disc if present
                                ZStack {
                                    if case .filled(let player) = game.board[row][col] {
                                        let isWinningCell = isPartOfWinningLine(row: row, col: col)
                                        let isAnimating = animatingDiscs.contains(where: { $0.row == row && $0.col == col })
                                        
                                        Circle()
                                            .fill(player.color)
                                            .frame(width: discSize, height: discSize)
                                            .shadow(color: player.color.opacity(0.6), radius: isWinningCell ? 15 : 8)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.white.opacity(isWinningCell ? 1.0 : 0.0), lineWidth: cellSize > 60 ? 4 : 2)
                                            )
                                            .scaleEffect(isWinningCell && showWinAnimation ? 1.1 : 1.0)
                                            .animation(
                                                isWinningCell ? .easeInOut(duration: 0.5).repeatForever(autoreverses: true) : .default,
                                                value: showWinAnimation
                                            )
                                            .opacity(isAnimating ? 0 : 1)
                                    }
                                }
                                .frame(width: cellSize, height: cellSize)
                            }
                        }
                    }
                }
                .padding(padding)
                
                // Animated falling discs
                ForEach(animatingDiscs) { disc in
                    Circle()
                        .fill(disc.player.color)
                        .frame(width: discSize, height: discSize)
                        .shadow(color: disc.player.color.opacity(0.6), radius: 6)
                        .position(
                            x: padding + cellSize / 2 + CGFloat(disc.col) * (cellSize + spacing),
                            y: disc.offset
                        )
                }
            }
            .allowsHitTesting(false)
            
            // Layer 2: Blue board with holes on top
            Canvas { context, size in
                // Draw the blue board background
                let rect = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 15)
                context.fill(rect, with: .color(Color(hex: "0f3460")))
                
                // Cut out circles for holes
                context.blendMode = .destinationOut
                
                for row in 0..<GameModel.rows {
                    for col in 0..<GameModel.columns {
                        let x = padding + CGFloat(col) * (cellSize + spacing) + cellSize / 2
                        let y = padding + CGFloat(row) * (cellSize + spacing) + cellSize / 2
                        
                        let circlePath = Path(ellipseIn: CGRect(
                            x: x - cellSize / 2,
                            y: y - cellSize / 2,
                            width: cellSize,
                            height: cellSize
                        ))
                        
                        context.fill(circlePath, with: .color(.white))
                    }
                }
            }
            .allowsHitTesting(false)
            .shadow(color: .black.opacity(0.4), radius: 15, y: 8)
            
            // Layer 3: Invisible tap buttons
            VStack(spacing: spacing) {
                ForEach(0..<GameModel.rows, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(0..<GameModel.columns, id: \.self) { col in
                            Button(action: {
                                handleCellTap(col: col, cellSize: cellSize, discSize: discSize)
                            }) {
                                Color.white.opacity(0.001)
                                    .frame(width: cellSize, height: cellSize)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .padding(padding)
        }
        .frame(
            width: CGFloat(GameModel.columns) * cellSize + CGFloat(GameModel.columns - 1) * spacing + padding * 2,
            height: CGFloat(GameModel.rows) * cellSize + CGFloat(GameModel.rows - 1) * spacing + padding * 2
        )
    }
    
    // MARK: - Status Message
    private var statusMessage: some View {
        Group {
            switch game.gameState {
            case .playing:
                EmptyView()
                
            case .won(let player, _):
                VStack(spacing: 8) {
                    Text(player.localizedName)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(player.color)
                    
                    Text("Wins! 🎉", comment: "Win message")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Button(action: {
                        SoundManager.shared.selectionHaptic()
                        resetGame()
                    }) {
                        Text("Play Again", comment: "Play again button")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(player.color)
                            )
                    }
                    .padding()
                }
                
            case .draw:
                VStack(spacing: 8) {
                    Text("It's a Draw!", comment: "Draw message")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Button(action: {
                        SoundManager.shared.selectionHaptic()
                        resetGame()
                    }) {
                        Text("Play Again", comment: "Play again button after draw")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(Color.blue)
                            )
                    }
                }
            }
        }
        .multilineTextAlignment(.center)
        .shadow(color: .black.opacity(0.3), radius: 5)
    }
    
    // MARK: - Helper Methods
    private func handleCellTap(col: Int, cellSize: CGFloat, discSize: CGFloat) {
        guard case .playing = game.gameState else { return }
        
        if let position = game.dropDisc(in: col) {
            // Play haptic only (sound will play after animation)
            SoundManager.shared.mediumHaptic()
            
            // Animate the disc falling
            animateDiscDrop(row: position.row, col: col, player: game.board[position.row][col], cellSize: cellSize, discSize: discSize)
            
            // Play drop sound after animation completes (on background thread to avoid lag)
            DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.30) {
                SoundManager.shared.playSound("drop")
            }
            
            // Check for game end
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                checkGameEnd()
            }
        } else {
            // Column full - warning haptic
            SoundManager.shared.warningHaptic()
        }
    }
    
    private func animateDiscDrop(row: Int, col: Int, player: CellState, cellSize: CGFloat, discSize: CGFloat) {
        guard case .filled(let p) = player else { return }
        
        let spacing: CGFloat = cellSize > 60 ? 8 : 6
        let padding: CGFloat = cellSize > 60 ? 15 : 10
        let startY: CGFloat = -50
        let endY = CGFloat(row) * (cellSize + spacing) + cellSize / 2 + padding
        
        let disc = AnimatedDisc(
            id: UUID(),
            player: p,
            row: row,
            col: col,
            offset: startY
        )
        
        animatingDiscs.append(disc)
        
        withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
            if let index = animatingDiscs.firstIndex(where: { $0.id == disc.id }) {
                animatingDiscs[index].offset = endY
            }
        }
        
        // Remove animated disc after animation completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            animatingDiscs.removeAll { $0.id == disc.id }
        }
    }
    
    private func checkGameEnd() {
        switch game.gameState {
        case .won(_, _):
            SoundManager.shared.playSound("win")
            SoundManager.shared.successHaptic()
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                showWinAnimation = true
            }
            
        case .draw:
            SoundManager.shared.playSound("draw")
            SoundManager.shared.lightHaptic()
            
        case .playing:
            break
        }
    }
    
    private func resetGame() {
        SoundManager.shared.playSound("reset")
        SoundManager.shared.lightHaptic()
        
        withAnimation {
            showWinAnimation = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            game.resetGame()
            animatingDiscs.removeAll()
        }
    }
    
    private func isPartOfWinningLine(row: Int, col: Int) -> Bool {
        if case .won(_, let winningCells) = game.gameState {
            return winningCells.contains { $0.row == row && $0.col == col }
        }
        return false
    }
    
    private func getWinner() -> Player? {
        if case .won(let player, _) = game.gameState {
            return player
        }
        return nil
    }
    
    // MARK: - Debug Method
    private func resetAppCache() {
        // Clear UserDefaults (app cache)
        if let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
            UserDefaults.standard.synchronize()
        }
        
        // Force crash the app
        fatalError("Debug: App cache cleared and forcing crash")
    }
}

// MARK: - Supporting Types
struct AnimatedDisc: Identifiable {
    let id: UUID
    let player: Player
    let row: Int
    let col: Int
    var offset: CGFloat
}

// MARK: - Win Celebration View
struct WinCelebrationView: View {
    let winner: Player?
    @State private var scale: CGFloat = 0.5
    @State private var rotation: Double = 0
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            // Semi-transparent background - only covers the board area
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.black.opacity(0.7))
            
            // Celebration elements
            VStack(spacing: 15) {
                Text("Victory!", comment: "Victory message")
                    .font(.system(size: 50, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: winner?.color.opacity(0.8) ?? .clear, radius: 20)
                
                if let winner = winner {
                    Circle()
                        .fill(winner.color)
                        .frame(width: 100, height: 100)
                        .shadow(color: winner.color.opacity(0.8), radius: 30)
                        .overlay(
                            Image(systemName: "crown.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                        )
                        .scaleEffect(scale)
                        .rotationEffect(.degrees(rotation))
                }
            }
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
            
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    GameBoardView(showGame: .constant(true))
}
