//
//  BetChipsButtonView.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 6/28/25.
//
import SwiftUI

struct BetChipsButtonView: View {
    var totalHeight: CGFloat = UIScreen.main.bounds.height * 0.12 * 0.45 // * 45% of the chip view
    var totalWidth: CGFloat?
    let btnNameFont: Font = .interSemiBold(size: 12)
    let btnName: String
    let btnImage: ImageResource
    let btnBg: ImageResource
    var isDisable: Bool = false
    var action: () -> Void
    var body: some View {
        if !isDisable {
            Button(action: {
                action()
            }, label: {
                buttonView
            })
        } else {
            buttonView
        }
    }
    
    var buttonView: some View {
        ZStack(alignment: .center) {            
            Image(btnBg)
                .resizable()
                .scaledToFill()
                .frame(minWidth: 0, maxWidth: totalWidth)
                .frame(height: totalHeight)
            
            HStack(alignment: .center, spacing: 6) {
                Image(btnImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22).opacity(isDisable ? 0.5 : 1.0)

                CustomText(btnName, textColor: isDisable ? .white.opacity(0.5) : .white, font: btnNameFont)
            }
            .offset(y: -totalHeight * 0.02) // move up 2% of total height
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(maxWidth: totalWidth)
        .frame(height: totalHeight)
        .padding(.horizontal, 6)
    }
}
