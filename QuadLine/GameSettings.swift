//
//  GameSettings.swift
//  QuadLine
//
//  Created by Sebastian Strus on 4/22/26.
//

import SwiftUI

// Available player colors
enum PlayerColor: String, CaseIterable, Codable {
    case red = "Red"
    case yellow = "Yellow"
    case blue = "Blue"
    case green = "Green"
    case orange = "Orange"
    case purple = "Purple"
    case pink = "Pink"
    case cyan = "Cyan"
    
    var localizedName: String {
        String(localized: String.LocalizationValue(rawValue))
    }
    
    var color: Color {
        switch self {
        case .red: return .red
        case .yellow: return .yellow
        case .blue: return .blue
        case .green: return .green
        case .orange: return .orange
        case .purple: return .purple
        case .pink: return .pink
        case .cyan: return .cyan
        }
    }
}

// Observable settings class
@Observable
class GameSettings {
    static let shared = GameSettings()
    
    var player1Color: PlayerColor {
        didSet {
            UserDefaults.standard.set(player1Color.rawValue, forKey: "player1Color")
        }
    }
    
    var player2Color: PlayerColor {
        didSet {
            UserDefaults.standard.set(player2Color.rawValue, forKey: "player2Color")
        }
    }
    
    var soundEnabled: Bool {
        didSet {
            UserDefaults.standard.set(soundEnabled, forKey: "soundEnabled")
            SoundManager.shared.setSoundEnabled(soundEnabled)
        }
    }
    
    private init() {
        // Load player 1 color
        if let savedPlayer1 = UserDefaults.standard.string(forKey: "player1Color"),
           let color = PlayerColor(rawValue: savedPlayer1) {
            self.player1Color = color
        } else {
            self.player1Color = .red
        }
        
        // Load player 2 color
        if let savedPlayer2 = UserDefaults.standard.string(forKey: "player2Color"),
           let color = PlayerColor(rawValue: savedPlayer2) {
            self.player2Color = color
        } else {
            self.player2Color = .yellow
        }
        
        // Load sound setting (default: true)
        self.soundEnabled = UserDefaults.standard.object(forKey: "soundEnabled") as? Bool ?? true
        SoundManager.shared.setSoundEnabled(soundEnabled)
    }
}
