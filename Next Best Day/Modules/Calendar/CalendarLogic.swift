import Foundation
import Combine

// Model Data Sederhana
struct DayForecast: Identifiable {
    let id = UUID()
    let date: Date
    let condition: String // "Sun", "Rain", "Cloud"
    let tempHigh: Int
    let tempLow: Int
    
    var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE" // MON, TUE
        return formatter.string(from: date).uppercased()
    }
    
    var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
}

// ViewModel Penghasil Data Palsu
class CalendarViewModel: ObservableObject {
    @Published var upcomingDays: [DayForecast] = []
    
    init() {
        generateMockData()
    }
    
    func generateMockData() {
        let today = Date()
        var days: [DayForecast] = []
        
        // Pola cuaca acak
        let conditions = ["Rain", "Sun", "Cloud", "Wind", "Sun", "Rain", "Sun"]
        
        // Buat data untuk 7 hari ke depan
        for i in 0..<7 {
            if let nextDate = Calendar.current.date(byAdding: .day, value: i, to: today) {
                let mockCondition = conditions[i % conditions.count]
                days.append(DayForecast(
                    date: nextDate,
                    condition: mockCondition,
                    tempHigh: Int.random(in: 28...32),
                    tempLow: Int.random(in: 22...25)
                ))
            }
        }
        self.upcomingDays = days
    }
}
