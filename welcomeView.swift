import SwiftUI

struct WelcomeView: View {
    @Binding var hasSeenWelcome: Bool
    @AppStorage("currentLevel") private var currentLevel: Double = 0.0
    
    @State private var currentStep = 0
    
    // 1. Array de nombres de imágenes (asegúrate de que coincidan con tus Assets)
    private let memojiImages = ["memoji", "memoji2", "memoji3"]
    
    private let tutorialSteps = [
        "Your \"must-have\" water management tool, specifically designed to handle the scarcity challenges of Northern Mexico.",
        "Manage your local water reserve or cistern level anytime, anywhere—no internet connection required.",
        "Register your daily activities and calculate your household's usage to ensure every drop is used wisely in case of a contingency."
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Spacer()
                
                // 2. La imagen ahora es dinámica basada en currentStep
                Image(memojiImages[currentStep])
                    .resizable()
                    .scaledToFill()
                    .frame(width: 210, height: 210)
                    .offset(y: 15)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.blue.opacity(0.1), lineWidth: 4))
                    // Añadimos una transición suave para el cambio de imagen
                    .id(currentStep)
                    .transition(.opacity.combined(with: .scale))

                VStack(spacing: 0) {
                    TabView(selection: $currentStep) {
                        ForEach(0..<tutorialSteps.count, id: \.self) { index in
                            VStack(spacing: 15) {
                                Text(index == 0 ? "Welcome to Hydronomos" : (index == 1 ? "Autonomous Tracking" : "Smart Consumption"))
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                
                                Text(tutorialSteps[index])
                                    .font(.system(size: 17, weight: .medium, design: .rounded))
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 40)
                                    .frame(height: 100)
                            }
                            .tag(index)
                        }
                    }
                    .frame(height: 220)
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                    .onAppear {
                        UIPageControl.appearance().currentPageIndicatorTintColor = .systemBlue
                        UIPageControl.appearance().pageIndicatorTintColor = UIColor.systemBlue.withAlphaComponent(0.2)
                    }
                }

                Spacer()
                
                ZStack {
                    if currentStep == tutorialSteps.count - 1 {
                        NavigationLink(destination: setupView(hasSeenWelcome: $hasSeenWelcome, currentLevel: $currentLevel)) {
                            Text("Get Started")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color.blue)
                                .cornerRadius(20)
                                .padding(.horizontal, 40)
                        }
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(height: 60)
                .padding(.bottom, 50)
            }
            // 3. El .animation(value:) asegura que el cambio de imagen y texto sea fluido
            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: currentStep)
            .preferredColorScheme(.light)
        }
    }
}
#Preview {
    WelcomeView(hasSeenWelcome: .constant(false))
}
