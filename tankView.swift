//
//  SwiftUIView.swift
//  HydroNomos
//
//  Created by iOS Lab on 22/01/26.
//

import SwiftUI

struct tankView: View {
    @AppStorage("currentLevel") private var currentLevel: Double = 0.0
    @AppStorage("cisternCapacity") private var cisternCapacity: Double = 0.0
    @State private var showEmergencyMode = false
    @State private var showResetAlert = false
    @State private var pulseAnimation = false
    
    @StateObject private var tutorialManager = TutorialManager(
        steps: tankTutorialSteps,
        tutorialKey: "tank"
    )
    
    private var percentage: Double {
        guard cisternCapacity > 0 else { return 0 }
        return currentLevel / cisternCapacity
    }
    
    private var auraColor: Color {
        if percentage > 0.5 { return .clear }
        if percentage > 0.3 { return .yellow }
        return .red
    }
    
    private var shouldShowAura: Bool {
        percentage <= 0.5
    }
    
    var body: some View {
        VStack(spacing: 25) {
            Spacer()
            ZStack(alignment: .bottom) {
                if shouldShowAura {
                    RoundedRectangle(cornerRadius: 45)
                        .fill(auraColor.opacity(0.2))
                        .frame(width: 270, height: 390)
                        .blur(radius: 10)
                        .scaleEffect(pulseAnimation ? 1.05 : 1.0)
                        .opacity(pulseAnimation ? 0.4 : 0.6)
                }
                RoundedRectangle(cornerRadius: 45)
                    .fill(
                        LinearGradient(
                            colors: [Color(UIColor.secondarySystemBackground), Color(UIColor.tertiarySystemBackground)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 260, height: 380)
                    .overlay(
                        RoundedRectangle(cornerRadius: 45)
                            .stroke(
                                LinearGradient(
                                    colors: shouldShowAura ? [auraColor.opacity(0.6), auraColor.opacity(0.3)] : [Color.blue.opacity(0.15), Color.blue.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: shouldShowAura ? 3 : 2
                            )
                    )
                    .shadow(color: shouldShowAura ? auraColor.opacity(0.3) : Color.black.opacity(0.05), radius: shouldShowAura ? 12 : 8, x: 0, y: 4)
                    .captureFrame(key: "mainTank")
                VStack(spacing: 0) {
                    ForEach(0..<4) { index in
                        HStack {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 20, height: 1)
                            Spacer()
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 20, height: 1)
                        }
                        .frame(width: 240)
                        if index < 3 {
                            Spacer()
                        }
                    }
                }
                .frame(width: 240, height: 340)
                .offset(y: -20)
                RoundedRectangle(cornerRadius: 45)
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.6), Color.blue.opacity(0.8), Color.blue],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 260, height: 380 * min(max(percentage, 0), 1))
                    .overlay(
                        LinearGradient(
                            colors: [Color.white.opacity(0.3), .clear, .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: 260, height: 380 * min(max(percentage, 0), 1))
                    )
                if shouldShowAura {
                    RoundedRectangle(cornerRadius: 45)
                        .fill(
                            LinearGradient(
                                colors: [auraColor.opacity(0.2), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 260, height: 380 * min(max(percentage, 0), 1))
                        .opacity(pulseAnimation ? 0.3 : 0.5)
                }
                VStack(spacing: 6) {
                    if shouldShowAura {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.title3)
                            .foregroundColor(auraColor)
                            .scaleEffect(pulseAnimation ? 1.08 : 1.0)
                    }
                    Text("\(Int(percentage * 100))%")
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .foregroundColor(shouldShowAura ? auraColor : .primary)
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.ultraThinMaterial)
                        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(shouldShowAura ? auraColor.opacity(0.4) : Color.clear, lineWidth: 2)
                )
                .offset(y: -140)
                .background(
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: FramePreferenceKey.self,
                            value: ["percentage": geo.frame(in: .global)]
                        )
                    }
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: 45))
            .animation(.spring(response: 0.6, dampingFraction: 0.7), value: currentLevel)
            .onAppear {
                if shouldShowAura {
                    withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                        pulseAnimation = true
                    }
                }
            }
            .onChange(of: percentage) { newValue in
                if newValue <= 0.5 && !pulseAnimation {
                    withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                        pulseAnimation = true
                    }
                } else if newValue > 0.5 {
                    pulseAnimation = false
                }
            }
            if percentage <= 0.3 {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                    Text("CRITICAL - Use Water Sparingly!")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.red.opacity(0.1))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.red.opacity(0.3), lineWidth: 2)
                )
            } else if percentage <= 0.5 {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text("Low Level - Monitor Usage")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.orange.opacity(0.3), lineWidth: 2)
                )
            }
            VStack(spacing: 5) {
                Text("\(Int(currentLevel)) / \(Int(cisternCapacity)) Gallons")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Button(action: {
                    showResetAlert = true
                }) {
                    Text("Reset to Full Capacity")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.blue)
                        .captureFrame(key: "resetButton") // ← En el Text directamente
                }
            }
            
            Button(action: {
                showEmergencyMode = true
            }) {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text("Contingency Mode")
                }
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(Color.red)
                .cornerRadius(24)
                .padding(.horizontal, 30)

            }
            .padding(.bottom, 30)
            .captureFrame(key: "emergencyButton")

        }
        .preferredColorScheme(.light)
        .sheet(isPresented: $showEmergencyMode) {
            contingencyView()
        }
        .withTankTutorial(manager: tutorialManager)
        .onAppear {
            if !tutorialManager.hasSeenTutorial() {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    tutorialManager.start()
                }
            }
        }
        .alert("Confirm Tank Refill", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Confirm", role: .none) {
                withAnimation(.easeInOut(duration: 1.0)) {
                    currentLevel = cisternCapacity
                }
            }
        } message: {
            Text("Are you sure the water tank is full? This action will reset the level to \(Int(cisternCapacity)) gallons.")
        }
    }
}

#Preview {
    tankView()
}
