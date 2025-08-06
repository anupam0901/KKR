//
//  NiuNiuCardsDisplayView.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 7/11/25.
//
import SwiftUI

struct BullBullDisplayView: View {
    let playerBankerName: String
    let isOnRight: Bool
    let totalHeight: CGFloat
    let cardCount = 5

    var cardSpacing: CGFloat = 4
    var containerPadding: CGFloat = 6
    var cardHeight: CGFloat { totalHeight * 0.7}
    var body: some View {
        HStack(spacing: 0) {
            // MARK: Red Box ("B")
            if !isOnRight {
                leftOrRightCard
                    .padding(.trailing, 6)
            }
            // MARK: Cards with Overlay
            GeometryReader { geometry in
                let availableWidth = geometry.size.width
                let desiredCardWidth = cardHeight * 5 / 6
                
                ZStack(alignment: .bottom) {
                    HStack(spacing: 6) {
                        ForEach(0..<cardCount, id: \.self) { index in
                            Image("10\(index + 1)")
                                .resizable()
                                .scaledToFill()
                                .frame(width: desiredCardWidth, height: cardHeight)
                                .padding(.vertical, 2)
                                .shadow(color: .shadowGreen, radius: index % 2 == 0 ? 2 : 0)
                                .overlay(
                                    index % 2 == 0
                                    ? RoundedRectangle(cornerRadius: 1.7)
                                        .stroke(Color.shadowGreen, lineWidth: 0.9)
                                    : nil
                                )
                        }
                    }
                    Rectangle()
                        .fill(Color.black.opacity(0.6))
                        .frame(width: desiredCardWidth * CGFloat(cardCount) + 6 * CGFloat(cardCount - 1), height: cardHeight * 0.45)
                        .overlay(
                            CustomText("Bull Bull", textColor: .yellow, font: .interBold(size: cardHeight * 0.30))
                        )
                }
                .frame(width: availableWidth, height: cardHeight)
            }

            if isOnRight {
                leftOrRightCard .padding(.leading, 6)
            }
        }
        .padding(containerPadding)
        .frame(height: totalHeight)
        .background(playerBankerName.prefix(1) == "B" ? Color.darkRed : Color.darkBlue)
        .overlay {
            RoundedRectangle(cornerRadius: 3)
                .stroke(
                    playerBankerName.prefix(1) == "B" ? Color.normalRed : Color.normalBlue,
                    lineWidth: 2
                )
        }
    }
    
    @ViewBuilder
    var leftOrRightCard: some View {
        // MARK: Red Box ("B")
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.black.opacity(0.1))
            
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.black.opacity(0.25), lineWidth: 4)
                .blur(radius: 3.56)
                .offset(x: 3.56, y: 3.56)
                .mask(RoundedRectangle(cornerRadius: 6))
            
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.black.opacity(0.25), lineWidth: 4)
                .blur(radius: 3.56)
                .offset(x: -3.56, y: -3.56)
                .mask(RoundedRectangle(cornerRadius: 6))
            
            if playerBankerName.count > 1 {
                let firstChar = String(playerBankerName.prefix(1))
                let secondChar = String(playerBankerName.suffix(1))
                
                VStack(spacing: 0) {
                    CustomText(firstChar, textColor: .white, font: .interBold(size: cardHeight * 0.4))
                    CustomText(secondChar, textColor: .white, font: .interBold(size: cardHeight * 0.4))
                }
            } else {
                CustomText(playerBankerName, textColor: .white, font: .interBold(size: cardHeight * 0.4))
            }
        }
        .frame(width: cardHeight * 5 / 6, height: cardHeight + cardHeight * 0.2) // 5:7 matches card shape
    }
}

struct NiuNiuCardsDisplayView: View {
    let totalHeight: CGFloat = UIScreen.main.bounds.height * 0.12
    let gridSpacing: CGFloat = 4
    
    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: gridSpacing), count: 2)
        
        LazyVGrid(columns: columns, spacing: gridSpacing) {
            ForEach(0..<4) { index in
                BullBullDisplayView(playerBankerName: index == 0 ? "B" : "P \(index)",
                                    isOnRight: (index + 1) % 2 == 0 ? true : false,
                                    totalHeight: (totalHeight / 2) - (gridSpacing * 2))
                    .padding(2)
            }
        }
     
        .padding(.horizontal, 4)
        .padding(.vertical, 4)
        .frame(height: totalHeight)
        .background(Color.betDisableBg)
    }
}
