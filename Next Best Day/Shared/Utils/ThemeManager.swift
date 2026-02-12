import SwiftUI
import Combine

// --- 1. EXTENSION HEX COLOR (Wajib ada untuk kode warna di bawah) ---
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// --- 2. ENUM TEMA ---
enum AppTheme: String, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case sepia = "Sepia"
}

// --- 3. CLASS THEME MANAGER ---
class ThemeManager: ObservableObject {
    @AppStorage("selectedTheme") var currentThemeRaw: String = AppTheme.light.rawValue {
        didSet { updateTheme() }
    }
    
    @Published var currentTheme: AppTheme = .light
    
    init() {
        self.currentTheme = AppTheme(rawValue: currentThemeRaw) ?? .light
    }
    
    func setTheme(_ theme: AppTheme) {
        currentThemeRaw = theme.rawValue
    }
    
    private func updateTheme() {
        if let newTheme = AppTheme(rawValue: currentThemeRaw) {
            currentTheme = newTheme
        }
    }
    
    // --- PALET WARNA (YANG HILANG TADI) ---
    
    // 1. Background Utama Aplikasi (Kanvas)
    var backgroundColor: Color {
        switch currentTheme {
        case .light:
            return Color(hex: "F2F2F7") // Abu Muda (Paper Look)
        case .dark:
            return Color(hex: "1C1C1E") // Abu Gelap Premium
        case .sepia:
            return Color(hex: "FDFBF7") // Kertas Tua
        }
    }
    
    // 2. Background Kartu / Widget (INI YANG MENYEBABKAN ERROR)
    var cardBackgroundColor: Color {
        switch currentTheme {
        case .light:
            return Color.white // Putih bersih di atas abu muda
        case .dark:
            return Color(hex: "2C2C2E") // Abu sedikit lebih terang dari background
        case .sepia:
            return Color(hex: "F4ECD8")
        }
    }
    
    // 3. Teks Utama
    var textPrimaryColor: Color {
        switch currentTheme {
        case .light: return Color.black
        case .dark: return Color.white
        case .sepia: return Color(hex: "4A3B2A")
        }
    }
    
    // 4. Teks Sekunder
    var textSecondaryColor: Color {
        switch currentTheme {
        case .light: return Color.gray
        case .dark: return Color(hex: "8E8E93")
        case .sepia: return Color(hex: "8C7B65")
        }
    }
    
    var shouldInvertAvatar: Bool {
        return currentTheme == .dark
    }
}
