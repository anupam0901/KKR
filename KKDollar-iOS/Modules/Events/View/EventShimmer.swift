//
//  EventShimmer.swift
//  KKDollar-iOS
//
//  Created by lyborey on 2/9/24.
//

import SwiftUI

struct EventShimmer: View {
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 7) {
                ShimmerView()
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Dimens.largePadding)
                    .frame(height: (UIScreen.screenWidth-32)/3)
                    .padding(.top, 7)
                ShimmerView()
                    .frame(maxWidth: .infinity)
                    .frame(height: 35)
                    .padding(.horizontal, Dimens.largePadding)
                VStack(spacing: Dimens.gaps) {
                    HStack {
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                    }
                    .padding(.horizontal, Dimens.largePadding)
                    HStack(spacing: Dimens.mediumPadding) {
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                    }
                    .padding(.horizontal, Dimens.largePadding)
                    HStack(spacing: Dimens.mediumPadding) {
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                        ShimmerView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                    }
                    .padding(.horizontal, Dimens.largePadding)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
            .clipped()
        }
    }
}
