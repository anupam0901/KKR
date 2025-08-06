//
//  VerticalGradientButton.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/4/24.
//

import SwiftUI

struct VerticalGradientButton: View {
    var title: String
    var icon: ImageResource
    var action: () -> Void
    var body: some View {
        Button {
            action()
        } label: {
            VStack(spacing: 10) {
                ZStack {
                    Color.mainLinearGradient
                        .frame(width: 55, height: 55)
                        .cornerRadius(16)
                    Image(icon)
                        .resizable()
                        .frame(width: 30, height: 30)
                }
                CustomText(title)
                Spacer(minLength: 0)
            }
        }
    }
}
