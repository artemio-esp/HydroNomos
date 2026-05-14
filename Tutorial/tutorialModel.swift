
//
//  Untitled.swift
//  HydroNomos
//
//  Created by iOS Lab on 16/02/26.
//

import SwiftUI

// MARK: - Tutorial Step Model
struct TutorialStep: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let targetKey: String
    let position: TutorialPosition
    let cardOffset: CGFloat // ← Nuevo parámetro
}

// MARK: - Tutorial Position
enum TutorialPosition {
    case top
    case bottom
    case center
}

// MARK: - Tutorial Steps Definitions
// Calculator View Tutorial
let calculatorTutorialSteps = [
    TutorialStep(
        title: "Quick Guide",
        description: "Let's take a quick tour of how to track your water usage effectively.",
        targetKey: "header",
        position: .bottom,
        cardOffset: 0
    ),
    TutorialStep(
        title: "Mini Tank Indicator",
        description: "This shows your current water level at a glance. Watch it change as you log activities!",
        targetKey: "miniTank",
        position: .bottom,
        cardOffset: 0
    ),
    TutorialStep(
        title: "Activity Buttons",
        description: "Tap any activity to log water consumption. Your tank level will update automatically.",
        targetKey: "bottomActivities",
        position: .top,
        cardOffset: 0
    ),
    TutorialStep(
        title: "Add Custom Activity ➕",
        description: "Create your own activities with a custom name and water usage. Perfect for unique habits!",
        targetKey: "addCustom",
        position: .top,
        cardOffset: 0
    )
]

// Tank View Tutorial
let tankTutorialSteps = [
    TutorialStep(
        title: "Your Water Tank",
        description: "This is your main water tank. Monitor your water level here in real-time.",
        targetKey: "mainTank",
        position: .bottom,
        cardOffset: -90// ← Sube la tarjeta para no chocar con TabView
    ),
    TutorialStep(
        title: "Tank Percentage",
        description: "The percentage shows how much water you have left. Watch for yellow and red warnings!",
        targetKey: "percentage",
        position: .bottom,
        cardOffset: 0
    ),
    TutorialStep(
        title: "Refill Tank",
        description: "When you refill your physical tank, tap here to reset the level to full capacity.",
        targetKey: "resetButton",
        position: .top,
        cardOffset: 0
    ),
    TutorialStep(
        title: "Emergency Mode",
        description: "In water shortage situations, tap Contingency Mode for emergency conservation tips.",
        targetKey: "emergencyButton",
        position: .top,
        cardOffset: 0
    )
]

// Log View Tutorial
let logTutorialSteps = [
    TutorialStep(
        title: "Activity History",
        description: "All your water usage activities are logged here with timestamps.",
        targetKey: "historySection",
        position: .bottom,
        cardOffset: -90
    ),
    TutorialStep(
        title: "Consumption Statistics",
        description: "View your total water used and average consumption per activity.",
        targetKey: "statsCards",
        position: .bottom,
        cardOffset: 0
    ),
    TutorialStep(
        title: "Clear History",
        description: "Use this to reset your usage. Your history will not clear automatically.",
        targetKey: "clearButton",
        position: .top,
        cardOffset: 0
    )
]









