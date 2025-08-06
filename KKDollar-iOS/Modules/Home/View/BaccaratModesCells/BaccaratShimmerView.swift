//
//  BaccaratShimmerView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 04/08/25.
//
import SwiftUI

struct BaccaratShimmerView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ShimmerView()
                    .frame(width: UIScreen.screenWidth*0.6, height: 40)
                   Spacer()
                ShimmerView()
                    .frame(width: UIScreen.screenWidth*0.2, height: 40)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.gaps, alignment: .top), count: 2),
                      spacing: Dimens.gaps) {
                ForEach(0..<4, id: \.self) { _ in
                    ShimmerView()
                        .frame(height: (UIScreen.screenWidth-42)/2)
                }
            }
        }
        .padding(.horizontal, 16)
    }
}
