//
//  HomeView.swift
//  DF789
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var selectedTab: Int
    @State private var selectedGame: GameType?
    
    var body: some View {
        ZStack {
            AnimatedBackgroundView()
            
            VStack(spacing: 0) {
                // Header with stats
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Welcome Back")
                            .font(.system(size: 14))
                            .foregroundColor(.softSilver)
                        
                        Text("Choose Your Game")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    RewardDisplay(
                        energyPoints: gameManager.appState.statistics.totalEnergyPoints,
                        flowShards: gameManager.appState.statistics.totalFlowShards
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Game cards grid
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 16)
                        ], spacing: 16) {
                            ForEach(GameType.allCases) { gameType in
                                GameCard(
                                    gameType: gameType,
                                    progress: gameManager.getProgressPercentage(for: gameType)
                                ) {
                                    selectedGame = gameType
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Quick stats section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Your Progress")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ], spacing: 12) {
                                StatsCard(
                                    title: "Games Played",
                                    value: "\(gameManager.appState.statistics.totalGamesPlayed)",
                                    icon: "gamecontroller.fill"
                                )
                                
                                StatsCard(
                                    title: "Levels Complete",
                                    value: "\(completedLevelsCount)",
                                    icon: "star.fill"
                                )
                            }
                            .padding(.horizontal, 20)
                        }
                        .padding(.top, 20)
                        
                        Spacer(minLength: 100)
                    }
                }
            }
        }
        .fullScreenCover(item: $selectedGame) { game in
            LevelSelectionView(gameManager: gameManager, gameType: game) {
                selectedGame = nil
            }
        }
    }
    
    private var completedLevelsCount: Int {
        GameType.allCases.reduce(0) { $0 + gameManager.getCompletedLevelsCount(for: $1) }
    }
}

// MARK: - Level Selection View

// Wrapper for level selection to use with fullScreenCover(item:)
struct SelectedLevelInfo: Identifiable {
    let id = UUID()
    let level: Int
    let difficulty: Difficulty
}

struct LevelSelectionView: View {
    @ObservedObject var gameManager: GameManager
    let gameType: GameType
    let onDismiss: () -> Void
    
    @State private var selectedDifficulty: Difficulty = .easy
    @State private var selectedLevelInfo: SelectedLevelInfo?
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                NavigationHeader(
                    title: gameType.displayName,
                    showBack: true,
                    backAction: onDismiss
                )
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        // Game icon
                        ZStack {
                            Circle()
                                .fill(Color.electricCyan.opacity(0.15))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: gameType.iconName)
                                .font(.system(size: 44))
                                .foregroundColor(.electricCyan)
                        }
                        .padding(.top, 20)
                        
                        // Description
                        Text(gameType.description)
                            .font(.system(size: 16))
                            .foregroundColor(.softSilver)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        
                        // Difficulty selector
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Difficulty")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            
                            DifficultySelector(selectedDifficulty: $selectedDifficulty)
                        }
                        .padding(.horizontal, 20)
                        
                        // Levels grid
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Select Level")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Text("\(completedForDifficulty)/\(selectedDifficulty.levelsCount)")
                                    .font(.system(size: 14))
                                    .foregroundColor(.softSilver)
                            }
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 5), spacing: 16) {
                                ForEach(1...selectedDifficulty.levelsCount, id: \.self) { level in
                                    LevelCell(
                                        level: level,
                                        isUnlocked: gameManager.appState.isLevelUnlocked(
                                            gameType: gameType,
                                            difficulty: selectedDifficulty,
                                            level: level
                                        ),
                                        isCompleted: gameManager.appState.isLevelCompleted(
                                            gameType: gameType,
                                            difficulty: selectedDifficulty,
                                            level: level
                                        ),
                                        bestScore: gameManager.appState.getBestScore(
                                            gameType: gameType,
                                            difficulty: selectedDifficulty,
                                            level: level
                                        )
                                    ) {
                                        selectedLevelInfo = SelectedLevelInfo(level: level, difficulty: selectedDifficulty)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 40)
                    }
                }
            }
        }
        .fullScreenCover(item: $selectedLevelInfo) { levelInfo in
            GameContainerView(
                gameManager: gameManager,
                gameType: gameType,
                difficulty: levelInfo.difficulty,
                level: levelInfo.level
            ) {
                selectedLevelInfo = nil
            }
        }
    }
    
    private var completedForDifficulty: Int {
        (1...selectedDifficulty.levelsCount).filter {
            gameManager.appState.isLevelCompleted(gameType: gameType, difficulty: selectedDifficulty, level: $0)
        }.count
    }
}

// MARK: - Game Container View

struct GameContainerView: View {
    @ObservedObject var gameManager: GameManager
    let gameType: GameType
    let difficulty: Difficulty
    let level: Int
    let onDismiss: () -> Void
    
    var body: some View {
        switch gameType {
        case .trajectoryPrediction:
            TrajectoryGameView(
                gameManager: gameManager,
                difficulty: difficulty,
                level: level,
                onDismiss: onDismiss
            )
        case .balanceTiming:
            BalanceGameView(
                gameManager: gameManager,
                difficulty: difficulty,
                level: level,
                onDismiss: onDismiss
            )
        case .pathSelection:
            PathGameView(
                gameManager: gameManager,
                difficulty: difficulty,
                level: level,
                onDismiss: onDismiss
            )
        }
    }
}

