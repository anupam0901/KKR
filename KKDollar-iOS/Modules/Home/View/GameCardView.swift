//
//  GameCardView.swift
//  KKDollar-iOS
//
//  Created by Brilliant Dev on 23/7/24.
//

import SwiftUI

struct GameCardView: View {
    var title: String
    var url: String
    var width: CGFloat?
    var height: CGFloat
    var isSubgame: Bool = false
    
    var body: some View {
        if isSubgame {
            VStack(spacing: 5) {
                CustomImageView(
                    imageUrl: url,
                    imageSize: CGSize(width: width ?? 0, height: width ?? 0),
                    contentMode: .fill,
                    cornerRadius: Dimens.largeCornerRadius)
                .frame(width: width, height: width)
                .cornerRadius(Dimens.largeCornerRadius)
                CustomText(title, textColor: .main, font: .interBold(size: 12), lineLimit: 1)
            }
            .frame(width: width, height: height)
            .clipped()
        } else {
            ZStack(alignment: .bottomLeading) {
                CustomImageView(
                    imageUrl: url,
                    imageSize: CGSize(width: width ?? 0, height: height),
                    contentMode: .fill,
                    cornerRadius: Dimens.largeCornerRadius)
                .frame(width: width, height: height)
                CustomText(title, textColor: .white, font: .interBold(size: 14), lineLimit: 1)
                    .frame(height: 30)
                    .padding(.horizontal, Dimens.mediumPadding)
                    .background(Color.gameTitleBg)
                    .cornerRadius(Dimens.largeCornerRadius, corners: [.topRight, .bottomRight])
                    .padding(.bottom, height*0.1)
                    .shadow(color: Color.white, radius: 6, x: 3, y: 2)
            }
            .frame(width: width, height: height)
            .cornerRadius(Dimens.largeCornerRadius)
            .clipped()
        }
    }
}
