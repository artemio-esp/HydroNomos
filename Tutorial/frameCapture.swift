//
//  frameCapture.swift
//  HydroNomos
//
//  Created by iOS Lab on 16/02/26.
//

import SwiftUI

// MARK: - Frame Preference Key
struct FramePreferenceKey: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue()) { $1 }
    }
}

// MARK: - View Extension for Frame Capture
extension View {
    func captureFrame(key: String) -> some View {
        self.background(
            GeometryReader { geometry in
                Color.clear.preference(
                    key: FramePreferenceKey.self,
                    value: key.isEmpty ? [:] : [key: geometry.frame(in: .named("tutorialSpace"))]
                )
            }
        )
    }
}

// MARK: - Tutorial View Modifier (calculatorView)
struct TutorialModifier: ViewModifier {
    @ObservedObject var manager: TutorialManager

    func body(content: Content) -> some View {
        content
            .onPreferenceChange(FramePreferenceKey.self) { frames in
                manager.frames = frames
            }
            .overlay {
                if manager.isActive,
                   let step = manager.currentStep,
                   let frame = manager.frames[step.targetKey] {
                    TutorialOverlay(
                        step: step,
                        highlightFrame: frame,
                        progress: manager.progress,
                        isLastStep: manager.isLastStep,
                        canGoBack: manager.currentStepIndex > 0,
                        onNext: manager.next,
                        onPrevious: manager.previous,
                        onSkip: manager.skip
                    )
                }
            }
            .coordinateSpace(name: "tutorialSpace")
    }
}

extension View {
    func withTutorial(manager: TutorialManager) -> some View {
        self.modifier(TutorialModifier(manager: manager))
    }
}

// MARK: - Tank Tutorial View Modifier (tankView)
struct TankTutorialModifier: ViewModifier {
    @ObservedObject var manager: TutorialManager

    func body(content: Content) -> some View {
        content
            .onPreferenceChange(FramePreferenceKey.self) { frames in
                manager.frames = frames
            }
            .overlay {
                if manager.isActive,
                   let step = manager.currentStep,
                   let frame = manager.frames[step.targetKey] {
                    TankTutorialOverlay(
                        step: step,
                        highlightFrame: frame,
                        progress: manager.progress,
                        isLastStep: manager.isLastStep,
                        canGoBack: manager.currentStepIndex > 0,
                        onNext: manager.next,
                        onPrevious: manager.previous,
                        onSkip: manager.skip
                    )
                }
            }
            .coordinateSpace(name: "tutorialSpace")
    }
}

extension View {
    func withTankTutorial(manager: TutorialManager) -> some View {
        self.modifier(TankTutorialModifier(manager: manager))
    }
}

// MARK: - Log Tutorial View Modifier (logView)
struct LogTutorialModifier: ViewModifier {
    @ObservedObject var manager: TutorialManager

    func body(content: Content) -> some View {
        content
            .onPreferenceChange(FramePreferenceKey.self) { frames in
                manager.frames = frames
            }
            .overlay {
                if manager.isActive,
                   let step = manager.currentStep,
                   let frame = manager.frames[step.targetKey] {
                    LogTutorialOverlay(
                        step: step,
                        highlightFrame: frame,
                        progress: manager.progress,
                        isLastStep: manager.isLastStep,
                        canGoBack: manager.currentStepIndex > 0,
                        onNext: manager.next,
                        onPrevious: manager.previous,
                        onSkip: manager.skip
                    )
                }
            }
            .coordinateSpace(name: "tutorialSpace")
    }
}

extension View {
    func withLogTutorial(manager: TutorialManager) -> some View {
        self.modifier(LogTutorialModifier(manager: manager))
    }
}
