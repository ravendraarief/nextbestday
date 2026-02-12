//
//  AvatarView.swift
//  whether app
//
//  Created by arief on 15/12/2025.
//

import SwiftUI

struct AvatarView: View {
    // 1. Parameter agar ukuran bisa diatur dari luar
    var size: CGFloat = 40
    var imageName: String? = nil // Opsional, jika nil pakai placeholder
    
    var body: some View {
        // Logika: Cek apakah ada gambar user? Jika tidak, pakai placeholder aset.
        if let name = imageName {
            Image(name)
                .resizable()
                .scaledToFill() // Agar gambar tidak gepeng
                .frame(width: size, height: size)
                .clipShape(Circle()) // Potong jadi bulat
                .overlay(
                    Circle().stroke(Color.gray.opacity(0.2), lineWidth: 1) // Border tipis elegan
                )
        } else {
            // Tampilan Default (Placeholder)
            Image("avatar-placeholder") // Sesuai nama di Assets.xcassets
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .background(Color.gray.opacity(0.1)) // Background abu lembut
                .clipShape(Circle())
        }
    }
}

// Preview untuk memudahkan Anda melihat hasil tanpa run simulator
#Preview {
    VStack(spacing: 20) {
        AvatarView(size: 40) // Ukuran kecil (Header)
        AvatarView(size: 100) // Ukuran besar (Profile Page)
    }
}
