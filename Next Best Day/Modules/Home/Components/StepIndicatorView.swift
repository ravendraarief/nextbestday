//
//  StepIndicatorView.swift
//  whether app
//
//  Created by arief on 17/12/2025.
//

import SwiftUI

struct StepIndicatorView: View {
    // Input Data Langkah
    var steps: Int
    @ObservedObject var themeManager: ThemeManager
    
    // Helper untuk memformat angka (contoh: 3420 menjadi "3,420")
    private var formattedSteps: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "," // Pemisah ribuan
        return formatter.string(from: NSNumber(value: steps)) ?? "\(steps)"
    }
    
    var body: some View {
        HStack(spacing: 8) {
            // 1. Ikon (SF Symbol)
            Image(systemName: "figure.walk")
                .font(.system(size: 14, weight: .semibold))
            
            // 2. Teks Jumlah Langkah (Monospaced)
            Text("\(formattedSteps) STEPS")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .kerning(1.2) // Jarak antar huruf sedikit direnggangkan (editorial look)
        }
        // Padding di dalam badge
        .padding(.vertical, 8)
        .padding(.horizontal, 14)
        // Styling Badge (Pil / Capsule)
        .background(
            Capsule()
                // Warna latar sangat tipis (tint)
                .fill(themeManager.textSecondaryColor.opacity(0.08))
        )
        .overlay(
            Capsule()
                // Garis pinggir sangat tipis
                .stroke(themeManager.textSecondaryColor.opacity(0.2), lineWidth: 0.5)
        )
        // Warna teks dan ikon utama
        .foregroundColor(themeManager.textPrimaryColor.opacity(0.9))
    }
}

// Preview untuk melihat hasilnya
#Preview {
    ZStack {
        Color.gray.opacity(0.1).edgesIgnoringSafeArea(.all)
        StepIndicatorView(steps: 3420, themeManager: ThemeManager())
    }
}
