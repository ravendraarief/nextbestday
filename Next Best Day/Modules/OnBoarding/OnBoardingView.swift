//
//  OnBoardingView.swift
//  whether app
//
//  Created by arief on 13/12/2025.
//

import SwiftUI

struct OnboardingView: View {
    // Binding untuk memberitahu ContentView bahwa onboarding selesai
    @Binding var showOnboarding: Bool
    
    // State untuk halaman aktif (0, 1, 2)
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            // Background
            Color.white // Atau sesuaikan dengan ThemeManager jika mau
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                // === TAB VIEW (Konten Slide) ===
                TabView(selection: $currentPage) {
                    
                    // SLIDE 1: Intro
                    OnboardingPage(
                        imageName: "sparkles",
                        title: "CONTEXT",
                        description: "Weather is not just data.\nIt is the context of your day."
                    )
                    .tag(0)
                    
                    // SLIDE 2: Features
                    OnboardingPage(
                        imageName: "tshirt",
                        title: "PREPARED",
                        description: "Know exactly what to wear\nand what to bring, instantly."
                    )
                    .tag(1)
                    
                    // SLIDE 3: Location & Finish
                    OnboardingPage(
                        imageName: "location.circle",
                        title: "LOCALIZED",
                        description: "Precise forecast for your\nexact location."
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never)) // Hilangkan titik default Apple
                .animation(.easeInOut, value: currentPage)
                
                // === CONTROLS BAWAH ===
                VStack(spacing: 20) {
                    
                    // Indikator Halaman (Titik-titik Custom)
                    HStack(spacing: 8) {
                        ForEach(0..<3) { index in
                            Circle()
                                .fill(currentPage == index ? Color.black : Color.gray.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .scaleEffect(currentPage == index ? 1.2 : 1.0)
                                .animation(.spring(), value: currentPage)
                        }
                    }
                    .padding(.bottom, 10)
                    
                    // Tombol Action
                    // Tombol Action
                                        Button(action: {
                                            withAnimation {
                                                if currentPage < 2 {
                                                    currentPage += 1
                                                } else {
                                                    // PERBAIKAN DI SINI:
                                                    // Ubah status menjadi TRUE (Artinya user SUDAH selesai onboarding)
                                                    // Sehingga ContentView akan menyembunyikan halaman ini.
                                                    showOnboarding = true
                                                }
                                            }
                                        }) {
                                            Text(currentPage == 2 ? "GET STARTED" : "NEXT")
                                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                                .kerning(2)
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 16)
                                                .background(Color.black)
                                                .foregroundColor(.white)
                                                .cornerRadius(0)
                                        }
                                        .padding(.horizontal, 30)
                }
                .padding(.bottom, 50)
            }
        }
    }
}

// --- SUBVIEW UNTUK ISI HALAMAN ---
struct OnboardingPage: View {
    var imageName: String
    var title: String
    var description: String
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            // Ikon Besar
            Image(systemName: imageName)
                .font(.system(size: 80, weight: .light))
                .foregroundColor(.black)
                .padding(.bottom, 20)
            
            // Judul (Serif Besar)
            Text(title)
                .font(.system(size: 42, weight: .regular, design: .serif))
                .tracking(2) // Spasi antar huruf
                .foregroundColor(.black)
            
            // Deskripsi (Monospace)
            Text(description)
                .font(.system(size: 14, design: .monospaced))
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .foregroundColor(.gray)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}
