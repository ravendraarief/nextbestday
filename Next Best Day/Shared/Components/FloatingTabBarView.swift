//
//  FloatingTabBarView.swift
//  whether app
//
//  Created by arief on 18/12/2025.
//

import SwiftUI

// [PERBAIKAN] Ganti nama dari 'Tab' ke 'AppTab' untuk hindari bentrok
enum AppTab: String, CaseIterable {
    case home = "Home"
    case forecast = "Forecast"
    case account = "Profile"
    
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .forecast: return "calendar"
        case .account: return "person.fill"
        }
    }
}

struct FloatingTabBarView: View {
    // [PERBAIKAN] Gunakan AppTab di sini
    @Binding var selectedTab: AppTab
    @Namespace private var animation
    @Environment(\.colorScheme) var scheme
    
    var body: some View {
        HStack(spacing: 12) {
            
            // [PERBAIKAN] Loop menggunakan AppTab
            ForEach(AppTab.allCases, id: \.rawValue) { tab in
                Button(action: {
                    withAnimation(.interpolatingSpring(stiffness: 170, damping: 15)) {
                        selectedTab = tab
                    }
                    let generator = UIImpactFeedbackGenerator(style: .soft)
                    generator.impactOccurred()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 20, weight: .medium))
                            .scaleEffect(selectedTab == tab ? 1.0 : 0.9)
                        
                        if selectedTab == tab {
                            Text(tab.rawValue)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .fixedSize()
                                .transition(.scale.combined(with: .opacity))
                                .lineLimit(1)
                        }
                    }
                    .foregroundColor(
                        selectedTab == tab
                        ? (scheme == .dark ? .black : .white)
                        : .primary.opacity(0.6)
                    )
                    .padding(.vertical, 12)
                    .padding(.horizontal, selectedTab == tab ? 20 : 12)
                    .background(
                        ZStack {
                            if selectedTab == tab {
                                Capsule()
                                    .fill(Color.primary)
                                    .matchedGeometryEffect(id: "TabBackground", in: animation)
                                    .shadow(color: Color.primary.opacity(0.3), radius: 5, x: 0, y: 5)
                            } else {
                                Circle()
                                    .fill(.ultraThinMaterial)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
                                    )
                            }
                        }
                    )
                }
            }
        }
        .padding(10)
        .background(
            ZStack {
                Capsule()
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, scheme)
                
                Capsule()
                    .fill(Color.white.opacity(scheme == .dark ? 0.05 : 0.2))
            }
        )
        .overlay(
            Capsule()
                .stroke(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.6),
                            .white.opacity(0.1),
                            .white.opacity(0.05)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 10)
        .padding(.horizontal, 20)
    }
}

#Preview {
    ZStack {
        Color.gray.ignoresSafeArea()
        VStack {
            Spacer()
            // [PERBAIKAN] Update preview juga
            FloatingTabBarView(selectedTab: .constant(.home))
                .padding(.bottom, 50)
        }
    }
}
