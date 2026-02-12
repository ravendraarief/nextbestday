//
//  ProfileView.swift
//  whether app
//
//  Created by arief on 13/12/2025.
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var themeManager: ThemeManager
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = true
    @State private var showLogoutAlert = false
    
    var body: some View {
        ZStack {
            themeManager.backgroundColor.edgesIgnoringSafeArea(.all)
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 30) {
                    
                    // --- 1. HEADER BARU (Dengan Tombol Power) ---
                    HStack(alignment: .top) { // Align top agar sejajar dengan teks atas
                        
                        // Kiri: Judul Halaman
                        VStack(alignment: .leading, spacing: 5) {
                            Text("MEMBERSHIP")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .kerning(2)
                                .foregroundColor(themeManager.textSecondaryColor)
                            
                            Text("Account\nSettings")
                                .font(.system(size: 40, weight: .regular, design: .serif))
                                .foregroundColor(themeManager.textPrimaryColor)
                                .lineSpacing(5)
                        }
                        
                        Spacer() // Mendorong tombol ke kanan mentok
                        
                        // Kanan: Tombol Logout (Icon Power)
                        Button(action: {
                            showLogoutAlert = true
                        }) {
                            Image(systemName: "power") // Icon Power
                                .font(.system(size: 24, weight: .bold)) // Ukuran pas
                                .foregroundColor(themeManager.textPrimaryColor) // Warna mengikuti tema
                                .padding(10) // Area sentuh lebih luas
                                .background(themeManager.textSecondaryColor.opacity(0.1)) // Lingkaran tipis (opsional)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 40)
                    
                    Divider().background(themeManager.textSecondaryColor.opacity(0.3))
                    
                    // --- 2. USER INFO (Tetap Sama) ---
                    HStack(spacing: 20) {
                        Circle()
                            .fill(themeManager.textPrimaryColor)
                            .frame(width: 60, height: 60)
                            .overlay(Text("JD").font(.system(size: 20, weight: .bold, design: .monospaced)).foregroundColor(themeManager.backgroundColor))
                        VStack(alignment: .leading, spacing: 5) {
                            Text("John Doe").font(.system(size: 20, weight: .medium, design: .serif)).foregroundColor(themeManager.textPrimaryColor)
                            Text("johndoe@email.com").font(.system(size: 14, design: .monospaced)).foregroundColor(themeManager.textSecondaryColor)
                        }
                    }
                    .padding(.vertical, 10)
                    
                    // --- 3. SETTINGS LIST (Tetap Sama) ---
                    VStack(spacing: 0) {
                        
                        // Menu Appearance (Compact)
                        Menu {
                            ForEach(AppTheme.allCases, id: \.self) { theme in
                                Button(action: { themeManager.setTheme(theme) }) {
                                    HStack {
                                        Text(theme.rawValue)
                                        if themeManager.currentTheme == theme { Image(systemName: "checkmark") }
                                    }
                                }
                            }
                        } label: {
                            VStack {
                                HStack {
                                    Text("Appearance")
                                        .font(.system(size: 16, weight: .regular, design: .serif))
                                        .foregroundColor(themeManager.textPrimaryColor)
                                    Spacer()
                                    Text(themeManager.currentTheme.rawValue)
                                        .font(.system(size: 14, design: .monospaced))
                                        .foregroundColor(themeManager.textSecondaryColor)
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(themeManager.textPrimaryColor)
                                        .padding(.leading, 5)
                                }
                                .padding(.vertical, 20)
                                .contentShape(Rectangle())
                                Divider().background(themeManager.textSecondaryColor.opacity(0.2))
                            }
                        }
                        
                        SettingRow(title: "Units", value: "Celsius", themeManager: themeManager)
                        SettingRow(title: "Notifications", value: "Daily", themeManager: themeManager)
                    }
                    
                    Spacer()
                    
                    // --- 4. FOOTER KOSONG (Tombol lama sudah dihapus) ---
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 50)
            }
            // --- 5. PINDAHKAN ALERT KESINI (Menempel di ZStack) ---
            .alert(isPresented: $showLogoutAlert) {
                Alert(
                    title: Text("Log Out"),
                    message: Text("Are you sure you want to exit?"),
                    primaryButton: .destructive(Text("Log Out")) { withAnimation { isLoggedIn = false } },
                    secondaryButton: .cancel()
                )
            }
        }
    }
}
// --- SUBVIEW: Setting Row ---
struct SettingRow: View {
    var title: String
    var value: String
    
    // PERBAIKAN: Tambahkan @ObservedObject
    // Agar komponen ini ikut me-refresh diri saat tema berubah
    @ObservedObject var themeManager: ThemeManager
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .regular, design: .serif))
                    // Pastikan warna diambil dari themeManager
                    .foregroundColor(themeManager.textPrimaryColor)
                
                Spacer()
                
                Text(value)
                    .font(.system(size: 14, design: .monospaced))
                    // Pastikan warna diambil dari themeManager
                    .foregroundColor(themeManager.textSecondaryColor)
            }
            .padding(.vertical, 20)
            .contentShape(Rectangle()) // Agar area kosong bisa diklik
            
            // Garis Divider juga harus ikut berubah warna
            Divider()
                .background(themeManager.textSecondaryColor.opacity(0.2))
        }
    }
}
