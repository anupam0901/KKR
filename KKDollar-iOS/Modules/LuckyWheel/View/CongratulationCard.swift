//
//  CongratulationCard.swift
//  KKDollar-iOS
//
//  Created by lyborey on 24/9/24.
//

import SwiftUI

struct CongratulationCard: View {
    var amount: String
    var isDisable: Bool
    var action: () -> Void
    @State var isFromOverlay: Bool = false
    var body: some View {
        ZStack {
            Image(.winCard)
                .resizable()
                .frame(width: 94, height: 92)
            VStack(spacing: 2) {
                CustomText(amount, textColor: .sliceAmount, font: .robotoBold(size: 32))
                    .padding(.vertical, 4)
                DashedLineSeparator(color: Color(hex: "FFD3BA"))
                    .padding(.bottom, 3)
                    .frame(width: 63).clipped()
                
                ZStack {
                    Image(isDisable ? .disableClaimAll : .claimBtn)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 70, height: 23)
                        .cornerRadius(20)
                        .clipped()
                    
                    CustomText(mobileClaim.localizable, textColor: .white, font: .roboto(size: 12))
                } .frame(height: 25)
                    .padding(.bottom, 4)
                
                //
                Spacer()
            }
            .frame(width: 94, height: 92).clipped()
        }
        .frame(width: 94, height: 92)
        .onTapGesture {
            if !isDisable {
                action()
            }
        }
    }
}
