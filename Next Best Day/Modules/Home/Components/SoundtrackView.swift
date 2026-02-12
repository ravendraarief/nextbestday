//
//  SoundtrackView.swift
//  whether app
//
//  Created by arief on 16/12/2025.
//

import SwiftUI

struct SoundtrackView: View {
    // DATA INPUT (Bisa dari Supabase nanti)
    var title: String
    var artist: String
    var coverColor: Color = .orange // Placeholder warna cover
    
    @ObservedObject var themeManager: ThemeManager
    
    // Action saat diklik (Buka Spotify)
    var onPlayTapped: () -> Void
    
    var body: some View {
        Button(action: {
            onPlayTapped()
        }) {
            HStack(spacing: 15) {
                // 1. COVER ART (Placeholder Gaya Vinyl/Album)
                ZStack {
                    Rectangle()
                        .fill(coverColor.opacity(0.8))
                    
                    Image(systemName: "music.note")
                        .foregroundColor(.white)
                        .font(.system(size: 20))
                }
                .frame(width: 48, height: 48)
                .cornerRadius(6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(themeManager.textSecondaryColor.opacity(0.2), lineWidth: 1)
                )
                
                // 2. INFO LAGU
                VStack(alignment: .leading, spacing: 4) {
                    Text("SOUNDTRACK OF THE DAY")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(themeManager.textSecondaryColor)
                        .kerning(1)
                    
                    Text(title)
                        .font(.system(size: 16, weight: .regular, design: .serif)) // Serif agar elegan
                        .foregroundColor(themeManager.textPrimaryColor)
                        .lineLimit(1)
                    
                    Text(artist)
                        .font(.system(size: 12, weight: .regular, design: .default))
                        .foregroundColor(themeManager.textSecondaryColor)
                        .lineLimit(1)
                }
                
                Spacer()
                
                // 3. PLAY ICON (Minimalis)
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(themeManager.textPrimaryColor.opacity(0.8))
            }
            .padding(12)
            // BACKGROUND STYLE (Mirip Bubble Chat tapi kotak)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(themeManager.textPrimaryColor.opacity(0.03)) // Tint sangat tipis
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(themeManager.textPrimaryColor.opacity(0.1), lineWidth: 1) // Border tipis
            )
        }
    }
}

// Preview
#Preview {
    ZStack {
        Color.white.edgesIgnoringSafeArea(.all)
        SoundtrackView(
            title: "Walking On Sunshine",
            artist: "Katrina & The Waves",
            themeManager: ThemeManager(),
            onPlayTapped: {}
        )
        .padding()
    }
}
