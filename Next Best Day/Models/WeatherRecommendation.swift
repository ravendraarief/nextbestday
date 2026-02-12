//
//  WeatherRecommendation.swift
//  whether app
//
//  Created by arief on 12/12/2025.
//

import Foundation

struct WeatherRecommendation {
    
    // Fungsi statis agar bisa dipanggil langsung tanpa 'init()'
    static func getAdvice(condition: String, temperature: Double, windSpeed: Double, uvIndex: Int) -> String {
        
        var adviceList: [String] = []
        
        // --- 1. LOGIKA KONDISI CUACA ---
        // WeatherKit mengembalikan deskripsi cuaca, kita cek kata kuncinya
        let lowerCondition = condition.lowercased()
        
        if lowerCondition.contains("rain") || lowerCondition.contains("drizzle") || lowerCondition.contains("shower") {
            adviceList.append("☔️ Don't forget your umbrella.")
        } else if lowerCondition.contains("snow") {
            adviceList.append("❄️ It's snowing! Wear warm boots.")
        } else if lowerCondition.contains("clear") || lowerCondition.contains("sun") {
            adviceList.append("☀️ It's a bright day.")
        } else if lowerCondition.contains("cloud") {
            adviceList.append("☁️ A bit gloomy, but fine.")
        }
        
        // --- 2. LOGIKA ANGIN ---
        // Anggap di atas 20 km/h itu berangin
        if windSpeed > 20.0 {
            adviceList.append("💨 Quite windy. A windbreaker is recommended.")
        }
        
        // --- 3. LOGIKA SUHU ---
        if temperature < 18.0 {
            adviceList.append("🧥 It's chilly. Layer up.")
        } else if temperature > 30.0 {
            adviceList.append("🥵 Stay hydrated and wear light clothes.")
        }
        
        // --- 4. LOGIKA UV ---
        if uvIndex > 5 {
            adviceList.append("🕶 UV is high. Wear sunglasses & sunscreen.")
        }
        
        // --- FINAL CHECK ---
        if adviceList.isEmpty {
            return "Enjoy the weather comfortably."
        } else {
            // Gabungkan semua saran jadi satu paragraf
            return adviceList.joined(separator: " ")
        }
    }
}
