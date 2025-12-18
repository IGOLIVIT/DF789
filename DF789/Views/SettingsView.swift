//
//  SettingsView.swift
//  DF789
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var gameManager: GameManager
    @State private var showResetConfirmation = false
    @State private var resetComplete = false
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                // Header
                Text("Settings")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 20)
                    .padding(.bottom, 24)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Statistics overview
                        VStack(spacing: 16) {
                            Text("Quick Stats")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ], spacing: 12) {
                                MiniStatCard(
                                    value: "\(gameManager.appState.statistics.totalGamesPlayed)",
                                    label: "Played"
                                )
                                
                                MiniStatCard(
                                    value: "\(gameManager.appState.statistics.totalEnergyPoints)",
                                    label: "Energy"
                                )
                                
                                MiniStatCard(
                                    value: "\(totalCompletedLevels)",
                                    label: "Completed"
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Reset progress section
                        VStack(spacing: 16) {
                            Text("Data Management")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            VStack(spacing: 16) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Reset All Progress")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.white)
                                        
                                        Text("This will clear all saved data including scores, unlocked levels, and statistics.")
                                            .font(.system(size: 13))
                                            .foregroundColor(.softSilver)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    
                                    Spacer()
                                }
                                
                                Button {
                                    showResetConfirmation = true
                                } label: {
                                    HStack {
                                        Image(systemName: "trash")
                                            .font(.system(size: 16))
                                        Text("Reset Progress")
                                            .font(.system(size: 15, weight: .medium))
                                    }
                                    .foregroundColor(.red)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.red.opacity(0.5), lineWidth: 1)
                                    )
                                }
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.deepNavyDark)
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        // About section
                        VStack(spacing: 16) {
                            Text("About")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            VStack(spacing: 16) {
                                // App description
                                Text("A collection of elegant skill-based mini games where you master trajectories, find balance, and navigate branching paths. Train your intuition through controlled randomness and prediction.")
                                    .font(.system(size: 14))
                                    .foregroundColor(.softSilver)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                                
                                Divider()
                                    .background(Color.softSilver.opacity(0.3))
                                
                                // Games list
                                VStack(spacing: 12) {
                                    AboutGameRow(icon: "arrow.up.right", name: "Arc Navigator", description: "Master trajectory prediction")
                                    AboutGameRow(icon: "scale.3d", name: "Flow Keeper", description: "Find harmony in motion")
                                    AboutGameRow(icon: "arrow.triangle.branch", name: "Branch Walker", description: "Choose the optimal path")
                                }
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.deepNavyDark)
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.top, 8)
                }
            }
            
            // Reset confirmation overlay
            if showResetConfirmation {
                ResetConfirmationOverlay(
                    onConfirm: {
                        gameManager.resetProgress()
                        showResetConfirmation = false
                        resetComplete = true
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            resetComplete = false
                        }
                    },
                    onCancel: {
                        showResetConfirmation = false
                    }
                )
            }
            
            // Reset complete toast
            if resetComplete {
                VStack {
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.electricCyan)
                        
                        Text("Progress has been reset")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(Color.deepNavyDark)
                    )
                    .padding(.bottom, 120)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(), value: resetComplete)
            }
        }
    }
    
    private var totalCompletedLevels: Int {
        GameType.allCases.reduce(0) { $0 + gameManager.getCompletedLevelsCount(for: $1) }
    }
}

// MARK: - Supporting Views

struct MiniStatCard: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.electricCyan)
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.softSilver)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.deepNavyDark)
        )
    }
}

struct AboutGameRow: View {
    let icon: String
    let name: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.electricCyan)
                .frame(width: 28)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 12))
                    .foregroundColor(.softSilver)
            }
            
            Spacer()
        }
    }
}

struct ResetConfirmationOverlay: View {
    let onConfirm: () -> Void
    let onCancel: () -> Void
    
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    onCancel()
                }
            
            VStack(spacing: 24) {
                // Icon
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.2))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 36))
                        .foregroundColor(.red)
                }
                
                // Text
                VStack(spacing: 8) {
                    Text("Reset All Progress?")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("This action cannot be undone. All your scores, unlocked levels, and statistics will be permanently deleted.")
                        .font(.system(size: 14))
                        .foregroundColor(.softSilver)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }
                
                // Buttons
                VStack(spacing: 12) {
                    Button {
                        onConfirm()
                    } label: {
                        Text("Reset Everything")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.red)
                            )
                    }
                    
                    Button {
                        onCancel()
                    } label: {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.softSilver)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                    }
                }
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.deepNavy)
            )
            .padding(.horizontal, 32)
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

