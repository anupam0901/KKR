//
//  ChipStackView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 11/07/25.
//

import SwiftUI

struct ChipStackView: View {
    var chips: [CasinoChip]
    var seatNo: String
    var body: some View {
        let display = ChipsUtils.stack(for: chips.reduce(0) { $0 + $1.value })
        let totalValue = chips.reduce(0) { $0 + $1.value }
         VStack(spacing: 0) {
            HStack(spacing: 2) {
                ZStack(alignment: .center) {
                    Circle()
                        .fill(LinearGradient(stops: [
                            .init(color: Color(hex: "FFC1C1"), location: 0),
                            .init(color: Color(hex: "FF0000"), location: 0.6)
                        ], startPoint: .top, endPoint: .bottom))
                        .frame(width: 12, height: 12)
                    CustomText(seatNo, textColor: .white, font: .interSemiBold(size: 9))
                }.padding(.leading, 3)
                CustomText("\(totalValue)", textColor: .white, font: .interSemiBold(size: 10))
                    .padding(.vertical, 2).padding(.trailing, 3)
            }
            .background(Color.black.opacity(0.5))
            .clipShape(Capsule())
            .frame(height: 14)

            ZStack {
                ForEach(display.indices, id: \.self) { idx in
                    let chip = display[idx]
                    Image(chip.slandingImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 15, height: 15)
                        .clipShape(Circle())
                        .offset(y: CGFloat(-idx) * 4)
                        .zIndex(Double(idx))
                }
            }
            .frame(height: CGFloat(display.count) * 4 + 15)
        }
    }
}
