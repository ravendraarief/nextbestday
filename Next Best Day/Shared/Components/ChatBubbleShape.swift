//
//  ChatBubbleShape.swift
//  whether app
//
//  Created by arief on 15/12/2025.
//

import SwiftUI

struct ChatBubbleShape: Shape {
    var cornerRadius: CGFloat = 12
    var tailHeight: CGFloat = 10
    var tailOffset: CGFloat = 20

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        path.move(to: CGPoint(x: tailHeight + cornerRadius, y: 0))
        path.addLine(to: CGPoint(x: width - cornerRadius, y: 0))
        path.addArc(center: CGPoint(x: width - cornerRadius, y: cornerRadius), radius: cornerRadius, startAngle: Angle(degrees: -90), endAngle: Angle(degrees: 0), clockwise: false)
        path.addLine(to: CGPoint(x: width, y: height - cornerRadius))
        path.addArc(center: CGPoint(x: width - cornerRadius, y: height - cornerRadius), radius: cornerRadius, startAngle: Angle(degrees: 0), endAngle: Angle(degrees: 90), clockwise: false)
        path.addLine(to: CGPoint(x: tailHeight + cornerRadius, y: height))
        path.addArc(center: CGPoint(x: tailHeight + cornerRadius, y: height - cornerRadius), radius: cornerRadius, startAngle: Angle(degrees: 90), endAngle: Angle(degrees: 180), clockwise: false)
        path.addLine(to: CGPoint(x: tailHeight, y: tailOffset + tailHeight))
        path.addLine(to: CGPoint(x: 0, y: tailOffset + (tailHeight / 2)))
        path.addLine(to: CGPoint(x: tailHeight, y: tailOffset))
        path.closeSubpath()
        return path
    }
}
