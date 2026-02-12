//
//  WeatherAdviceView.swift
//  whether app
//
//  Created by arief on 15/12/2025.
//

//
//  WeatherAdviceView.swift
//  whether app
//
//  Created by arief on 15/12/2025.
//

import SwiftUI

struct WeatherAdviceView: View {
    // PARAMETER INPUT
    var message: String
    var weatherCondition: String // [BARU] Info cuaca agar baju avatar sesuai
    var headAssetName: String    // [BARU] Nama file kepala
    
    @ObservedObject var themeManager: ThemeManager
    
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            
            // A. AVATAR (Menggunakan Component DynamicAvatarView)
            DynamicAvatarView(
                headImage: headAssetName,      // Oper nama kepala ke sini
                weatherCondition: weatherCondition // Oper cuaca ke sini
            )
            .frame(width: 65, height: 65) // Ukuran kecil untuk chat
            .padding(.top, 0)
            
            // B. BUBBLE CHAT
            Text(message)
                .font(.system(size: 16, weight: .regular, design: .serif))
                .foregroundColor(themeManager.textPrimaryColor)
                .lineSpacing(4)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    ChatBubbleShape(cornerRadius: 12)
                        .fill(themeManager.textPrimaryColor.opacity(0.05))
                )
                .overlay(
                    ChatBubbleShape(cornerRadius: 12)
                        .stroke(themeManager.textPrimaryColor.opacity(0.3), lineWidth: 1)
                )
                .padding(.leading, 8)
        }
    }
}
