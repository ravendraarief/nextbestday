//
//  HealthManager.swift
//  whether app
//
//  Created by arief on 17/12/2025.
//

import Foundation
import HealthKit
import UIKit // Perlu UIKit untuk mendeteksi state aplikasi
import Combine

class HealthManager: ObservableObject {
    static let shared = HealthManager()
    
    let healthStore = HKHealthStore()
    
    @Published var todaySteps: Int = 0
    
    // Timer untuk update otomatis (opsional, biar realtime)
    var timer: Timer?
    
    init() {
        // 1. Dengarkan Perubahan Hari (Reset jam 00:00)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(dayChanged),
            name: .NSCalendarDayChanged, // Notifikasi sistem saat tanggal berubah
            object: nil
        )
        
        // 2. Dengarkan saat aplikasi kembali dari Background (Active)
        // Agar pas user buka app pagi-pagi, data langsung fresh
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appBecameActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }
    
    // MARK: - Handlers
    
    @objc func dayChanged() {
        print("Hari berganti! Reset langkah ke 0.")
        fetchTodaySteps() // Ini akan query dari 00:00 hari baru, jadi otomatis 0
    }
    
    @objc func appBecameActive() {
        print("Aplikasi dibuka kembali. Refresh data.")
        fetchTodaySteps()
    }
    
    // MARK: - HealthKit Logic
    
    func requestAuthorization() {
        // ... (Kode sama seperti sebelumnya) ...
        let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        healthStore.requestAuthorization(toShare: nil, read: [stepType]) { success, _ in
            if success { self.fetchTodaySteps() }
        }
    }
    
    func fetchTodaySteps() {
        guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }
        
        let now = Date()
        // KUNCI RESET: startOfDay selalu mengambil jam 00:00 hari INI
        let startOfDay = Calendar.current.startOfDay(for: now)
        
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)
        
        let query = HKStatisticsQuery(
            quantityType: stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { _, result, _ in
            
            guard let result = result, let sum = result.sumQuantity() else {
                // Jika belum ada data hari ini (misal jam 00:01), set ke 0
                DispatchQueue.main.async { self.todaySteps = 0 }
                return
            }
            
            let steps = Int(sum.doubleValue(for: HKUnit.count()))
            
            DispatchQueue.main.async {
                self.todaySteps = steps
            }
        }
        
        healthStore.execute(query)
    }
}
