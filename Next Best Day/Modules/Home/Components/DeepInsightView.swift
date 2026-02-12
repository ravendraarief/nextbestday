//
//  DeepInsightView.swift
//  whether app
//
//  Created by arief on 11/2/2026.
//

import SwiftUI

struct DeepInsightView: View {
    var insight: DeepWeatherInsight?
    var themeManager: ThemeManager
    
    var body: some View {
        if let data = insight {
            VStack(alignment: .leading, spacing: 15) {
                
                // HEADER "FORECAST INSIGHT"
                HStack {
                    Image(systemName: "chart.bar.doc.horizontal")
                    Text("DEEP FORECAST")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                }
                .foregroundColor(themeManager.textSecondaryColor)
                
                Divider()
                
                // ROW 1: PREDIKSI UTAMA (TREND)
                HStack(alignment: .top, spacing: 20) {
                    VStack(alignment: .leading) {
                        Text("TOMORROW")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text(data.tomorrowTrend)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(themeManager.textPrimaryColor)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                }
                .padding(.bottom, 5)
                
                // ROW 2: GRID DETAIL (2 Kolom)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                    
                    DetailItem(icon: "eye.fill", title: "Visibility", value: data.visibility, theme: themeManager)
                    DetailItem(icon: "cloud.fill", title: "Cloud Cover", value: data.cloudCover, theme: themeManager)
                    DetailItem(icon: "drop.fill", title: "Humidity", value: data.humidity, theme: themeManager)
                    DetailItem(icon: "sun.max.fill", title: "UV Index", value: data.uvIndex, theme: themeManager)
                    DetailItem(icon: "snowflake", title: "Snowfall", value: data.snowfallAmount, theme: themeManager)
                    DetailItem(icon: "umbrella.fill", title: "Rain Chance", value: data.precipitationChance, theme: themeManager)
                    
                }
            }
            .padding(20)
            .background(themeManager.cardBackgroundColor) // Warna Putih
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        }
    }
}

// Sub-Component Kecil
struct DetailItem: View {
    var icon: String
    var title: String
    var value: String
    var theme: ThemeManager
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(theme.textSecondaryColor)
                .frame(width: 20)
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.caption2)
                    .foregroundColor(theme.textSecondaryColor)
                Text(value)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundColor(theme.textPrimaryColor)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
