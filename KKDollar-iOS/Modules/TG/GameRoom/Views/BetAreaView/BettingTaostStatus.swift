//
//  Untitled.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 14/7/25.
//

import SwiftUI

struct BettingTaostStatus: View {
    let model: BettingToastModel?
   var statusType: TypeStatus = .none
    var payoffMoney: String
    var body: some View {
        ZStack {
            if let model {
                let width =  statusType == .payout ? UIScreen.screenWidth * 0.85 : UIScreen.screenWidth * 0.75
                Image(model.bgImage)
                    .resizable()
                    .frame(width: width, height: statusType == .payout ? 50 : 40)
                    .scaledToFill()
                VStack(spacing: 1) {
                    CustomText(model.title, textColor: .white, font: statusType == .payout ? .interSemiBold(size: 16) : .interBold(size: 18))
                    if statusType == .payout {
                   
                        Text(payoffMoney)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color.white,
                                        Color(hex: "FFE5B0"),
                                        Color(hex: "FFB657"),
                                        Color(hex: "FFA12B"),
                                        Color(hex: "FF8700"),
                                        Color(hex: "F77F00"),
                                        Color(hex: "FFA800") 
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .font(.custom("Inter-Bold", size: 18))

                    }
                }
            }
        }
    }
}

struct BettingToastModel {
    let bgImage: ImageResource
    let title: String
}
