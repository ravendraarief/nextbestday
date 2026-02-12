import SwiftUI
import CoreLocation
import WeatherKit

struct WeatherEditorialView: View {
    @ObservedObject var themeManager: ThemeManager
    @ObservedObject var vm: HomeViewModel
    @StateObject var healthManager = HealthManager.shared
    
    var body: some View {
        ZStack {
            // 1. BACKGROUND DARI THEME MANAGER (Menggantikan Sunset Gradient)
            themeManager.backgroundColor
                .ignoresSafeArea()
            
            VStack {
                // Loading & Error States
                if vm.isLoading && vm.weather == nil {
                    ProgressView().tint(themeManager.textPrimaryColor)
                }
                else if let error = vm.errorMessage {
                    Text(error).foregroundColor(themeManager.textPrimaryColor)
                }
                
                // STATE: SUCCESS
                else if let weather = vm.weather {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 20) {
                            
                            // A. HEADER (Kota & Tanggal)
                            HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("\(vm.city) — NOW")
                                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                                            .kerning(2)
                                            .foregroundColor(themeManager.textSecondaryColor)
                                        
                                        Text(Date().formatted(date: .abbreviated, time: .omitted).uppercased())
                                            .font(.system(size: 10, design: .monospaced))
                                            .foregroundColor(themeManager.textSecondaryColor.opacity(0.7))
                                    }
                                Spacer()
                            }
                            .padding(.top, 10)
                            
                            // C. INFO CUACA (STYLING EDITORIAL)
                            VStack(alignment: .leading, spacing: 5) {
                                Text(weather.currentWeather.condition.description)
                                    .font(.system(size: 42, weight: .light, design: .serif))
                                    .foregroundColor(themeManager.textPrimaryColor)
                                
                                HStack {
                                    Text("\(Int(weather.currentWeather.temperature.value))°")
                                        .font(.system(size: 24, weight: .bold, design: .rounded))
                                        .foregroundColor(themeManager.textPrimaryColor)
                                    
                                    Text("Feels like \(Int(weather.currentWeather.apparentTemperature.value))°")
                                        .font(.system(size: 16, design: .rounded))
                                        .foregroundColor(themeManager.textSecondaryColor)
                                }
                            }
                            
                            // --- INTEGRASI GEMINI SOUNDTRACK ---
                            if let advice = vm.currentSoundtrack {
                                SoundtrackView(
                                    title: advice.title,
                                    artist: advice.artist,
                                    coverColor: .orange,
                                    themeManager: themeManager,
                                    onPlayTapped: {
                                        print("Playing \(advice.title) suggested by Gemini")
                                    }
                                )
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                            } else {
                                HStack(spacing: 12) {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .tint(themeManager.textSecondaryColor)
                                    Text("Curating your vibe...")
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundColor(themeManager.textSecondaryColor)
                                }
                                .padding(.vertical, 10)
                            }
                            
                            // RIVE ANIMATION
                            BestDayRiveView(
                                condition: vm.weather?.currentWeather.condition
                            )
                            .frame(height: 300)

                            // GRID REKOMENDASI (WEAR & BRING DARI AI)
                            HStack(alignment: .top, spacing: 40) {
                                RecommendationColumn(title: "WEAR", items: vm.wearList, themeManager: themeManager)
                                RecommendationColumn(title: "BRING", items: vm.bringList, themeManager: themeManager)
                            }
                            .padding(.vertical, 10)

                            Divider().background(themeManager.textSecondaryColor.opacity(0.3))

                            // DEEP INSIGHT CARD
                            DeepInsightView(insight: vm.deepInsight, themeManager: themeManager)
                                .padding(.vertical, 10)
                            
                            // DAILY INSIGHT & STEPS
                            VStack(alignment: .leading, spacing: 15) {
                                Text("DAILY INSIGHT")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(themeManager.textSecondaryColor)
                                
                                StepIndicatorView(
                                    steps: healthManager.todaySteps,
                                    themeManager: themeManager
                                )
                            }
                            
                            Spacer(minLength: 50)
                        }
                        .padding(.horizontal, 24)
                        .onAppear {
                            healthManager.requestAuthorization()
                        }
                    }
                }
            }
        }
    }
}
