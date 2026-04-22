//
//  SoundManager.swift
//  Connect Four
//
//  Created by Sebastian Strus on 4/22/26.
//

import AVFoundation
import SwiftUI

class SoundManager {
    static let shared = SoundManager()
    
    private var audioPlayers: [String: AVAudioPlayer] = [:]
    private var soundEnabled = true
    private var hapticsEnabled = true
    
    private init() {
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    // Play a sound effect
    func playSound(_ soundName: String) {
        guard soundEnabled else { return }
        
        // Check if we already have this player loaded
        if let player = audioPlayers[soundName] {
            player.currentTime = 0
            player.play()
            return
        }
        
        // Try to load the sound file
        guard let url = Bundle.main.url(forResource: soundName, withExtension: "mp3") ??
                        Bundle.main.url(forResource: soundName, withExtension: "wav") ??
                        Bundle.main.url(forResource: soundName, withExtension: "m4a") else {
            print("Sound file not found: \(soundName)")
            return
        }
        
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            audioPlayers[soundName] = player
            player.play()
        } catch {
            print("Failed to play sound \(soundName): \(error)")
        }
    }
    
    // Haptic feedback methods
    func lightHaptic() {
        guard hapticsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    func mediumHaptic() {
        guard hapticsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    func heavyHaptic() {
        guard hapticsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
    
    func successHaptic() {
        guard hapticsEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    func warningHaptic() {
        guard hapticsEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
    
    func selectionHaptic() {
        guard hapticsEnabled else { return }
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
    
    // Settings
    func setSoundEnabled(_ enabled: Bool) {
        soundEnabled = enabled
    }
    
    func setHapticsEnabled(_ enabled: Bool) {
        hapticsEnabled = enabled
    }
}
