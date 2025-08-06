//
//  CommissionView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 24/06/25.
//

import SwiftUI

struct CommissionView: View {
    var selectedOption: Int
    @Binding var isOpen: Bool
    let options: [(title: String, description: String)]
    var onConfirm: (Int) -> Void
    
    @State private var selectIndex: Int = 0
    var body: some View {
        VStack(spacing: 0) {
            CommonBottomSheetHeader(title: "Switch to Comm. Free".localizable, leadingIcon: nil, trailingIcon: .crossWithoutBg, leftIconAction: {}, rightIconAction: {
                isOpen = false
            })
            Divider().frame(height: 1.5).background(Color.goldenBright).padding(.horizontal, 14)
            VStack(spacing: 16) {
                ForEach(0..<options.count, id: \.self) { index in
                    CommCardView2(title: options[index].title, description: options[index].description, isSelected: selectIndex == index) {
                        selectIndex = index
                    }
                    .frame(width: UIScreen.screenWidth - 20, height: 100)
                }
            }
            .padding(.top, 16)
            HStack(spacing: 16) {
                BetChipsButtonView(btnName: "Cancel".localizable, btnImage: .iconCancel, btnBg: .cancelEnable, action: {
                    isOpen = false
                })
                BetChipsButtonView(btnName: "Confirm".localizable, btnImage: .iconConfirm, btnBg: .confirmEnable, action: {
                    onConfirm(selectIndex == 0 ? 1 : 0)
                })
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            Spacer()
        }
        .background(.sheetsBg)
        .onAppear {
            selectIndex = selectedOption
        }
    }
}

struct CommCardView2: View {
    let title: String
    let description: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // Main card background
                RoundedRectangle(cornerRadius: 12)
//                    .fill(Color.white)
                    .stroke(isSelected ? Color.goldenBright : Color(hex: "535353")
                            , lineWidth: 3)
                
                // Content
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        CustomText(title, textColor: isSelected ? .white : Color(hex: "535353"), font: .interBold(size: 14))
                        
                        Spacer()
                    }
                    CustomText(description, textColor: isSelected ? .white : Color(hex: "535353"), font: .interRegular(size: 12))
                }
                .padding(16)
                
                // Corner triangle - positioned at top-right corner
                if isSelected {
                    HStack {
                        Spacer()
                        VStack {
                            ZStack {
                                // Right triangle for top-right corner
                                Path { path in
                                    path.move(to: CGPoint(x: 0, y: 0))    // top-left of triangle
                                    path.addLine(to: CGPoint(x: 42, y: 0)) // top-right
                                    path.addLine(to: CGPoint(x: 42, y: 42)) // bottom-right
                                    path.closeSubpath()
                                }
                                .fill(Color.goldenBright)
                                
                                // Checkmark positioned in triangle center
                                Image(systemName: "checkmark")
                                    .foregroundColor(.white)
                                    .font(.system(size: 10, weight: .bold))
                                    .offset(x: 10, y: -5)
                            }
                            .frame(width: 42, height: 42)
                            Spacer()
                        }
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(PlainButtonStyle())
    }
}
