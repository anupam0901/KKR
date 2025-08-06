//
//  FlipableCardView.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 7/2/25.
//
import SwiftUI

struct FlipableCardView: View {
    let frontCardImgName: String
    let backCardImgName: String
    let width: CGFloat
    let height: CGFloat
    @Binding var isFlipped: Bool
    var isPlayer: Bool = false
    var isBonusCard: Bool = false
    var body: some View {
        ZStack {
            // back card
            Image(backCardImgName)
                .resizable()
                .scaledToFit()
                .frame(width: width, height: height)
                .opacity(isFlipped ? 0.0 : 1.0)
                .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
            // front card
            if isBonusCard {
                Image(frontCardImgName.isEmpty ? backCardImgName : frontCardImgName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: height, height: width)
                    .rotationEffect(.degrees(isPlayer ? -90 : 90)) // Rotate head direction
                    .opacity(isFlipped ? 1.0 : 0.0)
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0)) // flips to front
                    .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0)) // outer flip
            } else {
                Image(frontCardImgName.isEmpty ? backCardImgName : frontCardImgName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: width, height: height)
                    .opacity(isFlipped ? 1.0 : 0.0)
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                    .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
            }
        }
        .animation(.easeInOut(duration: 0.4), value: isFlipped)
    }
}
