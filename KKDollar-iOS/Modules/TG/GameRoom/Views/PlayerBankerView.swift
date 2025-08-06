//
//  PlayerBankerView.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 7/1/25.
//

import SwiftUI

struct PlayerBankerView: View {
    var playerCardImage1: String
    var playerCardImage2: String
    var playerCardImage3: String
    var isAddCardPlayer: Bool
    
    var bankerCardImage1: String
    var bankerCardImage2: String
    var bankerCardImage3: String
    var isAddCardBanker: Bool
    
    var isBaccarat: Bool
    var playerPoints: Int
    var bankersPoints: Int
    var isPlayerWin: Bool
    var isBankerWin: Bool
    var isTie: Bool

    private let totalHeight = UIScreen.screenHeight * 0.13
    var body: some View {
        let scoreHeaderHeight = totalHeight * 0.30 - 10 // 10 for ver pad
        let cardDisplayHeight = totalHeight * 0.7
        let pbCardSize = scoreHeaderHeight - 5
        let cardHeight: CGFloat = cardDisplayHeight * 0.7
        let cardWidth = cardHeight * 0.714

        VStack(spacing: 0) {
            // Header Section
            ZStack {
                Color.black
                HStack {
                    ZStack(alignment: .center) {
                        Image(.pbcardBG)
                            .resizable()
                            .scaledToFill()
                            .scaleEffect(x: !isBaccarat ? -1 : 1, y: 1)
                            .frame(height: scoreHeaderHeight)
                            .cornerRadius(40)
                            .clipped()
                        HStack {
                            ZStack {
                                Image(isBaccarat ? .pCard : .bCard)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: pbCardSize, height: pbCardSize)
                                let circleLbl = isBaccarat ? "P" : "D"
                                CustomText(circleLbl.localizable, textColor: .white, font: .system(size: pbCardSize * 0.6, weight: .semibold))
                            }
                            .padding(.leading, 3)
                            
                            if isBaccarat {
                                CustomText("PLAYER".localizable, textColor: .white, font: .interMedium(size: 18))
                            }
                            Spacer()
                            CustomText(playerPoints.description, textColor: .white, font: .interBold(size: 20))
                                .shadow(color: Color.blue, radius: 10, x: 0, y: 2)
                            Text("VS")
                                .font(.system(size: 12))
                                .italic()
                                .foregroundColor(.goldenBright)
                            CustomText(bankersPoints.description, textColor: .white, font: .interBold(size: 20))
                                .shadow(color: Color.red, radius: 10, x: 0, y: 2)
                            Spacer()
                            if isBaccarat {
                                CustomText("BANKER".localizable, textColor: .white, font: .interMedium(size: 18))
                            }
                            ZStack {
                                Image(isBaccarat ? .bCard : .pCard)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: pbCardSize, height: pbCardSize)
                                let circleLbl = isBaccarat ? "B" : "T"
                                CustomText(circleLbl.localizable, textColor: .white, font: .system(size: pbCardSize * 0.6, weight: .semibold))
                            }
                            .padding(.trailing, 3)
                        }
                    }
                }
                .padding(.horizontal, 6)
            }
            .frame(height: scoreHeaderHeight+10) // Account for vertical padding

            // Card Display Section
            ZStack {
                Color.black
                Group {
                    if isBaccarat {
                        HStack(spacing: 0) {
                            Image(.playerBG)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)

                            Image(.bankerBG)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                        .frame(height: cardDisplayHeight)
                        .frame(width: UIScreen.main.bounds.width)
                        .clipped()
                    } else {
                        Group {
                            if isPlayerWin { // Player or Dragon
                                Image(.resultBgDragonWin)
                                    .resizable()
                            } else if isBankerWin {
                                Image(.resultBgTigerWin)
                                    .resizable()
                            } else {
                                Image(.dragonTigerBg)
                                    .resizable()
                            }
                        }
                        .frame(width: UIScreen.main.bounds.width, height: cardDisplayHeight)
                        .aspectRatio(contentMode: .fill) // Ensures no cropping, may distort
                        .clipped()
                    }
                }
                HStack(spacing: 0) {
                    // Player cards
                    HStack(spacing: 4) {
                        Spacer()
                        if isBaccarat {
                            if isAddCardPlayer {
                                FlipableCardView(
                                    frontCardImgName: playerCardImage3,
                                    backCardImgName: "pokeP3",
                                    width: cardHeight,
                                    height: cardWidth,
                                    isFlipped: .constant(!playerCardImage3.isEmpty),
                                    isPlayer: true,
                                    isBonusCard: true)
                            }
                            FlipableCardView(
                                frontCardImgName: playerCardImage2,
                                backCardImgName: "poke",
                                width: cardWidth,
                                height: cardHeight,
                                isFlipped: .constant(!playerCardImage2.isEmpty))
                        }
                        FlipableCardView(
                            frontCardImgName: playerCardImage1,
                            backCardImgName: "poke",
                            width: cardWidth,
                            height: cardHeight,
                            isFlipped: .constant(!playerCardImage1.isEmpty))
                    }
                    .padding(.trailing, 30)
                    .frame(maxHeight: .infinity)
                    .overlay(
                        Group {
                                if isPlayerWin {
                                    ZStack(alignment: .topLeading) {
                                        Image(.triangleWinLeft)
                                            .resizable()
                                        
                                        CustomText("WIN".localizable, textColor: .white, font: .interBold(size: 10))
                                            .rotationEffect(.degrees(-45))
                                            .padding([.top, .leading], 5)
                                    }
                                    .frame(width: 35, height: 35)
                                    .offset(y: isBaccarat ? 0 : 5)
                                }
                        },
                        alignment: .topLeading)
                    .overlay(
                        Group {
                            if isPlayerWin && isBaccarat {
                                AnimatedBorder(borderColor: .goldenBright)
                            }
                        }
                    )
                    
                    // Banker cards
                    HStack(spacing: 4) {
                        if isBaccarat {
                            FlipableCardView(
                                frontCardImgName: bankerCardImage2,
                                backCardImgName: "poke",
                                width: cardWidth,
                                height: cardHeight,
                                isFlipped: .constant(!bankerCardImage2.isEmpty))
                        }
                        FlipableCardView(
                            frontCardImgName: bankerCardImage1,
                            backCardImgName: "poke",
                            width: cardWidth,
                            height: cardHeight,
                            isFlipped: .constant(!bankerCardImage1.isEmpty))
                        if isBaccarat {
                            if isAddCardBanker {
                                FlipableCardView(
                                    frontCardImgName: bankerCardImage3,
                                    backCardImgName: "pokeB3",
                                    width: cardHeight,
                                    height: cardWidth,
                                    isFlipped: .constant(!bankerCardImage3.isEmpty),
                                    isBonusCard: true)
                            }
                        }
                        Spacer()
                    }
                    .padding(.leading, 30)
                    .frame(maxHeight: .infinity)
                    .overlay(
                        Group {
                                if isBankerWin {
                                    ZStack(alignment: .topTrailing) {
                                        Image(.triangleWinRight)
                                            .resizable()
                                        
                                        CustomText("WIN".localizable, textColor: .white, font: .interBold(size: 10))
                                            .rotationEffect(.degrees(45))
                                            .padding([.top, .trailing], 5)
                                    }
                                    .frame(width: 35, height: 35)
                                    .offset(y: isBaccarat ? 0 : 5)
                                }
                        },
                        alignment: .topTrailing)
                    .overlay(
                        Group {
                            if isBankerWin && isBaccarat {
                                AnimatedBorder(borderColor: .goldenBright)
                            }
                        }
                    )
                }
                
                if isTie {
                    CustomText("TIE".localizable, textColor: .white, font: .interMedium(size: 12))
                        .frame(width: 40, height: 25)
                        .background(Color(hex: "018700"))
                        .cornerRadius(5)
                }
            }
            .frame(height: cardDisplayHeight)
            .frame(width: UIScreen.screenWidth)
        }
        .frame(height: totalHeight)
        .frame(width: UIScreen.screenWidth)
    }
}

struct AnimatedBorder: View {
    @State private var phase1: CGFloat = 0
    @State private var phase2: CGFloat = -0.15
    
    var borderColor: Color = .white
    var cornerRadius: CGFloat = 2
    var lineWidth: CGFloat = 5

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Static border
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(borderColor, lineWidth: lineWidth)
                   
                RoundedRectangle(cornerRadius: cornerRadius)
                    .trim(from: phase1, to: phase1 + 0.3)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: phase1)

                RoundedRectangle(cornerRadius: cornerRadius)
                    .trim(from: phase2, to: phase2 + 0.3)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: phase2)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .onAppear {
            phase1 = 1
            phase2 = 0.85
        }
    }
}
