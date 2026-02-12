//
//  WeatherAvatarView.swift
//  whether app
//
//  Created by arief on 15/12/2025.
//

import SwiftUI

struct WeatherAvatarView: View {
    // Input: Kondisi cuaca (String dari API/ViewModel)
    var condition: String
    
    // Logic: Menentukan baju berdasarkan kata kunci cuaca
    private var outfitImageName: String {
        let weather = condition.lowercased()
        
        if weather.contains("rain") || weather.contains("drizzle") || weather.contains("thunder") {
            return "avatar_rain"
        } else if weather.contains("clear") || weather.contains("sun") || weather.contains("hot") {
            return "avatar_sunny"
        } else if weather.contains("snow") || weather.contains("ice") || weather.contains("cold") {
            return "avatar_cold"
        } else if weather.contains("cloud") || weather.contains("overcast") {
            return "avatar_cloudy"
        } else {
            return "avatar_default"
        }
    }
    
    var body: some View {
        Image(outfitImageName)
            .resizable()
            .scaledToFit()
            // Tambahkan animasi transisi halus saat baju berubah
            .animation(.easeInOut(duration: 0.5), value: outfitImageName)
    }
}

#Preview {
    HStack {
        WeatherAvatarView(condition: "Sunny")
            .frame(width: 100, height: 100)
        WeatherAvatarView(condition: "Heavy Rain")
            .frame(width: 100, height: 100)
    }
}
