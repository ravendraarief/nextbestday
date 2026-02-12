import SwiftUI

struct WeatherCalendarView: View {
    @ObservedObject var themeManager: ThemeManager
    
    // Kita panggil ViewModel yang sama agar tidak perlu request ulang
    // (Idealnya di project besar pakai EnvironmentObject, tapi ini cukup)
    @ObservedObject var vm: HomeViewModel
    
    var body: some View {
        ZStack {
            themeManager.backgroundColor.edgesIgnoringSafeArea(.all)
            
            VStack(alignment: .leading) {
                // HEADER
                VStack(alignment: .leading, spacing: 5) {
                    Text("NEXT 7 DAYS")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .kerning(2)
                        .foregroundColor(themeManager.textSecondaryColor)
                    
                    Text("Forecast")
                        .font(.system(size: 40, weight: .regular, design: .serif))
                        .foregroundColor(themeManager.textPrimaryColor)
                }
                .padding(.top, 40)
                .padding(.horizontal, 24)
                
                Divider()
                    .background(themeManager.textSecondaryColor.opacity(0.3))
                    .padding(.top, 20)
                
                // CONTENT
                if vm.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if vm.weeklyForecast.isEmpty {
                    Spacer()
                    Text("Loading Forecast...")
                        .font(.caption)
                        .foregroundColor(themeManager.textSecondaryColor)
                    Spacer()
                } else {
                    // LIST FORECAST
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            ForEach(vm.weeklyForecast) { day in
                                ForecastRow(item: day, themeManager: themeManager)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 50)
                    }
                }
            }
        }
        .onAppear {
            vm.loadData() // Load data saat halaman dibuka
        }
    }
}

// --- SUBVIEW: BARIS FORECAST ---
struct ForecastRow: View {
    let item: DailyForecastItem
    let themeManager: ThemeManager
    
    var body: some View {
        HStack {
            // 1. Hari (MON, TUE)
            Text(item.dayName)
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundColor(themeManager.textPrimaryColor)
                .frame(width: 50, alignment: .leading)
            
            Spacer()
            
            // 2. Icon Cuaca
            Image(systemName: item.symbolName)
                .font(.title3)
                .foregroundColor(themeManager.textPrimaryColor)
                .frame(width: 40)
            
            Spacer()
            
            // 3. Suhu (Low / High)
            HStack(spacing: 15) {
                Text(item.lowTemp)
                    .font(.system(size: 16, design: .monospaced))
                    .foregroundColor(themeManager.textSecondaryColor)
                
                Text(item.highTemp)
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(themeManager.textPrimaryColor)
            }
            .frame(width: 80, alignment: .trailing)
        }
        .padding(.vertical, 25)
        
        // Garis pemisah aesthetic
        Divider().background(themeManager.textSecondaryColor.opacity(0.2))
    }
}
