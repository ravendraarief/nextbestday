import SwiftUI

struct RootView: View {
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding: Bool = false
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    
    @StateObject private var themeManager = ThemeManager()
    
    // 1. VIEW MODEL (Pusat Data)
    @StateObject private var weatherVM = HomeViewModel()
    
    // 2. GANTI STATE DARI 'Tab' KE 'AppTab'
    // [PERBAIKAN] Menggunakan AppTab untuk menghindari error bentrok nama
    @State private var selectedTab: AppTab = .home
    
    // 3. SEMBUNYIKAN TAB BAR BAWAAN IPHONE
    init() {
        UITabBar.appearance().isHidden = true
    }
    
    var body: some View {
        if !hasSeenOnboarding {
            OnboardingView(showOnboarding: $hasSeenOnboarding)
        } else {
            if !isLoggedIn {
                AuthView(themeManager: themeManager, isLoggedIn: $isLoggedIn)
            } else {
                
                // 4. GUNAKAN ZSTACK AGAR MENU BISA MELAYANG DI ATAS KONTEN
                ZStack(alignment: .bottom) {
                    
                    // --- LAYER BELAKANG: KONTEN HALAMAN ---
                    TabView(selection: $selectedTab) {
                        
                        // TAB 1: HOME
                        WeatherEditorialView(themeManager: themeManager, vm: weatherVM)
                            // [PERBAIKAN] Gunakan AppTab.home
                            .tag(AppTab.home)
                            .ignoresSafeArea(edges: .bottom)
                        
                        // TAB 2: FORECAST
                        WeatherCalendarView(themeManager: themeManager, vm: weatherVM)
                            // [PERBAIKAN] Gunakan AppTab.forecast
                            .tag(AppTab.forecast)
                            .ignoresSafeArea(edges: .bottom)
                        
                        // TAB 3: ACCOUNT
                        ProfileView(themeManager: themeManager)
                            // [PERBAIKAN] Gunakan AppTab.account
                            .tag(AppTab.account)
                            .ignoresSafeArea(edges: .bottom)
                    }
                    
                    // --- LAYER DEPAN: MENU CUSTOM MELAYANG ---
                    FloatingTabBarView(selectedTab: $selectedTab)
                        .padding(.bottom, 20) // Jarak melayang dari bawah
                        .ignoresSafeArea(.keyboard, edges: .bottom)
                }
                // Settingan Global App
                .accentColor(themeManager.textPrimaryColor)
                .preferredColorScheme(themeManager.currentTheme == .dark ? .dark : .light)
                
                // TRIGGER LOAD DATA
                .onAppear {
                    weatherVM.loadData()
                }
            }
        }
    }
}
