//
//  RecommendationColumn.swift
//  whether app
//
//  Created by arief on 13/12/2025.
//

import SwiftUI

struct RecommendationColumn: View {
    // Input Data
    var title: String        // Contoh: "WEAR"
    var items: [String]      // Contoh: ["T-Shirt", "Sunglasses"]
    
    // Tema untuk pewarnaan
    @ObservedObject var themeManager: ThemeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            
            // 1. JUDUL KOLOM (Kecil & Monospaced)
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(themeManager.textSecondaryColor)
                .kerning(1) // Jarak antar huruf
            
            // 2. DAFTAR ITEM (Lebih Besar & Serif)
            VStack(alignment: .leading, spacing: 8) {
                if items.isEmpty {
                    // Fallback jika tidak ada rekomendasi
                    Text("-")
                        .font(.system(size: 18, weight: .medium, design: .serif))
                        .foregroundColor(themeManager.textPrimaryColor.opacity(0.5))
                } else {
                    ForEach(items, id: \.self) { item in
                        Text(item)
                            .font(.system(size: 18, weight: .medium, design: .serif))
                            .foregroundColor(themeManager.textPrimaryColor)
                            // Agar teks panjang tidak terpotong (turun ke bawah)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        // Agar kolom ini mengambil lebar secukupnya tapi rata kiri
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

