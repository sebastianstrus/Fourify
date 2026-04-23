//
//  GameModel.swift
//  QuadLine
//
//  Created by Sebastian Strus on 4/22/26.
//

import SwiftUI

// Player representation
enum Player: String {
    case player1 = "Player 1"
    case player2 = "Player 2"
    
    var localizedName: String {
        String(localized: String.LocalizationValue(rawValue))
    }
    
    var color: Color {
        let settings = GameSettings.shared
        switch self {
        case .player1: return settings.player1Color.color
        case .player2: return settings.player2Color.color
        }
    }
}

// Cell state on the board
enum CellState: Equatable {
    case empty
    case filled(Player)
}

// Game state
enum GameState {
    case playing
    case won(Player, winningCells: [(row: Int, col: Int)])
    case draw
}

// Main game model
@Observable
class GameModel {
    static let rows = 6
    static let columns = 7
    
    var board: [[CellState]]
    var currentPlayer: Player
    var gameState: GameState
    var moveHistory: [(row: Int, col: Int)] = []
    
    init() {
        board = Array(repeating: Array(repeating: .empty, count: GameModel.columns), count: GameModel.rows)
        currentPlayer = .player1
        gameState = .playing
    }
    
    // Drop a disc in the specified column
    func dropDisc(in column: Int) -> (row: Int, col: Int)? {
        guard case .playing = gameState else { return nil }
        guard column >= 0 && column < GameModel.columns else { return nil }
        
        // Find the lowest empty row in this column
        for row in (0..<GameModel.rows).reversed() {
            if board[row][column] == .empty {
                board[row][column] = .filled(currentPlayer)
                moveHistory.append((row, column))
                
                // Check for win
                if let winningCells = checkWin(row: row, col: column) {
                    gameState = .won(currentPlayer, winningCells: winningCells)
                } else if isBoardFull() {
                    gameState = .draw
                } else {
                    // Switch player
                    currentPlayer = currentPlayer == .player1 ? .player2 : .player1
                }
                
                return (row, column)
            }
        }
        
        return nil // Column is full
    }
    
    // Check if the board is full
    private func isBoardFull() -> Bool {
        for col in 0..<GameModel.columns {
            if board[0][col] == .empty {
                return false
            }
        }
        return true
    }
    
    // Check for a win after placing a disc at (row, col)
    private func checkWin(row: Int, col: Int) -> [(row: Int, col: Int)]? {
        guard case .filled(let player) = board[row][col] else { return nil }
        
        // Check all four directions
        let directions: [(dx: Int, dy: Int)] = [
            (0, 1),  // Horizontal
            (1, 0),  // Vertical
            (1, 1),  // Diagonal down-right
            (1, -1)  // Diagonal down-left
        ]
        
        for direction in directions {
            if let winningCells = checkDirection(row: row, col: col, dx: direction.dx, dy: direction.dy, player: player) {
                return winningCells
            }
        }
        
        return nil
    }
    
    // Check a specific direction for four in a row
    private func checkDirection(row: Int, col: Int, dx: Int, dy: Int, player: Player) -> [(row: Int, col: Int)]? {
        var cells: [(row: Int, col: Int)] = [(row, col)]
        
        // Check forward direction
        var r = row + dx
        var c = col + dy
        while r >= 0 && r < GameModel.rows && c >= 0 && c < GameModel.columns {
            if case .filled(let p) = board[r][c], p == player {
                cells.append((r, c))
                r += dx
                c += dy
            } else {
                break
            }
        }
        
        // Check backward direction
        r = row - dx
        c = col - dy
        while r >= 0 && r < GameModel.rows && c >= 0 && c < GameModel.columns {
            if case .filled(let p) = board[r][c], p == player {
                cells.append((r, c))
                r -= dx
                c -= dy
            } else {
                break
            }
        }
        
        // Check if we have four or more in a row
        if cells.count >= 4 {
            return cells
        }
        
        return nil
    }
    
    // Reset the game
    func resetGame() {
        board = Array(repeating: Array(repeating: .empty, count: GameModel.columns), count: GameModel.rows)
        currentPlayer = .player1
        gameState = .playing
        moveHistory.removeAll()
    }
}
