//
//  NotificationManager.swift
//  whether app
//
//  Created by arief on 16/12/2025.
//

import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager() // Singleton
    
    // 1. MINTA IZIN (Request Permission)
    func requestAuthorization() {
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        
        UNUserNotificationCenter.current().requestAuthorization(options: options) { success, error in
            if let error = error {
                print("Error: \(error.localizedDescription)")
            } else {
                print("Permission Granted: \(success)")
            }
        }
    }
    
    // 2. JADWALKAN NOTIFIKASI (Testing: Muncul dalam 5 detik)
    func scheduleTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Weather Check 🌤️"
        content.body = "Don't forget to check the weather before you leave!"
        content.sound = .default
        
        // Trigger: 5 detik dari sekarang
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "test_notification",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    // 3. JADWALKAN HARIAN (Contoh: Jam 07:00 Pagi)
    func scheduleDailyBriefing(hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Good Morning!"
        content.body = "See today's outfit recommendation and soundtrack."
        content.sound = .default
        
        // Trigger: Berdasarkan komponen tanggal (Jam & Menit)
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "daily_briefing",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Gagal menjadwalkan: \(error)")
            } else {
                print("Notifikasi dijadwalkan setiap jam \(hour):\(minute)")
            }
        }
    }
    
    // Hapus semua jadwal (Opsional: dipakai saat user matikan fitur di setting)
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
