//
//  StrokeText.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/9/24.
//

import SwiftUI

struct StrokeText: View {
    let text: String
    let width: CGFloat
    let color: Color

    var body: some View {
        ZStack {
            ZStack {
                Text(text).offset(x: width, y: width)
                Text(text).offset(x: -width, y: -width)
                Text(text).offset(x: -width, y: width)
                Text(text).offset(x: width, y: -width)
            }
            .foregroundColor(color)
            Text(text)
                .foregroundStyle(Color.goldLinearGradient)
        }
        .font(.interBold(size: 18))
    }
}
