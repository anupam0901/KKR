//
//  TableViewShimmer.swift
//  KKDollar-iOS
//
//  Created by lyborey on 13/9/24.
//

import SwiftUI

struct TableViewShimmer: View {
    let tableColumn: [String]
    var body: some View {
        GeometryReader { proxy in
            VStack {
                HStack {
                    ForEach(0..<tableColumn.count, id: \.self) { i in
                        CustomText(tableColumn[i].localizable, align: .center)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 45)
                .frame(width: tableColumn.count > 4 ? 5 * (80 + 16) : nil, alignment: .leading)
                .background(Color.zebra1)
                .overlay(
                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                        .frame(height: 45)
                )
                .cornerRadius(Dimens.cornerRadius)
                
                VStack(spacing: 0) {
                    ForEach(0..<20) { i in
                        HStack(spacing: 30) {
                            ForEach(0..<tableColumn.count, id: \.self) { _ in
                                ShimmerView()
                                    .frame(height: 15)
                            }
                        }
                        .frame(height: 45)
                        .padding(.horizontal, Dimens.mediumPadding)
                        .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                    }
                }
                .frame(width: tableColumn.count > 4 ? 5 * (80 + 16) : nil, alignment: .leading)
                .overlay(
                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
                .cornerRadius(Dimens.cornerRadius)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
            .clipped()
        }
    }
}
