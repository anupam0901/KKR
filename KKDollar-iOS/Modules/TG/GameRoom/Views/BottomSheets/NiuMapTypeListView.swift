//
//  NiuMapTypeListView.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 12/07/25.
//

import SwiftUI

struct NiuMapTypeListView: View {
    @Binding var selectedNiuType: NiuTypeList
    @Binding var isOpen: Bool
    private let niuOptions = [NiuTypeList(name: "HAND".localizable, type: .niuHand), NiuTypeList(name: "ROAD".localizable, type: .niuRoadmap)]

    var body: some View {
        VStack(spacing: 0) {
            CommonBottomSheetHeader(title: "Select Niu Map".localizable, leadingIcon: nil, trailingIcon: .crossWithoutBg, leftIconAction: {}, rightIconAction: {
                isOpen = false
            })

            Divider().frame(height: 1.5).background(Color.goldenBright).padding(.horizontal, 14)

            ForEach(Array(niuOptions.enumerated()), id: \.0) { index, niuMap in
                HStack {
                    if selectedNiuType.type == niuMap.type {
                            Image(.goldenTick)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                        } else {
                            Color.clear
                                .frame(width: 24, height: 24)
                        }
                    CustomText(niuMap.name, textColor: .white, font: .interBold(size: 14))
                    Spacer()
                }
                .padding(.horizontal, 14)
                .frame(width: UIScreen.screenWidth - 20, height: 40)
                .background(.sheetsBg)
                .onTapGesture {
                    selectedNiuType = niuMap
                    isOpen = false
                }
                if index != niuOptions.count - 1 {
                    Divider().background(Color.gray).padding(.horizontal, 14)
                }
            }

        }
        .padding(.bottom, 20)
        .background(.sheetsBg)
        .onAppear {
            if selectedNiuType.name.isEmpty {
                    selectedNiuType = self.niuOptions[0]
               
            }
        }
    }
}
