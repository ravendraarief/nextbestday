//
//  DynamicAvatarView.swift
//  whether app
//
//  Created by arief on 15/12/2025.
//

import SwiftUI

struct DynamicAvatarView: View {
    var headImage: String
    var weatherCondition: String
    @Environment(\.colorScheme) var colorScheme
    
    private var bodyImage: String {
        // Cek lagi nama file di Assets Anda! Pastikan "body_cloudy" benar-benar ada.
        let weather = weatherCondition.lowercased()
        if weather.contains("rain") { return "Rainy" }
        if weather.contains("clear") || weather.contains("sun") { return "sunny" }
        if weather.contains("cloud") { return "Windy" } // <--- Pastikan file ini ada!
        return "body_default"
    }
    
    var body: some View {
        ZStack(alignment: .top) { // 1. ALIGNMENT TOP (Rata Atas)
            
            // LAYER 1: BODY
            Image(bodyImage)
                .resizable()
                .scaledToFit()
                .frame(height: 200) // 2. TENTUKAN TINGGI BADAN
                .padding(.top, 50)  // 3. TURUNKAN BADAN DIKIT
                
            
            // LAYER 2: HEAD
            Image(headImage)
                .resizable()
                .scaledToFit()
                .frame(width: 90)  // 4. KUNCI LEBAR KEPALA (Jangan biarkan dia membesar sendiri)
                .offset(y: 48)
                .offset(x: 10)
            // 5. GESER KEPALA (Atur angka ini sampai pas di leher)
                
        }
        // 2. TAMBAHKAN BACKGROUND KONDISIONAL INI DI LUAR ZSTACK
                .background(
                    // Jika Dark Mode, pakai Lingkaran Putih Transparan. Jika Light Mode, pakai Clear.
                    colorScheme == .dark ?
                    Circle()
                        .fill(Color.white.opacity(0.2)) // Opacity 0.2 agar tidak terlalu mencolok
                        .frame(width: 220, height: 220) // Ukuran sedikit lebih besar dari avatar
                        .blur(radius: 20) // Efek blur agar terlihat seperti "cahaya" (opsional)
                    : nil
                )
            
    }
}
