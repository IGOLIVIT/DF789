//
//  GameModels.swift
//  DF789
//

import Foundation

// MARK: - Difficulty

enum Difficulty: String, Codable, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var multiplier: Double {
        switch self {
        case .easy: return 1.0
        case .medium: return 1.5
        case .hard: return 2.0
        }
    }
    
    var levelsCount: Int {
        switch self {
        case .easy: return 10
        case .medium: return 15
        case .hard: return 20
        }
    }
}

// MARK: - Game Type

enum GameType: String, Codable, CaseIterable, Identifiable {
    case trajectoryPrediction = "trajectory"
    case balanceTiming = "balance"
    case pathSelection = "path"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .trajectoryPrediction: return "Arc Navigator"
        case .balanceTiming: return "Flow Keeper"
        case .pathSelection: return "Branch Walker"
        }
    }
    
    var description: String {
        switch self {
        case .trajectoryPrediction: return "Master the arc of motion"
        case .balanceTiming: return "Find harmony in movement"
        case .pathSelection: return "Choose your destiny wisely"
        }
    }
    
    var iconName: String {
        switch self {
        case .trajectoryPrediction: return "arrow.up.right"
        case .balanceTiming: return "scale.3d"
        case .pathSelection: return "arrow.triangle.branch"
        }
    }
}

// MARK: - Level Progress

struct LevelProgress: Codable, Identifiable {
    var id: String { "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)" }
    let gameType: GameType
    let difficulty: Difficulty
    let level: Int
    var isUnlocked: Bool
    var isCompleted: Bool
    var bestScore: Int
    var attempts: Int
    var energyEarned: Int
}

// MARK: - Game Statistics

struct GameStatistics: Codable {
    var totalGamesPlayed: Int = 0
    var totalEnergyPoints: Int = 0
    var totalFlowShards: Int = 0
    var trajectoryMarks: Int = 0
    var harmonyLevels: Int = 0
    var gamesCompleted: [GameType: Int] = [:]
    var bestScores: [String: Int] = [:]
    var totalPlayTime: TimeInterval = 0
    
    mutating func addGamePlayed(type: GameType, score: Int, levelId: String) {
        totalGamesPlayed += 1
        gamesCompleted[type, default: 0] += 1
        
        if let current = bestScores[levelId] {
            bestScores[levelId] = max(current, score)
        } else {
            bestScores[levelId] = score
        }
    }
    
    mutating func addRewards(energy: Int, shards: Int, marks: Int, harmony: Int) {
        totalEnergyPoints += energy
        totalFlowShards += shards
        trajectoryMarks += marks
        harmonyLevels += harmony
    }
}

// MARK: - App State

struct AppState: Codable {
    var hasCompletedOnboarding: Bool = false
    var levelProgress: [String: LevelProgress] = [:]
    var statistics: GameStatistics = GameStatistics()
    var lastPlayedGame: GameType?
    
    mutating func unlockLevel(gameType: GameType, difficulty: Difficulty, level: Int) {
        let id = "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)"
        if levelProgress[id] == nil {
            levelProgress[id] = LevelProgress(
                gameType: gameType,
                difficulty: difficulty,
                level: level,
                isUnlocked: true,
                isCompleted: false,
                bestScore: 0,
                attempts: 0,
                energyEarned: 0
            )
        } else {
            levelProgress[id]?.isUnlocked = true
        }
    }
    
    mutating func completeLevel(gameType: GameType, difficulty: Difficulty, level: Int, score: Int) {
        let id = "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)"
        
        if levelProgress[id] == nil {
            levelProgress[id] = LevelProgress(
                gameType: gameType,
                difficulty: difficulty,
                level: level,
                isUnlocked: true,
                isCompleted: true,
                bestScore: score,
                attempts: 1,
                energyEarned: Int(Double(score) * difficulty.multiplier)
            )
        } else {
            levelProgress[id]?.isCompleted = true
            levelProgress[id]?.attempts += 1
            if score > (levelProgress[id]?.bestScore ?? 0) {
                levelProgress[id]?.bestScore = score
            }
        }
        
        // Unlock next level
        let nextLevel = level + 1
        if nextLevel <= difficulty.levelsCount {
            unlockLevel(gameType: gameType, difficulty: difficulty, level: nextLevel)
        }
        
        // Update statistics
        let energyEarned = Int(Double(score) * difficulty.multiplier)
        statistics.addGamePlayed(type: gameType, score: score, levelId: id)
        statistics.addRewards(
            energy: energyEarned,
            shards: score / 10,
            marks: gameType == .trajectoryPrediction ? score / 5 : 0,
            harmony: gameType == .balanceTiming ? score / 5 : 0
        )
    }
    
    func isLevelUnlocked(gameType: GameType, difficulty: Difficulty, level: Int) -> Bool {
        if level == 1 { return true }
        let id = "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)"
        return levelProgress[id]?.isUnlocked ?? false
    }
    
    func isLevelCompleted(gameType: GameType, difficulty: Difficulty, level: Int) -> Bool {
        let id = "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)"
        return levelProgress[id]?.isCompleted ?? false
    }
    
    func getBestScore(gameType: GameType, difficulty: Difficulty, level: Int) -> Int {
        let id = "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)"
        return levelProgress[id]?.bestScore ?? 0
    }
}

