//
//  NiuNiuBetAreaView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 11/07/25.
//

import SwiftUI

struct NiuNiuBettingArea: View {
    let arrNiuNiuBets: [NiuNiuBetModel]
    var totalHeight: CGFloat = UIScreen.screenHeight * 0.30
    @ObservedObject var gameRoomVM: GameRoomViewModel
    @State private var placedBets: [String: [CasinoChip]] = [:]
    @State private var chipPositions: [CasinoChip.ID: CGPoint] = [:]
    @Binding var showCoinSetting: Bool
    @State private var longPressTimers: [String: Timer] = [:]
    var secondCurrency: String
    var body: some View {
        let screenHeight = UIScreen.screenHeight
        let totalHeight = screenHeight * 0.42
        let chipAreaHeight = screenHeight * 0.12
        let verticalPadding: CGFloat = 10
        let bettingAreaHeight = (screenHeight * 0.30) - (verticalPadding * 2)

        let headerHeight: CGFloat = 29
        let rowHeight = (bettingAreaHeight - headerHeight) / 4

        let players = ["P1", "P2", "P3"]
        let rows: [(letter: String, subTypes: [String])] = [
            ("B", ["Equal"]),
            ("B", ["Double", "Super"]),
            ("P", ["Equal"]),
            ("P", ["Double", "Super"])
        ]

        return ZStack {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(players, id: \.self) { player in
                            headerCell(text: player)
                            if player != players.last { divider() }
                        }
                    }
                    .background(Color.betAreaBG)
                    .frame(height: headerHeight)

                    horizontalDivider()

                    ForEach(rows.indices, id: \.self) { rowIndex in
                        let row = rows[rowIndex]
                        HStack(spacing: 0) {
                            ForEach(players, id: \.self) { player in
                                if row.subTypes.count == 1 {
                                    bettingCellFor(player: player, betType: row.letter, betSubType: row.subTypes.first!)
                                } else {
                                    HStack(spacing: 0) {
                                        bettingCellFor(player: player, betType: row.letter, betSubType: "Double")
                                        verticalDivider()
                                        bettingCellFor(player: player, betType: row.letter, betSubType: "Super")
                                    }
                                    .frame(maxWidth: .infinity)
                                }

                                if player != players.last { divider() }
                            }
                        }
                        .frame(height: rowHeight)

                        if rowIndex < rows.count - 1 {
                            horizontalDivider()
                        }
                    }
                }
                .frame(height: bettingAreaHeight)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.betViewsBorder, lineWidth: 1)
                )
                .padding(.horizontal, 10)
                .padding(.vertical, verticalPadding)

                BetChipsView(
                    gameRoomVM: gameRoomVM,
                    showCoinSetting: $showCoinSetting,
                    chipPositions: $chipPositions,
                    currency: secondCurrency, cancelAction: {
                    withAnimation(.easeInOut) {
                        placedBets.removeAll()
                        gameRoomVM.animatingCoins.removeAll()
                    }
                    }, confirmAction: {}, repeatAction: {})
                .frame(height: chipAreaHeight)
            }

            ForEach(gameRoomVM.animatingCoins) { coin in
                Image(coin.chip.slandingImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 15, height: 15)
                    .clipShape(Circle())
                    .position(coin.currentPosition)
                    .zIndex(1000)
            }
        }
        .frame(height: totalHeight)
        .background(Color.betAreaBG)
        .coordinateSpace(name: "ROOT") // ✅ Needed for correct `GeometryReader` positioning
    }

    // MARK: - Cell Rendering
    @ViewBuilder
    func bettingCellFor(player: String, betType: String, betSubType: String, isSmall: Bool = false) -> some View {
        let cellHeight: CGFloat = isSmall ? 40 : 50
        let fontSizeMain: CGFloat = isSmall ? 12 : 16
        let fontSizeSub: CGFloat = isSmall ? 10 : 12
        let areaKey = "\(player)_\(betType)_\(betSubType)"

        GeometryReader { geo in
            let frame = geo.frame(in: .named("ROOT"))
            let target = CGPoint(x: frame.midX, y: frame.maxY - 8 - 15 / 2)

            ZStack {
                VStack(spacing: 2) {
                    if let bet = arrNiuNiuBets.first(where: {
                        $0.player == player && $0.betType == betType && $0.betSubType == betSubType
                    }) {
                        CustomText(
                            bet.betType,
                            textColor: Color(hex: bet.color),
                            font: .interBold(size: fontSizeMain),
                            lineLimit: 1
                        )
                        .frame(height: fontSizeMain + 4)

                        CustomText(
                            "\(bet.betType) \(bet.betSubType)",
                            textColor: Color(hex: bet.color),
                            font: .interRegular(size: fontSizeSub),
                            lineLimit: 1
                        )
                        .frame(height: fontSizeSub + 4)
                    } else {
                        bettingCell(letter: betType, type: betSubType, isSmall: isSmall)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                if let chips = placedBets[areaKey], !chips.isEmpty {
                    ChipStackView(chips: chips, seatNo: gameRoomVM.groupDataResponse?.seatNo ?? "")
                        .padding(.bottom, 6)
                        .frame(maxWidth: .infinity)
                        .position(x: geo.size.width / 2, y: geo.size.height - 12)
                        .allowsHitTesting(false)
                }

                // Tappable area
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        placeBet(on: areaKey, target: target)
                    }
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 0.5).onEnded { _ in
                            placeBet(on: areaKey, target: target)
                            longPressTimers[areaKey]?.invalidate()
                            longPressTimers[areaKey] = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { _ in
                                placeBet(on: areaKey, target: target)
                            }
                        }
                    )
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 0).onEnded { _ in
                            longPressTimers[areaKey]?.invalidate()
                            longPressTimers.removeValue(forKey: areaKey)
                        }
                    )
            }
        }
        .frame(height: cellHeight)
    }

    func headerCell(text: String) -> some View {
        CustomText(text, textColor: .white.opacity(0.5), font: .interBold(size: 16), align: .center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.top, 2)
    }
    
    func bettingCell(letter: String, type: String, isSmall: Bool = false) -> some View {
        VStack(spacing: 4) {
            CustomText(letter, textColor: Color.white.opacity(0.4), font: .interBold(size: 14))
            CustomText(type, textColor: Color.white.opacity(0.4), font: .interMedium(size: 12))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    func divider() -> some View {
        Rectangle()
            .fill(Color.betViewsBorder)
            .frame(width: 1)
    }
    
    func verticalDivider() -> some View {
        Rectangle()
            .fill(Color.betViewsBorder)
            .frame(width: 1)
    }
    
    func horizontalDivider() -> some View {
        Rectangle()
            .fill(Color.betViewsBorder)
            .frame(height: 1)
    }
    
    private func placeBet(on area: String, target: CGPoint) {
        CoinAnimator.animate(using: CoinAnimationConfig(
            selectedChip: gameRoomVM.selectedChip,
            chipPositions: chipPositions,
            currentBets: placedBets,
            betArea: area,
            targetPoint: target,
            gameRoomVM: gameRoomVM,
            commit: { updated in
                placedBets = updated
            }
        ))
    }

}
