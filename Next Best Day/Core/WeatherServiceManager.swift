//
//  WeatherServiceManager.swift
//  whether app
//
//  Created by arief on 12/12/2025.
//

import Foundation
import WeatherKit
import CoreLocation
import Combine // <--- WAJIB ADA AGAR OBSERVABLE OBJECT BERFUNGSI

@MainActor
class WeatherServiceManager: ObservableObject {
    
    // Variabel Data
    @Published var weather: Weather?
    @Published var errorMessage: String?
    
    // Service Apple
    private let service = WeatherService.shared
    
    // === FUNGSI UTAMA: AMBIL CUACA SAAT INI ===
    func getWeather(for location: CLLocation) async {
        do {
            // Ambil data lengkap dari Apple
            let result = try await service.weather(for: location)
            
            // Simpan ke variabel
            self.weather = result
            // print("Cuaca berhasil diambil") // Opsional untuk debugging
            
        } catch {
            print("Gagal mengambil cuaca: \(error.localizedDescription)")
            self.errorMessage = "Gagal memuat data cuaca."
        }
    }
}
