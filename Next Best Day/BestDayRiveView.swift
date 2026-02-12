import SwiftUI
import RiveRuntime
import WeatherKit // WAJIB IMPORT INI

struct BestDayRiveView: View {
    @StateObject private var riveVM = RiveViewModel(
        fileName: "bestday_app",
        stateMachineName: "State Machine_app",
        fit: .fitHeight, // Atau .fitHeight sesuai selera
        artboardName: "Artboard"
    )
    
    // [UPDATE] Ganti String menjadi WeatherCondition
    // Kita buat Optional (?) untuk jaga-jaga kalau data belum ada
    var condition: WeatherCondition?
    
    var body: some View {
        riveVM.view()
            .onAppear {
                updateWeatherState()
            }
            // Pantau perubahan kondisi enum
            .onChange(of: condition) { newValue in
                updateWeatherState()
            }
    }
    
    private func updateWeatherState() {
        // Reset dulu biar bersih
        resetAllInputs()
        
        // Cek jika condition nil (data belum masuk), set ke neutral
        guard let cond = condition else {
            riveVM.setInput("neutral", value: true)
            return
        }
        
        // MAPPING LOGIC (Switch Case Enum WeatherKit)
        switch cond {
            
        // ☀️ SUNNY GROUP
        case .clear, .mostlyClear, .hot:
            riveVM.setInput("sunny", value: true)
            
        // 🌧️ RAINY GROUP
        case .drizzle, .rain, .heavyRain, .sunShowers,
             .thunderstorms, .isolatedThunderstorms, .scatteredThunderstorms,
             .strongStorms, .hail:
            riveVM.setInput("rainy", value: true)
            
        // 💨 WINDY GROUP
        case .breezy, .windy, .hurricane, .tropicalStorm, .blowingDust:
            riveVM.setInput("windy", value: true)
            
        // ❄️ COLD GROUP
        case .snow, .heavySnow, .sleet, .freezingDrizzle, .freezingRain,
             .flurries, .sunFlurries, .blowingSnow, .frigid, .wintryMix, .blizzard:
            riveVM.setInput("cold", value: true)
            
        // ☁️ NEUTRAL GROUP (Mendung & Lainnya)
        // case .cloudy, .mostlyCloudy, .partlyCloudy, .fog, .haze, .smoky:
        default:
            riveVM.setInput("neutral", value: true)
        }
    }
    
    private func resetAllInputs() {
        riveVM.setInput("sunny", value: false)
        riveVM.setInput("rainy", value: false)
        riveVM.setInput("windy", value: false)
        riveVM.setInput("cold", value: false)
        riveVM.setInput("neutral", value: false)
    }
}
