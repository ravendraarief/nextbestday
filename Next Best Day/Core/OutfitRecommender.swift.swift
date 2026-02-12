//
//  OutfitRecommender.swift.swift
//  whether app
//
//  Created by arief on 11/2/2026.
//

import Foundation
import WeatherKit

struct OutfitRecommender {
    
    // Output berupa Tuple (Wear, Bring)
    static func suggest(for weather: CurrentWeather) -> (wear: [String], bring: [String]) {
        
        // 1. DATA INPUT
        let temp = weather.temperature.value
        let condition = weather.condition
        let windSpeed = weather.wind.speed.value
        let uvIndex = weather.uvIndex.value
        
        // Container
        var wear: [String] = []
        var bring: [String] = []
        
        // --- LOGIC 1: SUHU (BASE LAYER) ---
        // Menentukan pakaian dasar
        switch temp {
        case ..<5: // SANGAT DINGIN (< 5°C)
            wear.append(contentsOf: ["Thermal Top", "Puffer Jacket", "Wool Trousers"])
            bring.append("Hot Pack")
            
        case 5..<15: // DINGIN (5-15°C)
            wear.append(contentsOf: ["Trench Coat", "Sweater", "Thick Jeans"])
            
        case 15..<22: // SEJUK (15-22°C) - Cuaca "AC"
            wear.append(contentsOf: ["Cardigan", "T-Shirt", "Chinos"])
            
        case 22..<28: // HANGAT (22-28°C)
            wear.append(contentsOf: ["Linen Shirt", "Cotton Pants"])
            
        default: // PANAS (> 28°C)
            wear.append(contentsOf: ["Breathable Tee", "Shorts"])
            bring.append("Portable Fan")
        }
        
        // --- LOGIC 2: KONDISI SPESIFIK (MODIFIER) ---
        
        // A. HUJAN 🌧️
        let isRaining = condition.description.lowercased().contains("rain") ||
                        condition == .drizzle ||
                        condition == .thunderstorms
        
        if isRaining {
            // Cek Angin dulu: Kalau hujan + angin kencang, payung itu percuma
            if windSpeed > 20 {
                wear.append("Raincoat") // Pakai Jas Hujan
                wear.append("Waterproof Boots")
            } else {
                bring.append("Umbrella") // Bawa Payung
                wear.append("Leather Shoes") // Atau sepatu tertutup
            }
        } else {
            // Jika TIDAK hujan, tentukan sepatu berdasarkan suhu
            if temp > 25 {
                wear.append("Sandals/Loafers")
            } else {
                wear.append("Sneakers")
            }
        }
        
        // B. SALJU ❄️
        if condition == .snow || condition == .heavySnow || condition == .blizzard {
            wear.append("Snow Boots")
            wear.append("Beanie & Gloves") // Wajib
            if !bring.contains("Hot Pack") { bring.append("Hot Pack") }
        }
        
        // C. PANAS TERIK (UV TINGGI) ☀️
        // Logic: Walaupun suhu dingin (misal di gunung), UV bisa tinggi
        if uvIndex > 3 && !isRaining {
            bring.append("Sunglasses")
            bring.append("Sunscreen")
            
            if uvIndex > 6 {
                wear.append("Cap/Hat") // Topi wajib jika sangat terik
            }
        }
        
        // D. ANGIN KENCANG 💨
        if windSpeed > 25 && !isRaining {
            // Angin kencang tapi tidak hujan -> butuh Windbreaker
            wear.append("Windbreaker")
            // Hindari topi lebar jika angin kencang (nanti terbang)
            if let index = wear.firstIndex(of: "Cap/Hat") {
                wear.remove(at: index)
            }
        }
        
        // E. KONDISI KERING / DEHIDRASI 💧
        if temp > 28 || uvIndex > 6 {
            bring.append("Water Bottle")
        }
        
        // --- FINAL FILTER ---
        // Batasi agar tidak terlalu banyak (Maksimal 3 items per kolom)
        return (
            wear: Array(wear.prefix(3)), // Ambil 3 teratas
            bring: Array(bring.prefix(3))
        )
    }
}
