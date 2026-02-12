import Foundation
import CoreLocation
import WeatherKit
import SwiftUI
import Combine
import WidgetKit

// --- 1. MODEL UNTUK FORECAST HARIAN ---
struct DailyForecastItem: Identifiable {
    let id = UUID()
    let dayName: String
    let symbolName: String
    let highTemp: String
    let lowTemp: String
}

// --- 2. MODEL UNTUK DATA DETAIL (PRO LEVEL) ---
struct DeepWeatherInsight {
    var visibility: String
    var cloudCover: String
    var humidity: String
    var pressure: String
    var dewPoint: String
    var uvIndex: String
    var snowfallAmount: String
    var precipitationChance: String
    var temperatureTrend: String
    var tomorrowTrend: String
}

// --- 3. MODEL & LOGIC SOUNDTRACK MANUAL (PENGGANTI AI) ---




@MainActor
class HomeViewModel: ObservableObject {
    
    // --- STATE ---
    @Published var weather: Weather?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var city: String = "Detecting..."
    
    @Published var adviceText: String = ""
    @Published var wearList: [String] = []
    @Published var bringList: [String] = []
    @Published var weeklyForecast: [DailyForecastItem] = []
    @Published var deepInsight: DeepWeatherInsight?
    
    // Properti Soundtrack menggunakan model lokal
    @Published var currentSoundtrack: LocalSoundtrack?
    
    // Dependencies
    private var locationManager = LocationManager()
    private var weatherService = WeatherServiceManager()
    private var cancellables = Set<AnyCancellable>()
    private let geminiService = GeminiService()
    
    var currentWeatherCondition: String {
        guard let w = weather else { return "neutral" }
        return w.currentWeather.condition.description
    }
    
    init() {
        setupLocationListener()
    }
    
    private func setupLocationListener() {
        self.isLoading = true
        
        // Timeout Safety
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
            guard let self = self else { return }
            if self.weather == nil && self.isLoading {
                self.isLoading = false
                self.errorMessage = "Lokasi tidak ditemukan (Timeout)."
            }
        }

        locationManager.$location
            .compactMap { $0 }
            .debounce(for: .seconds(0.5), scheduler: RunLoop.main)
            .sink { [weak self] loc in
                self?.fetchWeather(for: loc)
            }
            .store(in: &cancellables)
        
        locationManager.$cityName
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] name in self?.city = name }
            .store(in: &cancellables)
            
        locationManager.requestLocation()
    }
    
    func loadData() {
        if let loc = locationManager.location {
            fetchWeather(for: loc)
        } else {
            locationManager.requestLocation()
        }
    }

    private func fetchWeather(for location: CLLocation) {
        self.isLoading = true
        
        Task {
            await weatherService.getWeather(for: location)
            
            if let result = weatherService.weather {
                await MainActor.run {
                    self.weather = result
                    
                    let currentTemp = Int(result.currentWeather.temperature.value)
                                    let currentCondition = result.currentWeather.condition.description
                    
                    // GENERATE SEMUA DATA SECARA INSTAN
                    self.generateAdvice()
                    self.generateGridItems()
                    self.generateWeeklyForecast()
                    self.generateDeepInsights(from: result)
                    self.generateSoundtrack() // Soundtrack lokal
                    
                    // --- SIMPAN KE APP GROUP ---
                                    WeatherStore.saveWeather(temp: currentTemp, condition: currentCondition)
                                    
                                    // --- PAKSA WIDGET REFRESH ---
                                    WidgetCenter.shared.reloadAllTimelines()
                    
                    self.isLoading = false
                }
            } else if let error = weatherService.errorMessage {
                await MainActor.run {
                    self.errorMessage = error
                    self.isLoading = false
                }
            }
        }
    }
    
    // --- LOGIC GENERATORS ---
    
    func generateSoundtrack() {
        guard let w = weather else { return }
        let condition = w.currentWeather.condition.description
        let temp = Int(weather?.currentWeather.temperature.value ?? 0)
        
        // 1. SET LAGU MANUAL DULU (Agar tidak kosong/loading terus)
        self.currentSoundtrack = SoundtrackRecommender.getRecommendation(condition: condition)
        
        // 2. COBA UPDATE PAKAI AI DI BACKGROUND
        Task {
            if let aiSong = await geminiService.getSoundtrackAI(condition: condition, temp: temp) {
                await MainActor.run {
                    // Berikan animasi halus saat lagu berubah dari manual ke AI
                    withAnimation(.easeInOut) {
                        self.currentSoundtrack = aiSong
                    }
                    
                    // Simpan untuk Siri
                    UserDefaults.standard.set(aiSong.title, forKey: "lastGeminiSong")
                    UserDefaults.standard.set(aiSong.artist, forKey: "lastGeminiArtist")
                    print("🎵 Gemini Berhasil: \(aiSong.title)")
                }
            }
        }
    }
    
    private func generateAdvice() {
        guard let w = weather else { return }
        self.adviceText = WeatherRecommendation.getAdvice(
            condition: w.currentWeather.condition.description,
            temperature: w.currentWeather.temperature.value,
            windSpeed: w.currentWeather.wind.speed.value,
            uvIndex: w.currentWeather.uvIndex.value
        )
    }

    private func generateGridItems() {
        guard let w = weather else { return }
        let suggestion = OutfitRecommender.suggest(for: w.currentWeather)
        self.wearList = suggestion.wear
        self.bringList = suggestion.bring
    }

    private func generateWeeklyForecast() {
        guard let w = weather else { return }
        let next7Days = w.dailyForecast.dropFirst().prefix(7)
        self.weeklyForecast = next7Days.map { day in
            DailyForecastItem(
                dayName: day.date.formatted(.dateTime.weekday(.abbreviated)).uppercased(),
                symbolName: day.symbolName,
                highTemp: "\(Int(day.highTemperature.value))°",
                lowTemp: "\(Int(day.lowTemperature.value))°"
            )
        }
    }

    private func generateDeepInsights(from w: Weather) {
        let current = w.currentWeather
        let today = w.dailyForecast[0]
        
        let visVal = current.visibility.value / 1000
        let cloudVal = Int(current.cloudCover * 100)
        let precipChance = Int(today.precipitationChance * 100)
        
        var trendText = "Consistent weather ahead."
        if w.dailyForecast.count > 1 {
            let tomorrow = w.dailyForecast[1]
            let diff = tomorrow.highTemperature.value - today.highTemperature.value
            if diff > 2 { trendText = "Tomorrow will be warmer (+\(Int(diff))°)." }
            else if diff < -2 { trendText = "Cooling down tomorrow (\(Int(diff))°)." }
        }
        
        self.deepInsight = DeepWeatherInsight(
            visibility: String(format: "%.1f km", visVal),
            cloudCover: "\(cloudVal)%",
            humidity: "\(Int(current.humidity * 100))%",
            pressure: String(format: "%.0f hPa", current.pressure.value),
            dewPoint: "\(Int(current.dewPoint.value))°",
            uvIndex: "\(current.uvIndex.value)",
            snowfallAmount: today.snowfallAmount.value > 0 ? "Expected" : "None",
            precipitationChance: "\(precipChance)%",
            temperatureTrend: "Today is \(Int(today.highTemperature.value))° max.",
            tomorrowTrend: trendText
        )
    }
    
    func getStepAdvice(steps: Int, weatherCondition: String?) -> String {
        let isRaining = weatherCondition?.lowercased().contains("rain") ?? false
        if isRaining { return "Hujan turun. \(steps) langkah cukup!" }
        if steps < 5000 { return "Good start! \(steps) langkah." }
        return "Wow, \(steps) langkah! Target tercapai."
    }
}
