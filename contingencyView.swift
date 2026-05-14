import SwiftUI

struct contingencyView: View {
    @Environment(\.dismiss) var dismiss
    // Global Storage Sync
    @AppStorage("currentLevel") private var currentLevel: Double = 0.0
    @AppStorage("cisternCapacity") private var cisternCapacity: Double = 0.0
    @AppStorage("contingencyDays") private var storedContingencyDays: Int = 3
    @AppStorage("activityLogs") private var logsData: Data = Data()
    @State private var emergencyDays: Double = 7.0
    @State private var showingAlert = false
    @State private var daysInput: String = "7"
    @State private var isExpanded: Bool = false
    @State private var currentCardIndex: Int = 0
    @State private var showAllMeasures: Bool = false
    // MARK: - Dynamic Logic
    // Análisis del historial para medidas personalizadas
    private var topWasteActivity: (title: String, icon: String, savings: Double)? {
        guard let logs = try? JSONDecoder().decode([ActivityLog].self, from: logsData), !logs.isEmpty else {
            return nil
        }
        // Buscamos la actividad que más galones consume en promedio
        let grouped = Dictionary(grouping: logs, by: { $0.title })
        if let worst = grouped.max(by: { $0.value.count < $1.value.count }) {
            let avgConsumption = worst.value.first?.gallons ?? 0
            return (title: worst.key, icon: worst.value.first?.icon ?? "drop.fill", savings: avgConsumption * 0.5)
        }
        return nil
    }
    // Análisis de actividades más frecuentes
    private var frequentActivities: [(title: String, icon: String, count: Int)] {
        guard let logs = try? JSONDecoder().decode([ActivityLog].self, from: logsData) else { return [] }
        let grouped = Dictionary(grouping: logs, by: { $0.title })
        return grouped.map { (title: $0.key, icon: $0.value.first?.icon ?? "drop.fill", count: $0.value.count) }
            .sorted { $0.count > $1.count }
            .prefix(3)
            .map { $0 }
    }
    // Strategic Savings Cards Data
    private var strategicSavingsCards: [(title: String, description: String, amount: String, icon: String, isPriority: Bool)] {
        var cards: [(title: String, description: String, amount: String, icon: String, isPriority: Bool)] = []
        if let waste = topWasteActivity {
            cards.append((
                title: "Reduce \(waste.title)",
                description: "Your highest usage activity",
                amount: "Save \(String(format: "%.1f", waste.savings)) gal",
                icon: waste.icon,
                isPriority: true
            ))
        }
        cards.append(contentsOf: [
            (title: "Navy Shower Protocol", description: "Wet, turn off, soap, rinse quickly", amount: "Save 25 gal", icon: "shower.fill", isPriority: false),
            (title: "Skip Laundry", description: "Delay until emergency ends", amount: "Save 39.6 gal", icon: "washer.fill", isPriority: false),
            (title: "Sponge Bath Alternative", description: "Replace shower with cloth cleaning", amount: "Save 28 gal", icon: "shower.fill", isPriority: false),
            (title: "Dry Cleaning Only", description: "Use broom instead of water", amount: "Save 6.6 gal", icon: "bubbles.and.sparkles.fill", isPriority: false),
            (title: "Gray Water Collection", description: "Reuse shower/sink water for plants", amount: "Recycle water", icon: "arrow.triangle.2.circlepath", isPriority: false),
            (title: "Recycled Flush", description: "Use laundry water for toilet", amount: "FREE", icon: "toilet.fill", isPriority: false)
        ])
        return cards
    }
    private var daysRemaining: Int {
        let budget = recommendedDailyUsage
        guard budget > 0 else { return 0 }
        return Int(currentLevel / budget)
    }
    private var recommendedDailyUsage: Double {
        guard emergencyDays > 0 else { return 0 }
        return currentLevel / emergencyDays
    }
    private var statusColor: Color {
        let ratio = cisternCapacity > 0 ? (currentLevel / cisternCapacity) : 0
        if ratio > 0.6 { return .blue }
        if ratio > 0.3 { return .orange }
        return .red
    }
    private var statusText: String {
        let ratio = cisternCapacity > 0 ? (currentLevel / cisternCapacity) : 0
        if ratio > 0.6 { return "STABLE" }
        if ratio > 0.3 { return "WARNING" }
        return "CRITICAL"
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                Capsule()
                    .fill(Color.secondary.opacity(0.3))
                    .frame(width: 40, height: 6)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                headerView
                statusCard
                budgetCard
                // Strategic Savings (arriba)
                extraTipsSection
                // Personalized Measures (abajo)
                measuresContainer
                Spacer(minLength: 40)
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
        .onAppear {
            emergencyDays = Double(storedContingencyDays)
            daysInput = "\(storedContingencyDays)"
        }
        .alert("Configure Emergency", isPresented: $showingAlert) {
            TextField("Expected days", text: $daysInput)
                .keyboardType(.numberPad)
            Button("Calculate") {
                if let days = Double(daysInput), days > 0 {
                    emergencyDays = days
                    storedContingencyDays = Int(days)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("How many days is the water shortage expected to last?")
        }
    }
}
// MARK: - Subviews
private extension contingencyView {
    var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("Contingency Mode").font(.system(.title, design: .rounded)).bold()
                Text("Emergency rationing plan").font(.subheadline).foregroundColor(.secondary)
            }
            Spacer()
            Button(action: { showingAlert = true }) {
                Image(systemName: "slider.horizontal.3")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 20)
    }
    var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("STATUS: \(statusText)").font(.caption.bold()).foregroundColor(statusColor)
                Spacer()
                Text("Autonomy").font(.caption).foregroundColor(.secondary)
            }
            HStack(alignment: .lastTextBaseline) {
                Text("\(daysRemaining)")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundColor(statusColor)
                Text("days")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 6)
                Spacer()
            }
            ProgressView(value: currentLevel, total: max(currentLevel, cisternCapacity))
                .tint(statusColor)
                .scaleEffect(x: 1, y: 2)
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(25)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
        .padding(.horizontal, 20)
    }
    var budgetCard: some View {
        VStack(spacing: 8) {
            Text("RECOMMENDED DAILY BUDGET")
                .font(.caption2.bold())
                .tracking(1)
                .foregroundColor(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(Int(recommendedDailyUsage))")
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .foregroundColor(.blue)
                Text("gal")
                    .font(.title2.bold())
                    .foregroundColor(.blue)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            LinearGradient(colors: [Color.blue.opacity(0.1), Color.blue.opacity(0.02)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(25)
        .padding(.horizontal, 20)
    }
    var measuresContainer: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Label("Personalized Measures", systemImage: "list.bullet.clipboard.fill")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        showAllMeasures.toggle()
                    }
                }) {
                    Text(showAllMeasures ? "Show less" : "See all")
                        .font(.subheadline.bold())
                        .foregroundColor(.blue)
                }
            }
            .padding()
            VStack(spacing: 0) {
                EmergencyMeasureRow(
                    title: "Rationed Shower",
                    description: "Bucket and pitcher use only",
                    amount: "Goal: \(String(format: "%.1f", recommendedDailyUsage * 0.25)) gal",
                    icon: "shower.fill"
                )
                Divider().padding(.horizontal)
                EmergencyMeasureRow(
                    title: "Essential Hygiene",
                    description: "Sink and hand washing",
                    amount: "Goal: \(String(format: "%.1f", recommendedDailyUsage * 0.10)) gal",
                    icon: "sink.fill"
                )
                Divider().padding(.horizontal)
                EmergencyMeasureRow(
                    title: "Hand-Wash Only Dishes",
                    description: "Skip dishwasher, use minimal water",
                    amount: "Goal: \(String(format: "%.1f", recommendedDailyUsage * 0.08)) gal",
                    icon: "dishwasher.fill"
                )
                if showAllMeasures {
                    Divider().padding(.horizontal)
                    EmergencyMeasureRow(
                        title: "Minimal Toilet Flush",
                        description: "Flush only when necessary",
                        amount: "Goal: \(String(format: "%.1f", recommendedDailyUsage * 0.12)) gal",
                        icon: "toilet.fill"
                    )
                    Divider().padding(.horizontal)
                    EmergencyMeasureRow(
                        title: "Spot Clean Only",
                        description: "Use cloth instead of full washing",
                        amount: "Goal: \(String(format: "%.1f", recommendedDailyUsage * 0.05)) gal",
                        icon: "bubbles.and.sparkles.fill"
                    )
                    Divider().padding(.horizontal)
                    EmergencyMeasureRow(
                        title: "Emergency Laundry",
                        description: "Only critical items, minimal load",
                        amount: "Goal: \(String(format: "%.1f", recommendedDailyUsage * 0.30)) gal",
                        icon: "washer.fill"
                    )
                }
            }
            .padding(.bottom, 10)
        }
        .background(Color.white)
        .cornerRadius(25)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
        .padding(.horizontal)
    }
    var extraTipsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Label("Strategic Savings", systemImage: "lightbulb.fill")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Text("\(currentCardIndex + 1) / \(strategicSavingsCards.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
            }
            .padding(.horizontal, 20)
            let card = strategicSavingsCards[currentCardIndex]
            Button(action: {
                let impact = UIImpactFeedbackGenerator(style: .medium)
                impact.impactOccurred()
                currentCardIndex = (currentCardIndex + 1) % strategicSavingsCards.count
            }) {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(card.isPriority ? Color.orange.opacity(0.15) : Color.blue.opacity(0.15))
                            .frame(width: 70, height: 70)
                        Image(systemName: card.icon)
                            .foregroundColor(card.isPriority ? .orange : .blue)
                            .font(.system(size: 28, weight: .bold))
                    }
                    VStack(spacing: 8) {
                        Text(card.title)
                            .font(.system(.title3, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                        Text(card.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    Text(card.amount)
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(card.isPriority ? .orange : .blue)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(card.isPriority ? Color.orange.opacity(0.1) : Color.blue.opacity(0.1))
                        )
                }
                .padding(.vertical, 24)
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 5)
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal, 20)
        }
    }
    func tipRow(text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•").bold().foregroundColor(.blue)
            Text(text).font(.caption).foregroundColor(.secondary)
        }
    }
}
// MARK: - Reusable Row Component
struct EmergencyMeasureRow: View {
    let title: String
    let description: String
    let amount: String
    let icon: String
    var isPriority: Bool = false
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle().fill(isPriority ? Color.orange.opacity(0.1) : Color.blue.opacity(0.1)).frame(width: 40, height: 40)
                Image(systemName: icon).foregroundColor(isPriority ? .orange : .blue).font(.system(size: 16, weight: .bold))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(.body, design: .rounded)).fontWeight(isPriority ? .bold : .medium)
                Text(description).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            Text(amount)
                .font(.system(.body, design: .rounded)).bold()
                .foregroundColor(isPriority ? .orange : .blue)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
}
#Preview {
    contingencyView()
}
