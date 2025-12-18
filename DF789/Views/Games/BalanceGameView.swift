//
//  BalanceGameView.swift
//  DF789
//

import SwiftUI

struct BalanceGameView: View {
    @ObservedObject var gameManager: GameManager
    let difficulty: Difficulty
    let level: Int
    let onDismiss: () -> Void
    
    @State private var beamRotation: Double = 0
    @State private var targetRotation: Double = 0
    @State private var currentWeight: CGFloat = 0
    @State private var isPlaying = false
    @State private var timeRemaining: Double = 30
    @State private var score: Int = 0
    @State private var balanceTime: Double = 0
    @State private var showResult = false
    @State private var gameTimer: Timer?
    @State private var weightTimer: Timer?
    @State private var leftWeights: [FallingWeight] = []
    @State private var rightWeights: [FallingWeight] = []
    @State private var tiltDirection: Int = 0 // -1 left, 0 center, 1 right
    
    // Level progression factor (0.0 to 1.0)
    private var levelFactor: Double {
        Double(level - 1) / max(Double(difficulty.levelsCount - 1), 1)
    }
    
    private var maxTilt: Double {
        switch difficulty {
        case .easy: return 25 + levelFactor * 10      // 25-35 over levels
        case .medium: return 30 + levelFactor * 15    // 30-45 over levels
        case .hard: return 35 + levelFactor * 15      // 35-50 over levels
        }
    }
    
    private var weightFrequency: Double {
        // Weights spawn faster as levels progress
        switch difficulty {
        case .easy: return max(0.8, 2.5 - levelFactor * 1.5)      // 2.5s -> 1.0s
        case .medium: return max(0.6, 2.0 - levelFactor * 1.2)    // 2.0s -> 0.8s
        case .hard: return max(0.4, 1.5 - levelFactor * 1.0)      // 1.5s -> 0.5s
        }
    }
    
    private var requiredBalanceTime: Double {
        // Required balance time increases with levels
        switch difficulty {
        case .easy: return 10 + levelFactor * 10      // 10-20 seconds
        case .medium: return 12 + levelFactor * 13    // 12-25 seconds
        case .hard: return 15 + levelFactor * 15      // 15-30 seconds
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AppBackground()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button {
                            stopGame()
                            onDismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.softSilver)
                                .frame(width: 44, height: 44)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 2) {
                            Text("Level \(level)")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                            Text(difficulty.rawValue)
                                .font(.system(size: 12))
                                .foregroundColor(.softSilver)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(String(format: "%.0f", timeRemaining))
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.electricCyan)
                            Text("seconds")
                                .font(.system(size: 10))
                                .foregroundColor(.softSilver)
                        }
                        .frame(width: 60)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    
                    // Balance progress
                    VStack(spacing: 8) {
                        HStack {
                            Text("Harmony")
                                .font(.system(size: 14))
                                .foregroundColor(.softSilver)
                            Spacer()
                            Text("\(Int(balanceTime))/\(Int(requiredBalanceTime))s")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.electricCyan)
                        }
                        
                        GeometryReader { barGeometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.softSilver.opacity(0.3))
                                
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.electricCyan)
                                    .frame(width: barGeometry.size.width * min(balanceTime / requiredBalanceTime, 1))
                            }
                        }
                        .frame(height: 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    
                    Spacer()
                    
                    // Game area
                    ZStack {
                        // Balance indicator
                        BalanceIndicator(rotation: beamRotation, maxTilt: maxTilt)
                            .frame(height: 60)
                            .padding(.top, -100)
                        
                        // Main balance beam setup
                        VStack(spacing: 0) {
                            // Beam with weights
                            ZStack {
                                // Left side weights
                                HStack(spacing: 4) {
                                    ForEach(leftWeights) { weight in
                                        WeightBubble(weight: weight)
                                    }
                                }
                                .offset(x: -80, y: -30)
                                
                                // Right side weights
                                HStack(spacing: 4) {
                                    ForEach(rightWeights) { weight in
                                        WeightBubble(weight: weight)
                                    }
                                }
                                .offset(x: 80, y: -30)
                                
                                // The beam
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.electricCyan, Color.electricCyan.opacity(0.7)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .frame(width: 280, height: 12)
                                
                                // Left platform
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.softSilver)
                                    .frame(width: 60, height: 8)
                                    .offset(x: -100, y: -10)
                                
                                // Right platform
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.softSilver)
                                    .frame(width: 60, height: 8)
                                    .offset(x: 100, y: -10)
                            }
                            .rotationEffect(.degrees(beamRotation))
                            
                            // Pivot
                            Triangle()
                                .fill(Color.softSilver.opacity(0.8))
                                .frame(width: 40, height: 35)
                                .offset(y: -6)
                            
                            // Base
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.deepNavyDark)
                                .frame(width: 120, height: 16)
                        }
                    }
                    .frame(height: 250)
                    
                    Spacer()
                    
                    // Control buttons
                    if isPlaying {
                        HStack(spacing: 20) {
                            // Left button
                            Button {
                                adjustBalance(direction: -1)
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(tiltDirection == -1 ? Color.electricCyan : Color.electricCyan.opacity(0.3))
                                        .frame(width: 80, height: 80)
                                    
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 30, weight: .bold))
                                        .foregroundColor(tiltDirection == -1 ? .deepNavy : .electricCyan)
                                }
                            }
                            
                            // Center/Balance button
                            Button {
                                adjustBalance(direction: 0)
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(tiltDirection == 0 ? Color.electricCyan : Color.electricCyan.opacity(0.3))
                                        .frame(width: 80, height: 80)
                                    
                                    Image(systemName: "equal")
                                        .font(.system(size: 30, weight: .bold))
                                        .foregroundColor(tiltDirection == 0 ? .deepNavy : .electricCyan)
                                }
                            }
                            
                            // Right button
                            Button {
                                adjustBalance(direction: 1)
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(tiltDirection == 1 ? Color.electricCyan : Color.electricCyan.opacity(0.3))
                                        .frame(width: 80, height: 80)
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 30, weight: .bold))
                                        .foregroundColor(tiltDirection == 1 ? .deepNavy : .electricCyan)
                                }
                            }
                        }
                        .padding(.bottom, 20)
                    } else {
                        PrimaryButton(title: "Start Balancing") {
                            startGame()
                        }
                        .padding(.horizontal, 40)
                        .padding(.bottom, 30)
                    }
                    
                    Spacer(minLength: 30)
                }
                
                // Result overlay
                if showResult {
                    ResultOverlay(
                        success: balanceTime >= requiredBalanceTime,
                        score: score,
                        onRetry: {
                            showResult = false
                            resetGame()
                        },
                        onNext: {
                            onDismiss()
                        }
                    )
                }
            }
        }
    }
    
    private func startGame() {
        isPlaying = true
        timeRemaining = 30
        balanceTime = 0
        score = 0
        leftWeights = []
        rightWeights = []
        beamRotation = 0
        
        // Game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            updateGame()
        }
        
        // Weight spawner
        weightTimer = Timer.scheduledTimer(withTimeInterval: max(0.5, weightFrequency), repeats: true) { _ in
            spawnWeight()
        }
    }
    
    private func stopGame() {
        gameTimer?.invalidate()
        weightTimer?.invalidate()
        gameTimer = nil
        weightTimer = nil
        isPlaying = false
    }
    
    private func updateGame() {
        // Update time
        timeRemaining -= 0.05
        
        if timeRemaining <= 0 {
            endGame()
            return
        }
        
        // Calculate beam physics
        let leftTotal = leftWeights.reduce(0) { $0 + $1.value }
        let rightTotal = rightWeights.reduce(0) { $0 + $1.value }
        let diff = CGFloat(rightTotal - leftTotal)
        
        // Apply player's tilt adjustment
        let playerAdjustment = Double(tiltDirection) * 2.0
        
        // Natural tilt based on weights
        let targetTilt = Double(diff) * 2.0 + playerAdjustment
        
        // Smooth transition
        withAnimation(.easeOut(duration: 0.1)) {
            beamRotation = max(-maxTilt, min(maxTilt, beamRotation + (targetTilt - beamRotation) * 0.1))
        }
        
        // Check if balanced (within threshold)
        if abs(beamRotation) < 5 {
            balanceTime += 0.05
            
            if balanceTime >= requiredBalanceTime {
                endGame()
            }
        }
        
        // Check for game over (too tilted)
        if abs(beamRotation) >= maxTilt {
            endGame()
        }
    }
    
    private func spawnWeight() {
        let value = Int.random(in: 1...3)
        let weight = FallingWeight(value: value)
        
        if Bool.random() {
            leftWeights.append(weight)
            if leftWeights.count > 5 {
                leftWeights.removeFirst()
            }
        } else {
            rightWeights.append(weight)
            if rightWeights.count > 5 {
                rightWeights.removeFirst()
            }
        }
    }
    
    private func adjustBalance(direction: Int) {
        tiltDirection = direction
    }
    
    private func endGame() {
        stopGame()
        
        let success = balanceTime >= requiredBalanceTime
        
        if success {
            let timeBonus = Int(timeRemaining * 3)
            let difficultyBonus = Int(difficulty.multiplier * 50)
            score = 100 + timeBonus + difficultyBonus + Int(balanceTime * 2)
            
            gameManager.completeLevel(
                gameType: .balanceTiming,
                difficulty: difficulty,
                level: level,
                score: score
            )
        }
        
        showResult = true
    }
    
    private func resetGame() {
        timeRemaining = 30
        balanceTime = 0
        beamRotation = 0
        leftWeights = []
        rightWeights = []
        tiltDirection = 0
    }
}

// MARK: - Supporting Views

struct FallingWeight: Identifiable {
    let id = UUID()
    let value: Int
}

struct WeightBubble: View {
    let weight: FallingWeight
    
    var body: some View {
        Circle()
            .fill(Color.electricCyan.opacity(0.6 + Double(weight.value) * 0.1))
            .frame(width: CGFloat(15 + weight.value * 5), height: CGFloat(15 + weight.value * 5))
            .overlay(
                Text("\(weight.value)")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.deepNavy)
            )
    }
}

struct BalanceIndicator: View {
    let rotation: Double
    let maxTilt: Double
    
    private var normalizedRotation: Double {
        rotation / maxTilt
    }
    
    private var indicatorColor: Color {
        let absRotation = abs(normalizedRotation)
        if absRotation < 0.3 {
            return .electricCyan
        } else if absRotation < 0.7 {
            return .orange
        } else {
            return .red
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // Tilt meter
            GeometryReader { geometry in
                ZStack {
                    // Background track
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.softSilver.opacity(0.2))
                        .frame(height: 8)
                    
                    // Center marker
                    Rectangle()
                        .fill(Color.electricCyan)
                        .frame(width: 4, height: 16)
                    
                    // Indicator
                    Circle()
                        .fill(indicatorColor)
                        .frame(width: 20, height: 20)
                        .shadow(color: indicatorColor.opacity(0.5), radius: 8)
                        .offset(x: geometry.size.width * 0.4 * normalizedRotation)
                }
            }
            .frame(height: 20)
            .padding(.horizontal, 40)
            
            // Labels
            HStack {
                Text("L")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.softSilver)
                
                Spacer()
                
                Text("BALANCED")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(abs(normalizedRotation) < 0.2 ? .electricCyan : .softSilver)
                
                Spacer()
                
                Text("R")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.softSilver)
            }
            .padding(.horizontal, 50)
        }
    }
}

