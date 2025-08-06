//
//  HomeShimmer.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/8/24.
//

import SwiftUI

struct HomeShimmer: View {
    var body: some View {
        GeometryReader { geometry in
            VStack {
                ShimmerView()
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Dimens.largePadding)
                    .frame(height: (UIScreen.screenWidth-32)/3)
                
                ShimmerView()
                    .frame(maxWidth: .infinity)
                    .frame(height: 35)
                    .padding(.horizontal, Dimens.largePadding)
                HStack {
                    ForEach(0..<5) { _ in
                        VStack {
                            ShimmerView()
                                .frame(width: 40, height: 40)
                            ShimmerView()
                                .frame(width: 40, height: 10)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 80)
                    }
                }
                .padding(.horizontal, Dimens.largePadding)
                .background(Color.categoryBg)
                .border(width: 1, edges: [.bottom], color: Color.divider)
                VStack(spacing: Dimens.gaps) {
                    HStack {
                        ShimmerView()
                            .frame(width: UIScreen.screenWidth*0.6, height: 40)
                           Spacer()
                        ShimmerView()
                            .frame(width: UIScreen.screenWidth*0.2, height: 40)
                    }.padding(.horizontal, Dimens.largePadding)
                    HStack {
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: (UIScreen.screenWidth-(Dimens.largePadding*2) - Dimens.gaps)/2)
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: (UIScreen.screenWidth-(Dimens.largePadding*2) - Dimens.gaps)/2)
                    }
                    .padding(.horizontal, Dimens.largePadding)
                    HStack {
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: (UIScreen.screenWidth-(Dimens.largePadding*2) - Dimens.gaps)/2)
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: (UIScreen.screenWidth-(Dimens.largePadding*2) - Dimens.gaps)/2)
                    }
                    .padding(.horizontal, Dimens.largePadding)
                }
            }
            .padding(.top, 7)
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
            .clipped()
        }
    }
}
