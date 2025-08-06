//
//  TextSwiftUI.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 12/08/24.
//

import SwiftUI

struct TextSwiftUI: View {
    
    var title: String
    var size: CGFloat = 12
    var color: Color = .black// .commonText
    var weight: Font.Weight = .regular
    var textAlignment: TextAlignment = .leading
    var lineLimit: Int?
    var fontName: String = "Inter-Regular"
    var isUnderline: Bool = false
    var underLineColor: Color = Color.main
    var body: some View {
        Text(title)
            .foregroundColor(color)
            .underline(isUnderline, color: underLineColor)
            .font(
                .custom(fontName, size: size)
                .weight(weight))
            .multilineTextAlignment(textAlignment)
        
            .lineLimit(lineLimit)
    }
    
}
