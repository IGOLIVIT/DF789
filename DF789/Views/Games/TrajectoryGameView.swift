//
//  TrajectoryGameView.swift
//  DF789
//

import SwiftUI

struct TrajectoryGameView: View {
    @ObservedObject var gameManager: GameManager
    let difficulty: Difficulty
    let level: Int
    let onDismiss: () -> Void
    
    @State private var angle: Double = 45
    @State private var power: Double = 50
    @State private var isLaunched = false
    @State private var ballPosition: CGPoint = .zero
    @State private var ballVelocity: CGPoint = .zero
    @State private var showResult = false
    @State private var score: Int = 0
    @State private var targetHit = false
    @State private var attempts = 0
    @State private var maxAttempts: Int = 3
    @State private var targetPosition: CGPoint = .zero
    @State private var launchPosition: CGPoint = .zero
    @State private var trailPositions: [CGPoint] = []
    
    private let gravity: CGFloat = 0.3
    private let targetRadius: CGFloat = 35
    private let ballRadius: CGFloat = 15
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AppBackground()
                
                // Game area
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button {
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
                        
                        Text("Tries: \(maxAttempts - attempts)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.electricCyan)
                            .frame(width: 80)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    
                    // Game canvas
                    ZStack {
                        // Trail
                        ForEach(trailPositions.indices, id: \.self) { index in
                            Circle()
                                .fill(Color.electricCyan.opacity(Double(index) / Double(trailPositions.count) * 0.5))
                                .frame(width: 8, height: 8)
                                .position(trailPositions[index])
                        }
                        
                        // Target
                        ZStack {
                            Circle()
                                .fill(Color.electricCyan.opacity(0.2))
                                .frame(width: targetRadius * 2.5, height: targetRadius * 2.5)
                            
                            Circle()
                                .fill(Color.electricCyan.opacity(0.4))
                                .frame(width: targetRadius * 1.5, height: targetRadius * 1.5)
                            
                            Circle()
                                .fill(Color.electricCyan)
                                .frame(width: targetRadius, height: targetRadius)
                        }
                        .position(targetPosition)
                        
                        // Launcher
                        ZStack {
                            // Base
                            Circle()
                                .fill(Color.softSilver.opacity(0.5))
                                .frame(width: 50, height: 50)
                            
                            // Direction indicator
                            if !isLaunched {
                                Rectangle()
                                    .fill(Color.electricCyan)
                                    .frame(width: 4, height: CGFloat(power) * 0.8 + 30)
                                    .offset(y: -(CGFloat(power) * 0.4 + 15))
                                    .rotationEffect(.degrees(-angle + 90))
                                
                                // Power indicator arrow
                                Image(systemName: "arrowtriangle.up.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(.electricCyan)
                                    .offset(y: -(CGFloat(power) * 0.8 + 40))
                                    .rotationEffect(.degrees(-angle + 90))
                            }
                        }
                        .position(launchPosition)
                        
                        // Ball
                        if isLaunched {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [.white, .electricCyan],
                                        center: .topLeading,
                                        startRadius: 0,
                                        endRadius: ballRadius
                                    )
                                )
                                .frame(width: ballRadius * 2, height: ballRadius * 2)
                                .shadow(color: .electricCyan.opacity(0.6), radius: 10)
                                .position(ballPosition)
                        }
                        
                        // Obstacles (based on difficulty)
                        ForEach(obstacles.indices, id: \.self) { index in
                            ObstacleView(obstacle: obstacles[index])
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.deepNavyDark.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .onAppear {
                        setupLevel(in: geometry.size)
                    }
                    
                    // Controls
                    VStack(spacing: 16) {
                        // Angle control
                        VStack(spacing: 8) {
                            HStack {
                                Text("Angle")
                                    .font(.system(size: 14))
                                    .foregroundColor(.softSilver)
                                Spacer()
                                Text("\(Int(angle))°")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.electricCyan)
                            }
                            
                            Slider(value: $angle, in: 10...80)
                                .accentColor(.electricCyan)
                                .disabled(isLaunched)
                        }
                        
                        // Power control
                        VStack(spacing: 8) {
                            HStack {
                                Text("Power")
                                    .font(.system(size: 14))
                                    .foregroundColor(.softSilver)
                                Spacer()
                                Text("\(Int(power))%")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.electricCyan)
                            }
                            
                            Slider(value: $power, in: 20...100)
                                .accentColor(.electricCyan)
                                .disabled(isLaunched)
                        }
                        
                        // Launch button
                        PrimaryButton(title: isLaunched ? "Reset" : "Launch", isEnabled: !showResult) {
                            if isLaunched {
                                resetBall()
                            } else {
                                launchBall()
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
                
                // Result overlay
                if showResult {
                    ResultOverlay(
                        success: targetHit,
                        score: score,
                        onRetry: {
                            showResult = false
                            resetLevel()
                        },
                        onNext: {
                            onDismiss()
                        }
                    )
                }
            }
        }
    }
    
    private var obstacles: [Obstacle] {
        var obs: [Obstacle] = []
        
        // Obstacle count scales with level
        let baseCount: Int
        let levelBonus: Int
        
        switch difficulty {
        case .easy:
            baseCount = 0
            levelBonus = level / 4  // 0-2 obstacles over 10 levels
        case .medium:
            baseCount = 1
            levelBonus = level / 5  // 1-4 obstacles over 15 levels
        case .hard:
            baseCount = 2
            levelBonus = level / 5  // 2-6 obstacles over 20 levels
        }
        
        for i in 0..<min(baseCount + levelBonus, 6) {
            let x = CGFloat.random(in: 120...280)
            let y = CGFloat.random(in: 200...400)
            let size = CGFloat.random(in: 30...50)
            obs.append(Obstacle(position: CGPoint(x: x, y: y), size: size, type: i % 2 == 0 ? .rectangle : .circle))
        }
        return obs
    }
    
    private func setupLevel(in size: CGSize) {
        let gameWidth = size.width - 32
        let gameHeight = size.height - 250
        
        launchPosition = CGPoint(x: 50, y: gameHeight - 50)
        ballPosition = launchPosition
        
        // Level progression factor (0.0 to 1.0 based on level within difficulty)
        let maxLevels = CGFloat(difficulty.levelsCount)
        let levelFactor = CGFloat(level - 1) / max(maxLevels - 1, 1)
        
        // Target position based on difficulty and level progression
        let targetX: CGFloat
        let targetY: CGFloat
        
        switch difficulty {
        case .easy:
            // Easy: target moves horizontally, stays at mid height
            targetX = gameWidth * (0.5 + levelFactor * 0.35)
            targetY = gameHeight * (0.5 - levelFactor * 0.1)
        case .medium:
            // Medium: target moves further and higher
            targetX = gameWidth * (0.55 + levelFactor * 0.35)
            targetY = gameHeight * (0.45 - levelFactor * 0.25)
        case .hard:
            // Hard: target at challenging positions
            targetX = gameWidth * (0.6 + levelFactor * 0.3)
            targetY = gameHeight * (0.35 - levelFactor * 0.2)
        }
        
        targetPosition = CGPoint(
            x: min(max(targetX, 100), gameWidth - 50),
            y: min(max(targetY, 80), gameHeight - 80)
        )
        
        // More attempts for beginners, fewer as difficulty increases
        switch difficulty {
        case .easy:
            maxAttempts = max(3, 6 - level / 3)
        case .medium:
            maxAttempts = max(2, 4 - level / 5)
        case .hard:
            maxAttempts = max(2, 3 - level / 7)
        }
    }
    
    private func launchBall() {
        isLaunched = true
        trailPositions = []
        
        let radians = angle * .pi / 180
        let launchPower = power * 0.15
        
        ballVelocity = CGPoint(
            x: cos(radians) * launchPower,
            y: -sin(radians) * launchPower
        )
        
        animateBall()
    }
    
    private func animateBall() {
        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { timer in
            // Add to trail
            if trailPositions.count > 30 {
                trailPositions.removeFirst()
            }
            trailPositions.append(ballPosition)
            
            // Update position
            ballPosition.x += ballVelocity.x
            ballPosition.y += ballVelocity.y
            
            // Apply gravity
            ballVelocity.y += gravity
            
            // Check target collision
            let distance = hypot(ballPosition.x - targetPosition.x, ballPosition.y - targetPosition.y)
            if distance < targetRadius + ballRadius {
                timer.invalidate()
                targetHit = true
                calculateScore()
                return
            }
            
            // Check bounds
            if ballPosition.y > UIScreen.main.bounds.height - 250 ||
               ballPosition.x < 0 ||
               ballPosition.x > UIScreen.main.bounds.width {
                timer.invalidate()
                attempts += 1
                
                if attempts >= maxAttempts {
                    targetHit = false
                    showResult = true
                } else {
                    resetBall()
                }
            }
        }
    }
    
    private func calculateScore() {
        let distance = hypot(ballPosition.x - targetPosition.x, ballPosition.y - targetPosition.y)
        let accuracyBonus = max(0, Int((targetRadius - distance) * 3))
        let attemptBonus = (maxAttempts - attempts) * 20
        let difficultyBonus = Int(difficulty.multiplier * 50)
        
        score = 100 + accuracyBonus + attemptBonus + difficultyBonus
        
        gameManager.completeLevel(
            gameType: .trajectoryPrediction,
            difficulty: difficulty,
            level: level,
            score: score
        )
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            showResult = true
        }
    }
    
    private func resetBall() {
        isLaunched = false
        ballPosition = launchPosition
        ballVelocity = .zero
        trailPositions = []
    }
    
    private func resetLevel() {
        resetBall()
        attempts = 0
        score = 0
        targetHit = false
    }
}

// MARK: - Obstacle

struct Obstacle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let type: ObstacleType
    
    enum ObstacleType {
        case rectangle, circle
    }
}

struct ObstacleView: View {
    let obstacle: Obstacle
    
    var body: some View {
        Group {
            switch obstacle.type {
            case .rectangle:
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.softSilver.opacity(0.4))
                    .frame(width: obstacle.size * 1.5, height: obstacle.size)
            case .circle:
                Circle()
                    .fill(Color.softSilver.opacity(0.4))
                    .frame(width: obstacle.size, height: obstacle.size)
            }
        }
        .position(obstacle.position)
    }
}

// MARK: - Result Overlay

struct ResultOverlay: View {
    let success: Bool
    let score: Int
    let onRetry: () -> Void
    let onNext: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Icon
                ZStack {
                    Circle()
                        .fill(success ? Color.electricCyan.opacity(0.2) : Color.softSilver.opacity(0.2))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: success ? "checkmark" : "xmark")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(success ? .electricCyan : .softSilver)
                }
                
                // Title
                Text(success ? "Level Complete!" : "Try Again")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                // Score
                if success {
                    VStack(spacing: 8) {
                        Text("Score")
                            .font(.system(size: 14))
                            .foregroundColor(.softSilver)
                        
                        Text("\(score)")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.electricCyan)
                        
                        // Rewards
                        HStack(spacing: 24) {
                            HStack(spacing: 6) {
                                Image(systemName: "bolt.fill")
                                    .foregroundColor(.electricCyan)
                                Text("+\(score)")
                                    .foregroundColor(.white)
                            }
                            
                            HStack(spacing: 6) {
                                Image(systemName: "diamond.fill")
                                    .foregroundColor(.electricCyan)
                                Text("+\(score / 10)")
                                    .foregroundColor(.white)
                            }
                        }
                        .font(.system(size: 16, weight: .medium))
                    }
                }
                
                // Buttons
                VStack(spacing: 12) {
                    if success {
                        PrimaryButton(title: "Continue") {
                            onNext()
                        }
                    } else {
                        PrimaryButton(title: "Try Again") {
                            onRetry()
                        }
                        
                        SecondaryButton(title: "Back to Levels") {
                            onNext()
                        }
                    }
                }
                .padding(.horizontal, 40)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.deepNavy)
            )
            .padding(.horizontal, 24)
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }
}

