//
//  SwiftUIView.swift
//  HydroNomos
//
//  Created by iOS Lab on 03/02/26.
//

import SwiftUI

struct setupView: View {
    @Binding var hasSeenWelcome: Bool
    // Recibe la conexión desde WelcomeView para sincronizar toda la app
    @Binding var currentLevel: Double
    
    @AppStorage("cisternCapacity") private var cisternCapacity: Double = 0.0
    @AppStorage("contingencyDays") private var contingencyDays: Int = 0
    
    @State private var capacityString: String = ""
    @FocusState private var isInputActive: Bool

    var body: some View {
        VStack(spacing: 25) {
            VStack(spacing: 8) {
                Text("Initial Setup")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                
                Text("Set up your reserve to track your days of water autonomy.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            .padding(.top, 40)

            VStack(alignment: .leading, spacing: 20) {
                // Entrada de Capacidad
                VStack(alignment: .leading, spacing: 10) {
                    Label("Cistern Capacity", systemImage: "drop.fill")
                        .font(.headline)
                        .foregroundColor(.blue)
                    
                    HStack {
                        TextField("e.g. 1500", text: $capacityString)
                            .keyboardType(.decimalPad)
                            .focused($isInputActive)
                        
                        Text("Gallons")
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(15)
                }
                
                // Días de Contingencia
                VStack(alignment: .leading, spacing: 10) {
                    Label("Contingency Days", systemImage: "calendar")
                        .font(.headline)
                        .foregroundColor(.blue)
                    
                    Stepper(value: $contingencyDays, in: 0...30) {
                        HStack {
                            Text("\(contingencyDays)")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text(contingencyDays == 1 ? "day" : "days")
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(15)
                }
            }
            .padding(.horizontal, 30)

            Spacer()

            // Botón Finalizar
            Button(action: {
                // CORRECCIÓN: Cerramos el teclado antes de cualquier cambio de estado
                isInputActive = false
                
                // Convertimos el String a Double de forma segura
                let newCapacity = Double(capacityString) ?? 0.0
                
                // 1. Guardamos la nueva capacidad máxima de forma persistente
                cisternCapacity = newCapacity
                
                // 2. Seteamos el nivel actual al 100% para empezar con tanque lleno
                currentLevel = newCapacity
                
                // Transición a la siguiente vista
                withAnimation(.spring()) {
                    hasSeenWelcome = true
                }
            }) {
                Text("Finish Setup")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(capacityString.isEmpty || contingencyDays == 0 ? Color.gray.opacity(0.5) : Color.blue)
                    .cornerRadius(20)
                    .padding(.horizontal, 40)
            }
            .disabled(capacityString.isEmpty || contingencyDays == 0)
            .padding(.bottom, 50)
        }
        .preferredColorScheme(.light)
        // Permite cerrar el teclado al tocar fuera de los campos
        .onTapGesture {
            isInputActive = false
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isInputActive = false
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        setupView(hasSeenWelcome: .constant(false), currentLevel: .constant(1000.0))
    }
}
