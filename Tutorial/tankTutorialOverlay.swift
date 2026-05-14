//
//  SwiftUIView.swift
//  HydroNomos
//
//  Created by iOS Lab on 26/02/26.
//

import SwiftUI
import UIKit

// MARK: - Tank Tutorial Overlay
struct TankTutorialOverlay: View {
    let step: TutorialStep
    let highlightFrame: CGRect
    let progress: String
    let isLastStep: Bool
    let canGoBack: Bool
    let onNext: () -> Void
    let onPrevious: () -> Void
    let onSkip: () -> Void

    private var tabBarHeight: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.bottom ?? 0
    }

    private var adjustedFrame: CGRect {
        if step.targetKey == "percentage" {
            return CGRect(
                x: highlightFrame.minX,
                y: highlightFrame.minY - 140,
                width: highlightFrame.width,
                height: highlightFrame.height
            )
        }
        if step.targetKey == "resetButton" {
            return CGRect(
                x: highlightFrame.minX,
                y: highlightFrame.minY + tabBarHeight + 15,
                width: highlightFrame.width,
                height: highlightFrame.height
            )
        }
        
        if step.targetKey == "mainTank" {
            return CGRect(
                x: highlightFrame.minX,
                y: highlightFrame.minY + tabBarHeight + 10,
                width: highlightFrame.width,
                height: highlightFrame.height
            )
        }
        return CGRect(
            x: highlightFrame.minX,
            y: highlightFrame.minY + tabBarHeight,
            width: highlightFrame.width,
            height: highlightFrame.height
        )
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                SpotlightShape(rect: adjustedFrame)
                    .fill(Color.black.opacity(0.85), style: FillStyle(eoFill: true))
                    .ignoresSafeArea()
                    .allowsHitTesting(true)

                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.blue.opacity(0.8), lineWidth: 3)
                    .frame(width: adjustedFrame.width + 20, height: adjustedFrame.height + 20)
                    .position(x: adjustedFrame.midX, y: adjustedFrame.midY)
                    .shadow(color: .blue.opacity(0.5), radius: 10)
                    .allowsHitTesting(false)

                VStack(spacing: 20) {
                    HStack {
                        Text(progress)
                            .font(.caption.bold())
                            .foregroundColor(.white.opacity(0.6))
                        Spacer()
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text(step.title)
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        Text(step.description)
                            .font(.body)
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    HStack(spacing: 12) {
                        Button(action: onSkip) {
                            Text("Skip")
                                .font(.subheadline.bold())
                                .foregroundColor(.red)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.red.opacity(0.2))
                                .cornerRadius(12)
                        }
                        Spacer()
                        if canGoBack {
                            Button(action: onPrevious) {
                                Image(systemName: "chevron.left")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color.white.opacity(0.15))
                                    .cornerRadius(12)
                            }
                        }
                        Button(action: onNext) {
                            HStack(spacing: 6) {
                                Text(isLastStep ? "Done" : "Next")
                                    .font(.subheadline.bold())
                                if !isLastStep {
                                    Image(systemName: "chevron.right")
                                        .font(.caption.bold())
                                }
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color(red: 0.1, green: 0.15, blue: 0.3))
                        .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 10)
                )
                .padding(.horizontal, 20)
                .position(
                    x: geo.size.width / 2,
                    y: calculateCardPosition(for: step.position, highlight: adjustedFrame) + step.cardOffset
                )
            }
        }
        .ignoresSafeArea()
        .transition(.opacity.animation(.easeInOut(duration: 0.4)))
        .animation(.easeInOut(duration: 0.5), value: highlightFrame)
    }

    private func calculateCardPosition(for position: TutorialPosition, highlight: CGRect) -> CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        let margin: CGFloat = 40

        switch position {
        case .top:
            return highlight.minY - 200
        case .bottom:
            return highlight.maxY + margin + 120
        case .center:
            return screenHeight * 0.5
        }
    }
}
