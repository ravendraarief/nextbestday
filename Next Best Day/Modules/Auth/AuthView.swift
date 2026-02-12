//
//  AuthView.swift
//  whether app
//
//  Created by arief on 12/12/2025.
//

import SwiftUI
import AuthenticationServices

struct AuthView: View {
    @ObservedObject var themeManager: ThemeManager
    @Binding var isLoggedIn: Bool
    
    @State private var email = ""
    @State private var password = ""
    @State private var isRegisterMode = false
    
    var body: some View {
        ZStack {
            themeManager.backgroundColor.edgesIgnoringSafeArea(.all)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 30) {
                    
                    // --- HEADER ---
                    VStack(spacing: 10) {
                        Text(isRegisterMode ? "JOIN THE CLUB" : "WELCOME BACK")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .kerning(3)
                            .foregroundColor(themeManager.textSecondaryColor)
                        
                        Text(isRegisterMode ? "Create an\naccount." : "Sign in to\ncontinue.")
                            .font(.system(size: 46, weight: .regular, design: .serif))
                            .foregroundColor(themeManager.textPrimaryColor)
                            .multilineTextAlignment(.center)
                            .lineSpacing(5)
                    }
                    .padding(.top, 60)
                    .padding(.bottom, 20)
                    
                    // --- FORM ---
                    VStack(spacing: 30) {
                        MinimalTextField(title: "EMAIL ADDRESS", text: $email, themeManager: themeManager)
                        MinimalTextField(title: "PASSWORD", text: $password, themeManager: themeManager, isSecure: true)
                    }
                    .padding(.horizontal, 30)
                    
                    // --- TOMBOL UTAMA (Log In / Create) ---
                    Button(action: handlePrimaryAction) {
                        Text(isRegisterMode ? "CREATE ACCOUNT" : "LOG IN")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .kerning(2)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(themeManager.textPrimaryColor)
                            .foregroundColor(themeManager.backgroundColor)
                            .cornerRadius(0)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
                    
                    // --- DIVIDER ---
                    HStack {
                        Rectangle().frame(height: 1).foregroundColor(themeManager.textSecondaryColor.opacity(0.3))
                        Text("OR")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(themeManager.textSecondaryColor)
                            .padding(.horizontal, 10)
                        Rectangle().frame(height: 1).foregroundColor(themeManager.textSecondaryColor.opacity(0.3))
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 10)
                    
                    // --- SOCIAL LOGIN SECTION ---
                    VStack(spacing: 15) {
                        
                        // 1. APPLE SIGN IN (CUSTOM DESIGN)
                        ZStack {
                            // A. Tampilan Visual (Tombol Buatan Sendiri agar Font Sama)
                            HStack(spacing: 10) {
                                Image(systemName: "apple.logo") // Icon Apple SF Symbol
                                    .font(.system(size: 20, weight: .regular)) // Ukuran Icon
                                    .offset(y: -2) // Sedikit naik biar pas
                                
                                Text("CONTINUE WITH APPLE")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced)) // FONT DISAMAKAN
                                    .kerning(1)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .overlay(
                                Rectangle()
                                    .stroke(themeManager.textPrimaryColor, lineWidth: 1)
                            )
                            .foregroundColor(themeManager.textPrimaryColor)
                            
                            // B. Tombol Asli Apple (Transparan/Invisible)
                            // Ini ditaruh DI ATAS tombol visual, menangkap klik user
                            SignInWithAppleButton(
                                .signIn,
                                onRequest: { request in
                                    request.requestedScopes = [.fullName, .email]
                                },
                                onCompletion: { result in
                                    switch result {
                                    case .success(_):
                                        print("Apple Login Success")
                                        loginSuccess()
                                    case .failure(let error):
                                        print("Error: \(error.localizedDescription)")
                                    }
                                }
                            )
                            .signInWithAppleButtonStyle(.black) // Gaya bebas, toh tidak terlihat
                            .frame(height: 50)
                            .opacity(0.02) // Hampir transparan (Trik agar tetap bisa diklik)
                        }
                        .padding(.horizontal, 30)
                        
                        // 2. GOOGLE SIGN IN
                        Button(action: {
                            print("Google Login Tapped")
                            loginSuccess()
                        }) {
                            HStack(spacing: 10) {
                                Text("G") // Placeholder Logo Google
                                    .font(.system(size: 20, weight: .bold, design: .serif))
                                
                                Text("CONTINUE WITH GOOGLE")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced)) // FONT REFERENCE
                                    .kerning(1)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .overlay(
                                Rectangle()
                                    .stroke(themeManager.textPrimaryColor, lineWidth: 1)
                            )
                            .foregroundColor(themeManager.textPrimaryColor)
                        }
                        .padding(.horizontal, 30)
                    }
                    
                    Spacer(minLength: 40)
                    
                    // --- FOOTER TOGGLE ---
                    Button(action: {
                        withAnimation { isRegisterMode.toggle() }
                    }) {
                        HStack(spacing: 5) {
                            Text(isRegisterMode ? "Already have an account?" : "Don't have an account?")
                                .foregroundColor(themeManager.textSecondaryColor)
                                .font(.system(size: 14))
                            
                            Text(isRegisterMode ? "Log In" : "Sign Up")
                                .foregroundColor(themeManager.textPrimaryColor)
                                .font(.system(size: 14, weight: .bold))
                                .underline()
                        }
                    }
                    .padding(.bottom, 50)
                }
            }
        }
    }
    
    // --- KOMPONEN KUSTOM: Minimalist TextField ---
    // Taruh ini di bagian paling bawah file AuthView.swift

    struct MinimalTextField: View {
        var title: String
        @Binding var text: String
        var themeManager: ThemeManager
        var isSecure: Bool = false
        
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                // Label Kecil di atas
                Text(title)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .kerning(1)
                    .foregroundColor(themeManager.textSecondaryColor)
                
                // Input Field
                if isSecure {
                    SecureField("", text: $text)
                        .font(.system(size: 18, weight: .medium, design: .serif))
                        .foregroundColor(themeManager.textPrimaryColor)
                        .accentColor(themeManager.textPrimaryColor) // Warna kursor
                } else {
                    TextField("", text: $text)
                        .font(.system(size: 18, weight: .medium, design: .serif))
                        .foregroundColor(themeManager.textPrimaryColor)
                        .accentColor(themeManager.textPrimaryColor)
                        // Mematikan autocapitalization untuk email
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                }
                
                // Garis Bawah (Underline Style)
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(themeManager.textPrimaryColor.opacity(0.4))
            }
        }
    }
    
    // --- FUNGSI LOGIC ---
    func handlePrimaryAction() {
        print("Email: \(email) - Password: \(password)")
        loginSuccess()
    }
    
    func loginSuccess() {
        withAnimation(.easeInOut(duration: 0.5)) {
            isLoggedIn = true
        }
    }
}

// Komponen MinimalTextField dan Preview tetap sama seperti sebelumnya...
// Pastikan struct MinimalTextField ada di file ini atau file terpisah.
