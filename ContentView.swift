import SwiftUI

import SwiftUI

struct ContentView: View {
    // 1. Persistencia global para el nivel de agua
    @AppStorage("currentLevel") private var waterLevel: Double = 0.0
    
    // Control de la pestaña activa (Iniciamos en el Tanque - Tag 1)
    @State private var selectedTab: Int = 1

    var body: some View {
        TabView(selection: $selectedTab) {
            
            // Pestaña 0: Registro de Consumo
            calculatorView()
                .tabItem {
                    Label("Register", systemImage: "plus.app.fill")
                }
                .tag(0)
            
            // Pestaña 1: Estado del Tanque (Vista Principal)
            tankView()
                .tabItem {
                    Label("My Tank", systemImage: "drop.fill")
                }
                .tag(1)
            
            // Pestaña 2: Historial de Actividades
            logView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(2)
        }
        // Color azul característico para la selección
        .tint(.blue)
        // Consistencia visual en modo claro para ingeniería y diseño
        .preferredColorScheme(.light)
    }
}

#Preview {
    ContentView()
}
