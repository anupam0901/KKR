//
//  RoundNumNiuCard.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 14/07/25.
//

import SwiftUI

struct RoundNumNiuCard: View {
    var result: PBTableStatistics?
    var iconSize: CGFloat = 20
    var roundType: RoundNiuType
    var body: some View {
        let round = getRound()
        HStack(spacing: 0) {
            CustomText("\(round.title)", textColor: round.color, font: .interBold(size: 11))
                .padding(.leading, 5)
            Spacer()
            CustomText("\(round.num)", textColor: round.color, font: .interBold(size: 12))
                .padding(.trailing, 5)
            VerticalDivider(color: Color.white.opacity(0.29))
        }
    }
    func getRound() -> RoundCardNiuResult {
        var cardResult = RoundCardNiuResult(title: "", num: 0, color: .white)
        switch roundType {
        case .totalRound:
            cardResult.num = result?.roundNum ?? 0
            cardResult.title = "Total".localizable
            cardResult.color = .white
        case .p1P:
            cardResult.num = result?.playerNum ?? 0
            cardResult.title = "P1P"
            cardResult.color = Color(hex: "FF585E")
        case .p2P:
            cardResult.num = result?.bankerNum ?? 0
            cardResult.title = "P2P"
            cardResult.color = Color(hex: "2BB8FF")
        case .p3P:
            cardResult.num = result?.bankerPairNum ?? 0
            cardResult.title = "P3P"
            cardResult.color = Color(hex: "8BE18A")
        }
        return cardResult
        
    }
}
struct VerticalDivider: View {
    var color: Color = .white
    var width: CGFloat? = 1
    var height: CGFloat? = 20
    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: 1, height: height)
    }
}
struct HorizontalDivider: View {
    var color: Color = .white
    var width: CGFloat? = 40
    var height: CGFloat? = 1
    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: width, height: height)
    }
}
struct RoundCardNiuResult {
    var title: String
    var num: Int32
    var color: Color
}
