//
//  TableBettingLimitView.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 7/3/25.
//

import SwiftUI

struct TableBettingLimitView: View {
    @Binding var isOpen: Bool
    var limitPlanVoList: [PBLimitPlan]?
    var selectedLimitID: Int
    var onConfirm: (PBLimitPlan) -> Void
    
    @State private var selectedIndex: Int = 0
    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 16) {
                LimitBettingRecordView(
                    leftText: "Table betting limit".localizable,
                    rightText: limitPlanVoList?[selectedIndex].name ?? "-",
                    leftTextColor: .white,
                    rightTextColor: .white,
                    leftTextSize: 16,
                    rightTextSize: 16)
                Divider().frame(height: 1.5).background(Color.goldenBright)
                LimitBettingRecordView(
                    leftText: "How to play".localizable,
                    rightText: "Betting limit".localizable,
                    leftTextColor: .white,
                    rightTextColor: .white,
                    leftTextSize: 16,
                    rightTextSize: 16)
            }
            ScrollView(showsIndicators: false) {
                if let list = limitPlanVoList, !list.isEmpty {
                    let details = list[selectedIndex].detailVoList
                        VStack(spacing: 10) {
                            ForEach(details.indices, id: \.self) { index in
                                let detail = details[index]
                                LimitBettingRecordView(
                                    leftText: "\(detail.playName)",
                                    rightText: "\(detail.min) - \(detail.max)",
                                    leftTextColor: .gameRoomGold,
                                    rightTextColor: .white,
                                    leftTextSize: 14,
                                    rightTextSize: 14
                                )
                            }
                        }
                    }
                Divider().frame(height: 1.5).background(Color.goldenBright)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        if let list = limitPlanVoList?.compactMap({ $0 }), !list.isEmpty {
                            ForEach(list.indices, id: \.self) { index in
                                BettingLimitButtonView(isSelected: index == selectedIndex, name: list[index].name)
                                .onTapGesture {
                                    selectedIndex = index
                                    if let limitPlanVoList {
                                        onConfirm(limitPlanVoList[selectedIndex])
                                    }
                                }
                            }
                        }
                        Spacer()
                    }.padding(.horizontal, 7)
                }
            }
        }
        .padding(16)
        .background(.sheetsBg)
        .onAppear {
            if let index = limitPlanVoList?.compactMap({ $0 }).firstIndex(where: { $0.limitID == selectedLimitID }) {
                selectedIndex = index
            }
        }
    }
}

struct LimitBettingRecordView: View {
    let leftText, rightText: String
    let leftTextColor, rightTextColor: Color
    let leftTextSize, rightTextSize: CGFloat
    var body: some View {
        HStack {
            CustomText(leftText, textColor: leftTextColor, font: .system(size: leftTextSize, weight: .semibold))
            Spacer()
            CustomText(rightText, textColor: rightTextColor, font: .system(size: rightTextSize, weight: .semibold))
        }
    }
}

struct BettingLimitButtonView: View {
    let isSelected: Bool
    let name: String
    
    var body: some View {
        VStack {
            CustomText(name, textColor: isSelected ? .black : .white, font: .system(size: 12))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: isSelected
                                   ? [Color(hex: "#CCAE56"), Color(hex: "#F5D77D"), Color(hex: "#CCAE56")]
                                   : [Color(hex: "#555555"), Color(hex: "#838382"), Color(hex: "#555555")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(21)
        .overlay(
            RoundedRectangle(cornerRadius: 21 - 2) // 2 points smaller radius
                .stroke(LinearGradient(
                    gradient: Gradient(colors: isSelected
                                       ? [Color(hex: "#CCAE56"), .white, .white, Color(hex: "#CCAE56")]
                                       : [Color(hex: "#555555"), .white, .white, Color(hex: "#555555")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ), lineWidth: 1)
                .padding(2) // inset the border by 2 px
        )
        .frame(height: 30)
    }
}
