//
//  RoundNumCard.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 09/07/25.
//

import SwiftUI

struct RoundNumCard: View {
 //   var result: PBTableStatistics?
    var round: RoundCardResult
   // var result = StatisticsResult()
    var iconSize: CGFloat = 20
   // var roundType: RoundType
    var gameType: GameType = .baccarat
    var body: some View {
      //  let round = getRound()
        HStack(spacing: 3) {
            ZStack {
                Image(round.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                if !round.title.isEmpty {
                    CustomText("\(round.title)", textColor: .white, font: .interRegular(size: 10), lineLimit: 1)
                }
            }
            CustomText("\(round.num)", textColor: .white, font: .interSemiBold(size: 11), lineLimit: 1)
        }
    }
}
struct RoundCardResult {
    var title: String
    var num: Int32
    var image: String
}
