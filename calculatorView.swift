//
//  SwiftUIView.swift
//  HydroNomos
//
//  Created by iOS Lab on 22/01/26.
//

import SwiftUI

// 1. MODELO DE ACTIVIDAD
struct WaterActivity: Identifiable, Codable, Equatable {
    var id = UUID()
    let icon: String
    let title: String
    let gallons: Float
}

// 2. ESTILO DE BOTÓN PERSONALIZADO
struct ActivityButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .brightness(configuration.isPressed ? -0.05 : 0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// 3. VISTA PRINCIPAL
struct calculatorView: View {
    @AppStorage("currentLevel") private var currentLevel: Double = 0.0
    @AppStorage("cisternCapacity") private var cisternCapacity: Double = 0.0
    @AppStorage("activityLogs") private var logsData: Data = Data()
    @AppStorage("customActivities") private var customActivitiesData: Data = Data()
    
    @State private var showAddActivity = false
    @State private var tankShake = false
    @State private var tankFlash = false
    
    @StateObject private var tutorialManager = TutorialManager(
        steps: calculatorTutorialSteps,
        tutorialKey: "calculator"
    )
    
    let defaultActivities = [
        WaterActivity(icon: "shower.fill", title: "Shower", gallons: 30.4),
        WaterActivity(icon: "toilet.fill", title: "Toilet", gallons: 2.4),
        WaterActivity(icon: "washer.fill", title: "Laundry", gallons: 39.6),
        WaterActivity(icon: "dishwasher.fill", title: "Dishes (by hand)", gallons: 6.1),
        WaterActivity(icon: "sink.fill", title: "Hygiene", gallons: 0.8),
        WaterActivity(icon: "bubbles.and.sparkles.fill", title: "House Cleaning", gallons: 6.6)
    ]

    private var customActivities: [WaterActivity] {
        guard !customActivitiesData.isEmpty else { return [] }
        return (try? JSONDecoder().decode([WaterActivity].self, from: customActivitiesData)) ?? []
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(spacing: 12) {
                        HStack {
                            Text("Register Activity")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                            Spacer()
                            VStack(spacing: 4) {
                                MiniTankView(level: currentLevel, maxCapacity: cisternCapacity, shake: tankShake, flash: tankFlash)
                                Text("\(Int(cisternCapacity > 0 ? (currentLevel / cisternCapacity) * 100 : 0))%")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            .captureFrame(key: "miniTank")
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    .captureFrame(key: "header")
                    
                    // Grid principal
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(defaultActivities) { activity in
                            let isTarget = activity.title == "Hygiene" || activity.title == "House Cleaning"
                            
                            ActivityButton(activity: activity, canDelete: false) {
                                registrarConsumo(activity)
                            } onDelete: { }
                            .captureFrame(key: isTarget ? "bottomActivities" : "")
                        }
                        
                        ForEach(customActivities) { activity in
                            ActivityButton(activity: activity, canDelete: true) {
                                registrarConsumo(activity)
                            } onDelete: {
                                deleteActivity(activity)
                            }
                        }
                        
                        AddActivityButton {
                            showAddActivity = true
                        }
                        .captureFrame(key: "addCustom")
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 50)
                    .captureFrame(key: "activityGrid")
                }
            }
            .coordinateSpace(name: "scrollSpace")
            .scrollDisabled(tutorialManager.isActive)
            .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
            .sheet(isPresented: $showAddActivity) {
                AddActivitySheet(customActivitiesData: $customActivitiesData)
            }
            .withTutorial(manager: tutorialManager)
            .onAppear {
                if !tutorialManager.hasSeenTutorial() {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        tutorialManager.start()
                    }
                }
            }
        }
    }

    // MARK: - FUNCIONES DE LÓGICA
    func registrarConsumo(_ activity: WaterActivity) {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { tankShake = true }
        withAnimation(.easeInOut(duration: 0.2)) { tankFlash = true }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation { tankShake = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            tankFlash = false
        }

        withAnimation(.interactiveSpring(response: 0.4, dampingFraction: 0.8)) {
            let consumo = Double(activity.gallons)
            currentLevel = max(0, currentLevel - consumo)
            
            var currentLogs: [ActivityLog] = []
            if let decoded = try? JSONDecoder().decode([ActivityLog].self, from: logsData) {
                currentLogs = decoded
            }
            
            let newLog = ActivityLog(
                title: activity.title,
                gallons: consumo,
                date: Date(),
                icon: activity.icon
            )
            
            currentLogs.append(newLog)
            if let encoded = try? JSONEncoder().encode(currentLogs) {
                logsData = encoded
            }
        }
    }

    private func deleteActivity(_ activity: WaterActivity) {
        var currentList = customActivities
        currentList.removeAll(where: { $0.id == activity.id })
        if let encoded = try? JSONEncoder().encode(currentList) {
            customActivitiesData = encoded
        }
    }
}

// MARK: - COMPONENTES AUXILIARES
struct ActivityButton: View {
    let activity: WaterActivity
    let canDelete: Bool
    let action: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: action) {
                VStack(spacing: 12) {
                    Image(systemName: activity.icon)
                        .font(.system(size: 32))
                        .foregroundColor(.blue)
                    VStack(spacing: 4) {
                        Text(activity.title)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Text("\(activity.gallons, specifier: "%.1f") gal")
                            .font(.system(size: 14, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(UIColor.secondarySystemGroupedBackground))
                        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                )
            }
            .buttonStyle(ActivityButtonStyle())
            
            if canDelete {
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    withAnimation { onDelete() }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.red)
                        .background(Circle().fill(Color.white))
                }
                .offset(x: 5, y: -5)
            }
        }
    }
}

struct AddActivityButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            action()
        }) {
            VStack(spacing: 12) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.green)
                VStack(spacing: 4) {
                    Text("Add Custom")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                    Text("Activity")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(RoundedRectangle(cornerRadius: 20).fill(Color(UIColor.secondarySystemGroupedBackground)))
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.green.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [5, 5])))
        }
        .buttonStyle(ActivityButtonStyle())
    }
}

struct AddActivitySheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var customActivitiesData: Data
    @State private var activityName = ""
    @State private var gallonsUsed = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Activity Details") {
                    TextField("Name", text: $activityName)
                    TextField("Gallons", text: $gallonsUsed).keyboardType(.decimalPad)
                }
                Button("Save Activity") {
                    if let g = Float(gallonsUsed) {
                        var current: [WaterActivity] = []
                        if let decoded = try? JSONDecoder().decode([WaterActivity].self, from: customActivitiesData) {
                            current = decoded
                        }
                        current.append(WaterActivity(icon: "drop.fill", title: activityName, gallons: g))
                        if let encoded = try? JSONEncoder().encode(current) {
                            customActivitiesData = encoded
                            dismiss()
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .disabled(activityName.isEmpty || gallonsUsed.isEmpty)
            }
            .navigationTitle("New Activity")
        }
    }
}

struct MiniTankView: View {
    var level: Double
    var maxCapacity: Double
    var shake: Bool = false
    var flash: Bool = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.2))
                .frame(width: 30, height: 45)
            RoundedRectangle(cornerRadius: 4)
                .fill(LinearGradient(colors: [.blue.opacity(0.7), .blue], startPoint: .top, endPoint: .bottom))
                .frame(width: 30, height: 45 * CGFloat(min(max(maxCapacity > 0 ? level / maxCapacity : 0, 0), 1)))
            
            if flash {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.red.opacity(0.4))
                    .frame(width: 30, height: 45)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .scaleEffect(shake ? 1.15 : 1.0)
        .rotationEffect(.degrees(shake ? Double([-3, 3, -3, 3, 0].randomElement() ?? 0) : 0))
        .shadow(color: shake ? .red.opacity(0.5) : .clear, radius: shake ? 8 : 0)
        .animation(.spring(response: 0.3, dampingFraction: 0.5), value: shake)
        .animation(.easeInOut(duration: 0.2), value: flash)
    }
}

#Preview {
    calculatorView()
}
