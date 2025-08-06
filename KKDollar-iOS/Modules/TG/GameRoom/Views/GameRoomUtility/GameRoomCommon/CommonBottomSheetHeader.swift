//
//  CommonBottomSheetHeader.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 24/06/25.
//

import SwiftUI

struct CommonBottomSheetHeader: View {
    var title: String
    var leadingIcon: ImageResource?
    var trailingIcon: ImageResource = .crossWithoutBg
    var leftIconAction: () -> Void
    var rightIconAction: () -> Void
    var body: some View {
        HStack {
            if let icon = leadingIcon {
                Button {
                    leftIconAction()
                } label: {
                    Image(icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 27, height: 27)
                }
                Spacer()
            }
            CustomText(title, textColor: .goldenOutline, font: .interMedium(size: 20))
            Spacer()
            Button {
                rightIconAction()
            } label: {
                Image(trailingIcon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 27, height: 27)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
    }
}
