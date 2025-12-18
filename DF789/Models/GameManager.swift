//
//  GameManager.swift
//  DF789
//

import Foundation
import SwiftUI
import Combine

class GameManager: ObservableObject {
    static let shared = GameManager()
    
    @Published var appState: AppState {
        didSet {
            saveState()
        }
    }
    
    private let stateKey = "orbitOfChanceAppState"
    
    private init() {
        if let data = UserDefaults.standard.data(forKey: stateKey),
           let state = try? JSONDecoder().decode(AppState.self, from: data) {
            self.appState = state
        } else {
            self.appState = AppState()
            // Initialize first levels as unlocked for all games
            for gameType in GameType.allCases {
                for difficulty in Difficulty.allCases {
                    appState.unlockLevel(gameType: gameType, difficulty: difficulty, level: 1)
                }
            }
        }
    }
    
    private func saveState() {
        if let data = try? JSONEncoder().encode(appState) {
            UserDefaults.standard.set(data, forKey: stateKey)
        }
    }
    
    func completeOnboarding() {
        appState.hasCompletedOnboarding = true
    }
    
    func resetProgress() {
        UserDefaults.standard.removeObject(forKey: stateKey)
        appState = AppState()
        // Re-initialize first levels
        for gameType in GameType.allCases {
            for difficulty in Difficulty.allCases {
                appState.unlockLevel(gameType: gameType, difficulty: difficulty, level: 1)
            }
        }
    }
    
    func completeLevel(gameType: GameType, difficulty: Difficulty, level: Int, score: Int) {
        appState.completeLevel(gameType: gameType, difficulty: difficulty, level: level, score: score)
        appState.lastPlayedGame = gameType
    }
    
    func getCompletedLevelsCount(for gameType: GameType) -> Int {
        appState.levelProgress.values.filter { $0.gameType == gameType && $0.isCompleted }.count
    }
    
    func getTotalLevelsCount(for gameType: GameType) -> Int {
        Difficulty.allCases.reduce(0) { $0 + $1.levelsCount }
    }
    
    func getProgressPercentage(for gameType: GameType) -> Double {
        let completed = Double(getCompletedLevelsCount(for: gameType))
        let total = Double(getTotalLevelsCount(for: gameType))
        return total > 0 ? completed / total : 0
    }
}

