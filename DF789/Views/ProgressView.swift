//
//  ProgressView.swift
//  DF789
//

import SwiftUI

struct ProgressStatsView: View {
    @ObservedObject var gameManager: GameManager
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                // Header
                Text("Progress")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 20)
                    .padding(.bottom, 24)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Total rewards section
                        VStack(spacing: 16) {
                            Text("Total Rewards")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ], spacing: 12) {
                                RewardCard(
                                    title: "Energy Points",
                                    value: gameManager.appState.statistics.totalEnergyPoints,
                                    icon: "bolt.fill",
                                    color: .electricCyan
                                )
                                
                                RewardCard(
                                    title: "Flow Shards",
                                    value: gameManager.appState.statistics.totalFlowShards,
                                    icon: "diamond.fill",
                                    color: .electricCyan
                                )
                                
                                RewardCard(
                                    title: "Trajectory Marks",
                                    value: gameManager.appState.statistics.trajectoryMarks,
                                    icon: "arrow.up.right",
                                    color: .softSilver
                                )
                                
                                RewardCard(
                                    title: "Harmony Levels",
                                    value: gameManager.appState.statistics.harmonyLevels,
                                    icon: "waveform.path",
                                    color: .softSilver
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Game statistics section
                        VStack(spacing: 16) {
                            Text("Game Statistics")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            VStack(spacing: 12) {
                                StatRow(
                                    label: "Total Games Played",
                                    value: "\(gameManager.appState.statistics.totalGamesPlayed)"
                                )
                                
                                StatRow(
                                    label: "Levels Completed",
                                    value: "\(totalCompletedLevels)"
                                )
                                
                                StatRow(
                                    label: "Total Levels",
                                    value: "\(totalLevels)"
                                )
                                
                                StatRow(
                                    label: "Completion Rate",
                                    value: String(format: "%.1f%%", completionRate)
                                )
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.deepNavyDark)
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        // Per-game progress
                        VStack(spacing: 16) {
                            Text("Game Progress")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            ForEach(GameType.allCases) { gameType in
                                GameProgressCard(
                                    gameType: gameType,
                                    completedLevels: gameManager.getCompletedLevelsCount(for: gameType),
                                    totalLevels: gameManager.getTotalLevelsCount(for: gameType),
                                    gamesPlayed: gameManager.appState.statistics.gamesCompleted[gameType] ?? 0
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.top, 8)
                }
            }
        }
    }
    
    private var totalCompletedLevels: Int {
        GameType.allCases.reduce(0) { $0 + gameManager.getCompletedLevelsCount(for: $1) }
    }
    
    private var totalLevels: Int {
        GameType.allCases.reduce(0) { $0 + gameManager.getTotalLevelsCount(for: $1) }
    }
    
    private var completionRate: Double {
        guard totalLevels > 0 else { return 0 }
        return Double(totalCompletedLevels) / Double(totalLevels) * 100
    }
}

// MARK: - Supporting Views

struct RewardCard: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text("\(value)")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.softSilver)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.deepNavyDark)
        )
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(.softSilver)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.electricCyan)
        }
    }
}

struct GameProgressCard: View {
    let gameType: GameType
    let completedLevels: Int
    let totalLevels: Int
    let gamesPlayed: Int
    
    private var progress: Double {
        guard totalLevels > 0 else { return 0 }
        return Double(completedLevels) / Double(totalLevels)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.electricCyan.opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: gameType.iconName)
                        .font(.system(size: 20))
                        .foregroundColor(.electricCyan)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(gameType.displayName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("\(gamesPlayed) games played")
                        .font(.system(size: 12))
                        .foregroundColor(.softSilver)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(completedLevels)/\(totalLevels)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.electricCyan)
                    
                    Text("levels")
                        .font(.system(size: 11))
                        .foregroundColor(.softSilver)
                }
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.softSilver.opacity(0.2))
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.electricCyan)
                        .frame(width: geometry.size.width * progress)
                }
            }
            .frame(height: 8)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.deepNavyDark)
        )
    }
}

