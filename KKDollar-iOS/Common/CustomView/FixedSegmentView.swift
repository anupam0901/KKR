//
//  FixedSegmentView.swift
//  KKDollar-iOS
//
//  Created by Brilliant Dev on 29/7/24.
//

import Foundation
import SwiftUI

struct FixedSegmentView: View {
    @Binding var index: Int
    var items: [String]
    var unselectBg: Color = .unselectedFixTabBg
    var action: ((Int) -> Void)?
    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<items.count, id: \.self) { i in
                Button {
                    action?(i)
                    index = i
                } label: {
                    CustomText(items[i].capitalized,
                               textColor: i == index ? Color.white : Color.unselectedFixTabText,
                               font: i == index ? .interBold(size: 14) : .interMedium(size: 14),
                               align: .center)
                    .padding(.horizontal, 15)
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: .infinity)
                    .background(i == index ? Color.main : unselectBg)
                    .cornerRadius(30)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .frame(height: 45)
        .padding(.horizontal, Dimens.largePadding)
    }
}
