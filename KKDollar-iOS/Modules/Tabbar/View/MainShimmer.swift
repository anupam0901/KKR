//
//  MainShimmer.swift
//  KKDollar-iOS
//
//  Created by lyborey on 29/8/24.
//

import SwiftUI

struct MainShimmer: View {
    var body: some View {
        ZStack {
            Color.commonBg
            Image(.newHomeBackground)
                .resizable()
            VStack(spacing: 0) {
                HStack {
                    ShimmerView()
                        .frame(width: 40, height: 40)
                        .clipShape(.circle)
                    Spacer()
                    ShimmerView()
                        .frame(width: 30, height: 30)
                        .clipShape(.circle)
                    ShimmerView()
                        .frame(width: 70, height: 30)
                    ShimmerView()
                        .frame(width: 70, height: 30)
                }
                .padding(.horizontal, Dimens.largePadding)
                .padding(.top, UIApplication.safeAreaTopInset)
                .background(
                    Color.headerNavBar
                        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
                )
                HomeShimmer()
                Spacer(minLength: 0)
                HStack {
                    ForEach(0..<6) { _ in
                        VStack {
                            ShimmerView()
                                .frame(width: 30, height: 30)
                            ShimmerView()
                                .frame(width: 30, height: 10)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 70)
                    }
                }
                .padding(.horizontal, Dimens.largePadding)
                .frame(height: 70)
                .background(Color.headerNavBar.ignoresSafeArea())
                .cornerRadius(16, corners: [.topLeft, .topRight])
            }
        }
        .ignoresSafeArea(edges: .top)
    }
}
