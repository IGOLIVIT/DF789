//
//  OnboardingView.swift
//  DF789
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var gameManager: GameManager
    @State private var currentPage = 0
    @State private var isAnimating = false
    
    let onComplete: () -> Void
    
    var body: some View {
        ZStack {
            AnimatedBackgroundView()
            
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    OnboardingPage1()
                        .tag(0)
                    
                    OnboardingPage2()
                        .tag(1)
                    
                    OnboardingPage3()
                        .tag(2)
                    
                    OnboardingPage4()
                        .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Page indicators
                HStack(spacing: 10) {
                    ForEach(0..<4, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color.electricCyan : Color.softSilver.opacity(0.4))
                            .frame(width: currentPage == index ? 12 : 8, height: currentPage == index ? 12 : 8)
                            .animation(.easeInOut(duration: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 30)
                
                // Buttons
                VStack(spacing: 12) {
                    if currentPage < 3 {
                        PrimaryButton(title: "Continue") {
                            withAnimation {
                                currentPage += 1
                            }
                        }
                        
                        Button {
                            completeOnboarding()
                        } label: {
                            Text("Skip")
                                .font(.system(size: 16))
                                .foregroundColor(.softSilver)
                        }
                        .padding(.top, 8)
                    } else {
                        PrimaryButton(title: "Begin Journey") {
                            completeOnboarding()
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
    
    private func completeOnboarding() {
        gameManager.completeOnboarding()
        onComplete()
    }
}

// MARK: - Onboarding Page 1

struct OnboardingPage1: View {
    @State private var arcOffset: CGFloat = -50
    @State private var ballPosition: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated trajectory visualization
            ZStack {
                // Arc path
                ArcPath()
                    .stroke(Color.electricCyan.opacity(0.6), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [8, 8]))
                    .frame(width: 200, height: 120)
                
                // Moving ball
                Circle()
                    .fill(Color.electricCyan)
                    .frame(width: 24, height: 24)
                    .shadow(color: .electricCyan.opacity(0.5), radius: 10)
                    .offset(x: ballPosition, y: arcOffset)
                    .onAppear {
                        withAnimation(
                            .easeInOut(duration: 2)
                            .repeatForever(autoreverses: true)
                        ) {
                            ballPosition = 80
                            arcOffset = 30
                        }
                    }
            }
            .frame(height: 200)
            
            VStack(spacing: 16) {
                Text("Master the Arc")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Predict trajectories and control motion through intuitive gestures")
                    .font(.system(size: 16))
                    .foregroundColor(.softSilver)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            Spacer()
        }
    }
}

struct ArcPath: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height),
            control: CGPoint(x: rect.width / 2, y: -rect.height * 0.5)
        )
        return path
    }
}

// MARK: - Onboarding Page 2

struct OnboardingPage2: View {
    @State private var leftWeight: CGFloat = 0
    @State private var rightWeight: CGFloat = 0
    @State private var rotation: Double = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Balance visualization
            ZStack {
                // Pivot point
                Triangle()
                    .fill(Color.electricCyan.opacity(0.5))
                    .frame(width: 30, height: 25)
                    .offset(y: 50)
                
                // Balance beam
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.electricCyan)
                    .frame(width: 200, height: 8)
                    .rotationEffect(.degrees(rotation))
                    .onAppear {
                        withAnimation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                        ) {
                            rotation = 10
                        }
                    }
                
                // Left weight
                Circle()
                    .fill(Color.softSilver)
                    .frame(width: 30, height: 30)
                    .offset(x: -80, y: leftWeight - 15)
                    .onAppear {
                        withAnimation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                        ) {
                            leftWeight = 20
                        }
                    }
                
                // Right weight
                Circle()
                    .fill(Color.electricCyan)
                    .frame(width: 30, height: 30)
                    .offset(x: 80, y: rightWeight - 15)
                    .onAppear {
                        withAnimation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                        ) {
                            rightWeight = -20
                        }
                    }
            }
            .frame(height: 200)
            
            VStack(spacing: 16) {
                Text("Find Balance")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Time your actions perfectly to maintain harmony and flow")
                    .font(.system(size: 16))
                    .foregroundColor(.softSilver)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            Spacer()
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: 0, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Onboarding Page 3

struct OnboardingPage3: View {
    @State private var activePath = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Branching paths visualization
            ZStack {
                // Center node
                Circle()
                    .fill(Color.electricCyan)
                    .frame(width: 40, height: 40)
                    .shadow(color: .electricCyan.opacity(0.5), radius: 15)
                
                // Branching lines
                ForEach(0..<3, id: \.self) { index in
                    BranchingLine(isActive: activePath == index)
                        .rotationEffect(.degrees(Double(index - 1) * 45))
                }
            }
            .frame(height: 200)
            .onAppear {
                Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    withAnimation(.easeInOut(duration: 0.5)) {
                        activePath = (activePath + 1) % 3
                    }
                }
            }
            
            VStack(spacing: 16) {
                Text("Choose Your Path")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Every decision branches into new possibilities and outcomes")
                    .font(.system(size: 16))
                    .foregroundColor(.softSilver)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            Spacer()
        }
    }
}

struct BranchingLine: View {
    let isActive: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 3)
                .fill(isActive ? Color.electricCyan : Color.softSilver.opacity(0.4))
                .frame(width: 4, height: 80)
            
            Circle()
                .fill(isActive ? Color.electricCyan : Color.softSilver.opacity(0.4))
                .frame(width: 20, height: 20)
        }
        .offset(y: -70)
    }
}

// MARK: - Onboarding Page 4

struct OnboardingPage4: View {
    @State private var orbitsVisible = false
    @State private var centralPulse: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Orbital visualization
            ZStack {
                // Outer orbit
                Circle()
                    .stroke(Color.softSilver.opacity(0.3), lineWidth: 2)
                    .frame(width: 180, height: 180)
                    .scaleEffect(orbitsVisible ? 1 : 0.5)
                    .opacity(orbitsVisible ? 1 : 0)
                
                // Middle orbit
                Circle()
                    .stroke(Color.electricCyan.opacity(0.5), lineWidth: 2)
                    .frame(width: 120, height: 120)
                    .scaleEffect(orbitsVisible ? 1 : 0.5)
                    .opacity(orbitsVisible ? 1 : 0)
                
                // Inner orbit
                Circle()
                    .stroke(Color.electricCyan, lineWidth: 2)
                    .frame(width: 60, height: 60)
                    .scaleEffect(orbitsVisible ? 1 : 0.5)
                    .opacity(orbitsVisible ? 1 : 0)
                
                // Central core
                Circle()
                    .fill(Color.electricCyan)
                    .frame(width: 30, height: 30)
                    .scaleEffect(centralPulse)
                    .shadow(color: .electricCyan.opacity(0.6), radius: 20)
                
                // Orbiting elements
                OrbitingDot(orbitRadius: 60, duration: 3, delay: 0)
                OrbitingDot(orbitRadius: 90, duration: 4, delay: 0.5)
                OrbitingDot(orbitRadius: 60, duration: 5, delay: 1)
            }
            .frame(height: 200)
            .onAppear {
                withAnimation(.easeOut(duration: 1)) {
                    orbitsVisible = true
                }
                withAnimation(
                    .easeInOut(duration: 1)
                    .repeatForever(autoreverses: true)
                ) {
                    centralPulse = 1.2
                }
            }
            
            VStack(spacing: 16) {
                Text("Begin Your Journey")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Three unique experiences await. Master each one and unlock your potential")
                    .font(.system(size: 16))
                    .foregroundColor(.softSilver)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            Spacer()
        }
    }
}

struct OrbitingDot: View {
    let orbitRadius: CGFloat
    let duration: Double
    let delay: Double
    
    @State private var rotation: Double = 0
    
    var body: some View {
        Circle()
            .fill(Color.electricCyan)
            .frame(width: 12, height: 12)
            .offset(y: -orbitRadius)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                withAnimation(
                    .linear(duration: duration)
                    .repeatForever(autoreverses: false)
                    .delay(delay)
                ) {
                    rotation = 360
                }
            }
    }
}

