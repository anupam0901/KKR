//
//  SearchDropDown.swift
//  KKDollar-iOS
//
//  Created by lyborey on 7/9/23.
//

import SwiftUI

struct SearchDropDown: View {
    @Binding var showActionSheet: Bool
    @Binding var queryDateIndex: Int
    var queryList: [String]
    var onClick: () -> Void
    
    var body: some View {
        ZStack(alignment: .top) {
            if showActionSheet {
                Color.black.opacity(0.01).ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            showActionSheet = false
                        }
                    }
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(0..<queryList.count, id: \.self) { i in
                        Button {
                            withAnimation(.spring()) {
                                showActionSheet = false
                            }
                            queryDateIndex = i
                            onClick()
                        } label: {
                            HStack {
                                Text(queryList[i].localizable)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color.black)
                                    .padding(EdgeInsets(top: 15, leading: 30, bottom: 15, trailing: 10))
                            }
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .background(Color.white)
                .cornerRadius(Dimens.cornerRadius)
                .padding(.top, 70)
                .transition(.opacity)
                .padding(.horizontal, Dimens.largePadding)
            }
        }
    }
}
