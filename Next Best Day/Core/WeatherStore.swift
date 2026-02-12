//
//  WeatherStore.swift
//  Next Best Day
//
//  Created by arief on 12/2/2026.
//

import Foundation

struct WeatherStore {
    // GANTI STRING INI dengan ID yang Anda ketik di tab Capabilities tadi
    static let suiteName = "group.com.bitnusa.nextbestday" // Pastikan sama dengan di tab Capabilities
        private static let sharedDefaults = UserDefaults(suiteName: suiteName)
    static func saveWeather(temp: Int, condition: String) {
        sharedDefaults?.set(temp, forKey: "lastTemp")
        sharedDefaults?.set(condition, forKey: "lastCondition")
        sharedDefaults?.synchronize()
    }
    
    static func getSavedTemp() -> Int {
        return sharedDefaults?.integer(forKey: "lastTemp") ?? 0
    }
    
    static func getSavedCondition() -> String {
        return sharedDefaults?.string(forKey: "lastCondition") ?? "Unknown"
    }
}
