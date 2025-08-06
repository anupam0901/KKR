//
//  CustomText.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 11/08/23.
//

import SwiftUI

// MARK: - Custom text view(we are used for below the textfield as suggestion text)
struct CustomText: View {
    var title: String
    var textColor: Color
    var font: Font
    var lineLimit: Int?
    var isScaleText: Bool?
    var align: TextAlignment?
    var isUnderline: Bool
    
    init(_ title: String,
         textColor: Color = .commonText,
         font: Font = .interRegular(size: 12),
         lineLimit: Int? = nil,
         isScaleText: Bool? = true,
         align: TextAlignment? = .leading,
         isUnderline: Bool = false
    ) {
        self.title = title
        self.textColor = textColor
        self.font = font
        self.lineLimit = lineLimit
        self.isScaleText = isScaleText
        self.align = align
        self.isUnderline = isUnderline
    }
    var body: some View {
        Text(title)
            .font(font)
            .foregroundColor(textColor)
            .underline(isUnderline)
            .lineLimit(lineLimit)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(align ?? .leading)
            .minimumScaleFactor(isScaleText ?? true ? 0.5 : 1.0)
    }
}
