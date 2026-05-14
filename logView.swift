//
//  SwiftUIView.swift
//  HydroNomos
//
//  Created by iOS Lab on 04/02/26.
//

import SwiftUI

struct logView: View {
    @AppStorage("activityLogs") private var logsData: Data = Data()
    @State private var showAllLogs = false
    @State private var showClearAlert = false

    @StateObject private var tutorialManager = TutorialManager(
        steps: logTutorialSteps,
        tutorialKey: "log"
    )

    private var logs: [ActivityLog] {
        guard !logsData.isEmpty else { return [] }
        if let decoded = try? JSONDecoder().decode([ActivityLog].self, from: logsData) {
            return decoded.sorted(by: { $0.date > $1.date })
        }
        return []
    }

    private var displayedLogs: [ActivityLog] {
        showAllLogs ? logs : Array(logs.prefix(2))
    }

    private var totalGallons: Double {
        logs.reduce(0) { $0 + $1.gallons }
    }

    private var averageGallons: Double {
        guard !logs.isEmpty else { return 0 }
        return totalGallons / Double(logs.count)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 25) {
                        // --- STATISTICS SECTION ---
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Consumption Summary")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                            HStack(spacing: 15) {
                                statCard(
                                    title: "Total used",
                                    value: "\(String(format: "%.1f", totalGallons))",
                                    unit: "gal",
                                    icon: "drop.circle.fill",
                                    color: .blue
                                )
                                statCard(
                                    title: "Average",
                                    value: "\(String(format: "%.1f", averageGallons))",
                                    unit: "gal/use",
                                    icon: "chart.bar.fill",
                                    color: .purple
                                )
                            }
                            .padding(.horizontal)
                            .captureFrame(key: "statsCards")
                        }

                        // --- HISTORY SECTION ---
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Image(systemName: "clock.arrow.circlepath")
                                    .foregroundColor(.orange)
                                    .font(.system(size: 18, weight: .bold))
                                Text("Activity History")
                                    .font(.headline)
                                Spacer()
                                if logs.count > 3 {
                                    Button(action: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                            showAllLogs.toggle()
                                        }
                                    }) {
                                        Text(showAllLogs ? "See less" : "See all")
                                            .font(.subheadline)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 4)
                                            .background(Color(UIColor.systemGray6))
                                            .cornerRadius(15)
                                            .foregroundColor(.primary)
                                    }
                                }
                            }
                            .padding()
                            if logs.isEmpty {
                                emptyStateView
                            } else {
                                ForEach(displayedLogs) { log in
                                    VStack(spacing: 0) {
                                        Divider()
                                            .padding(.leading, 60)
                                        logRow(log: log)
                                            .padding(.horizontal)
                                            .padding(.vertical, 12)
                                    }
                                }
                                if !showAllLogs && logs.count > 2 {
                                    HStack {
                                        Spacer()
                                        Text("+\(logs.count - 2) more records")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        Spacer()
                                    }
                                    .padding(.vertical, 12)
                                }
                            }
                        }
                        .frame(height: 230) // ← Altura fija
                        .clipped()
                        .background(Color.white)
                        .cornerRadius(25)
                        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
                        .padding(.horizontal)
                        .captureFrame(key: "historySection")

                        // --- CLEAR HISTORY BUTTON ---
                        Button(action: {
                            showClearAlert = true
                        }) {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Clear History")
                            }
                            .fontWeight(.medium)
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
                            .padding(.horizontal)
                            .captureFrame(key: "clearButton")
                        }
                        .alert("Clear History?", isPresented: $showClearAlert) {
                            Button("Cancel", role: .cancel) { }
                            Button("Delete", role: .destructive) {
                                clearHistory()
                            }
                        } message: {
                            Text("This action will permanently delete all records. This cannot be undone.")
                        }
                    }
                    .padding(.vertical)
                }
            }
            .withLogTutorial(manager: tutorialManager)
            .navigationTitle("History")
            .onAppear {
                if !tutorialManager.hasSeenTutorial() {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        tutorialManager.start()
                    }
                }
            }
        }
    }

    func clearHistory() {
        logsData = Data()
        UserDefaults.standard.removeObject(forKey: "activityLogs")
        showAllLogs = false
    }

    @ViewBuilder
    func statCard(title: String, value: String, unit: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            HStack(alignment: .bottom, spacing: 2) {
                Text(value)
                    .font(.system(.title2, design: .rounded))
                    .fontWeight(.bold)
                Text(unit)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 3)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
    }

    @ViewBuilder
    func logRow(log: ActivityLog) -> some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(log.gallons > averageGallons ? Color.orange.opacity(0.2) : Color.blue.opacity(0.2))
                    .frame(width: 35, height: 35)
                Image(systemName: log.icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(log.gallons > averageGallons ? .orange : .blue)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(log.title)
                    .font(.system(.body, design: .rounded))
                    .fontWeight(.medium)
                Text(log.date.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text("-\(log.gallons, specifier: "%.1f")")
                .font(.system(.body, design: .rounded))
                .fontWeight(.bold)
            + Text(" gal")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 10) {
            Image(systemName: "drop.degreesign.slash")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text("No records")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
    }
}

struct ActivityLog: Identifiable, Codable {
    let id: UUID
    let title: String
    let gallons: Double
    let date: Date
    let icon: String
    init(id: UUID = UUID(), title: String, gallons: Double, date: Date, icon: String) {
        self.id = id
        self.title = title
        self.gallons = gallons
        self.date = date
        self.icon = icon
    }
}

#Preview {
    logView()
}
