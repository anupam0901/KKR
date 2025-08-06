//
//  MemberShimmer.swift
//  KKDollar-iOS
//
//  Created by lyborey on 15/10/24.
//

import SwiftUI

struct MemberShimmer: View {
    var body: some View {
        HStack(spacing: Dimens.largePadding) {
            ZStack(alignment: .bottomTrailing) {
                Image(.profileDummyImg)
                    .resizable()
                    .frame(width: 75, height: 75)
                    .clipShape(.circle)
                ShimmerView()
                    .frame(width: 40, height: 12)
            }
            VStack(alignment: .leading) {
                ShimmerView()
                    .frame(width: 200, height: 16)
                    .clipped()
                ShimmerView()
                    .frame(width: 200, height: 30)
                    .padding(.vertical, 7)
                ShimmerView()
                    .frame(width: 120, height: 15)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Dimens.largePadding)
    }
}
