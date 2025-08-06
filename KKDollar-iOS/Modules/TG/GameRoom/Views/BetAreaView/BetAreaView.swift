//
//  BetAreaView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 18/06/25.
//
// swiftlint:disable type_body_length

import SwiftUI

struct BaccaratBetAreaView: View {
    @ObservedObject var gameRoomVM: GameRoomViewModel
    var arrBets: [BaccaratBetModel]
    
//    @State private var placedBets: [String: [CasinoChip]] = [:]
    @State private var confirmedBets: [String: [CasinoChip]] = [:]
    @State private var chipPositions: [CasinoChip.ID: CGPoint] = [:]
    @State private var longPressTimers: [String: Timer] = [:]
    @State private var betAreaTargets: [String: CGPoint] = [:]
    @Binding var showCoinSetting: Bool
    @Binding var isTableInfoLoaded: Bool
    @ObservedObject var timerObject: TimerObject
    let betAreaNameFont: Font = .interSemiBold(size: 14)
    let oddsFont: Font = .interSemiBold(size: 12)
    private let totalHeight = UIScreen.screenHeight * 0.28
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 7), count: 4)
    
    var secondCurrency: String
    @State var totalBetAmount: Int = 0
//    @State private var confirmedBets: [String: [CasinoChip]] = [:]
    @State private var unconfirmedBets: [String: [CasinoChip]] = [:]
    @State private var lastConfirmedBets: [String: [CasinoChip]] = [:]
    // computed property for UI to merge bets
    private var placedBets: [String: [CasinoChip]] {
        gameRoomVM.mergeBets(base: confirmedBets, new: unconfirmedBets)
    }
    // MARK: ‑‑ body
    var body: some View {
        GeometryReader { _ in
            ZStack {
                // main content
                VStack(spacing: 0) {
                    betAreasGrid()
                    BetChipsView(gameRoomVM: gameRoomVM,
                                 showCoinSetting: $showCoinSetting,
                                 chipPositions: $chipPositions,
                                 currency: secondCurrency, cancelAction: {
                        withAnimation(.easeInOut) {
                            unconfirmedBets.removeAll()
                            gameRoomVM.animatingCoins.removeAll()
                        }
                    },confirmAction: {
                        confirmBetAction()
                    }, repeatAction: {repeatPreviousBets()})
                    // flying coins overlay
                    ForEach(gameRoomVM.animatingCoins) { coin in
                        VStack(spacing: 4) {
                            Image(coin.chip.slandingImage)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 15, height: 15)
                                .clipShape(Circle())
                        }
                        .position(coin.currentPosition)
                        .zIndex(1000)
                    }
                }
                // flying coins overlay
                ForEach(gameRoomVM.animatingCoins) { coin in
                    VStack(spacing: 4) {
                        Image(coin.chip.slandingImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 15, height: 15)
                            .clipShape(Circle())
                    }
                    .position(coin.currentPosition)
                    .zIndex(1000)
                }
            }
            .coordinateSpace(name: "ROOT")
        }
        .onChange(of: gameRoomVM.statusEnum) { newStatus in
            self.onChangeStatus(status: newStatus)
        }
        .onChange(of: timerObject.value) { remainingTime in
            gameRoomVM.isValidateTimer = gameRoomVM.validateTimer(totalBetTime: remainingTime)
        }
        .onChange(of: gameRoomVM.isBetRecordSuccess) { newVal in
            DispatchQueue.main.async {
                if let records = gameRoomVM.tableBetInfoResponse?.betRecordVos,
                    !records.isEmpty && (gameRoomVM.statusEnum == .startBetting || gameRoomVM.statusEnum == .opening) {
                    self.gameRoomVM.getSelfBets(
                        from: records,
                        into: &confirmedBets,
                        and: &lastConfirmedBets,
                        playtype: 0,
                        gameId: Int(gameRoomVM.selectedtable?.table.gameID ?? 0)
                    )
                }
            }
        }
    }
    
    // MARK: ‑‑ betting grid
    @ViewBuilder
    private func betAreasGrid() -> some View {
        
        let spacing: CGFloat = 7
        let topPadding: CGFloat = 6
        let bottomPadding: CGFloat = 1
        
        let fullRows   = arrBets.count / 4
        let remainder  = arrBets.suffix(arrBets.count % 4)
        let rowsTotal  = fullRows + (remainder.isEmpty ? 0 : 1)
        
        let rowHeight  = (totalHeight - topPadding - bottomPadding
                          - spacing * CGFloat(max(rowsTotal - 1, 0)))
        / CGFloat(rowsTotal)
        
        VStack(spacing: spacing) {
            
            // 4‑item rows
            ForEach(0..<fullRows, id: \.self) { row in
                let slice = arrBets[row*4 ..< row*4+4]
                LazyVGrid(columns: columns, spacing: 0) {
                    ForEach(slice, id: \.self) { bet in
                        gridItem(bet, height: rowHeight)
                    }
                }
                .frame(height: rowHeight)
                .padding(.top, row == 0 ? topPadding : 0)
            }
            
            // last row (1‑3 items)
            if !remainder.isEmpty {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7),
                                         count: remainder.count),
                          spacing: 0) {
                    ForEach(remainder, id: \.self) { bet in
                        gridItem(bet, height: rowHeight)
                    }
                }
                          .frame(height: rowHeight)
                          .padding(.bottom, bottomPadding)
            }
        }
        .frame(height: totalHeight)
        .padding(.horizontal, 6)
        .background(Color.betAreaBG)
    }
    
    // MARK: ‑‑ individual grid cell
    @ViewBuilder
    private func gridItem(_ bet: BaccaratBetModel, height: CGFloat) -> some View {
        GeometryReader { geo in
            let frame = geo.frame(in: .named("ROOT"))
            let target = CGPoint(x: frame.midX, y: frame.maxY - 8 - 15/2)
            
            ZStack {
                // Base background (enabled or disabled)
                RoundedRectangle(cornerRadius: 8)
                    .fill(gameRoomVM.statusEnum == .startBetting ? Color.betEnableBg : Color.betDisableBg)
                    .frame(height: height)
                
                // Optional image
                if !bet.img.isEmpty {
                    Image(bet.img)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 51, height: 51)
                }
                
                // Bet name and odds
                VStack(spacing: 5) {
                    CustomText(
                        bet.name,
                        textColor: Color(hex: bet.color)
                            .opacity(gameRoomVM.statusEnum == .startBetting ? 1 : 0.5),
                        font: betAreaNameFont,
                        lineLimit: 1,
                        isScaleText: true
                    )
                    .padding(.horizontal, 1)
                    
                    Group {
                        if gameRoomVM.isTableInfoLoaded {
                            CustomText(
                                gameRoomVM.getOddsText(for: bet),
                                textColor: .white.opacity(gameRoomVM.statusEnum == .startBetting ? 1 : 0.5),
                                font: oddsFont
                            )
                        } else {
                            CustomText(
                                gameRoomVM.getOddsPlaceholder(for: bet),
                                textColor: .white.opacity(gameRoomVM.statusEnum == .startBetting ? 1 : 0.5),
                                font: oddsFont
                            )
                        }
                    }
                    .id(gameRoomVM.isTableInfoLoaded)
                }
                
                // Placed chips
                if let chips = placedBets[bet.name], !chips.isEmpty {
                    VStack {
                        Spacer()
                        HStack {
                            ChipStackView(chips: chips, seatNo: gameRoomVM.groupDataResponse?.seatNo ?? "")
                                .padding(.bottom, 8)
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                }
                
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.betViewsBorder, lineWidth: 1.5)
                    .frame(height: height)
            }
            .overlay(
                Group {
                    if gameRoomVM.winningBetNames.contains(bet.name) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white.opacity(0.5))
                            .opacity(gameRoomVM.blinkTrigger ? 0.4 : 0)
                            .animation(
                                Animation.linear(duration: 0.5)
                                    .repeatForever(autoreverses: true),
                                value: gameRoomVM.blinkTrigger
                            )
                    }
                }
            )
            
            .overlay(
                Group {
                    if gameRoomVM.winningBetNames.contains(bet.name) {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.yellow, lineWidth: 1.5)
                    }
                }
            )
            .onTapGesture {
                tryPlaceBet(on: bet.name, target: target)
            }
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.5)
                    .onEnded { _ in
                        tryPlaceBet(on: bet.name, target: target)
                        
                        longPressTimers[bet.name]?.invalidate()
                        longPressTimers[bet.name] = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { _ in
                            tryPlaceBet(on: bet.name, target: target)
                        }
                    }
            )
            
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { _ in
                        longPressTimers[bet.name]?.invalidate()
                        longPressTimers.removeValue(forKey: bet.name)
                    }
            )
            .onAppear {
                DispatchQueue.main.async {
                    betAreaTargets[bet.name] = target
                }
            }   
            
        }
        .frame(height: height)
    }
    private func onChangeStatus(status: GameStatus) {
        if status == .settling {
            if !unconfirmedBets.isEmpty {
                unconfirmedBets.removeAll()
            }
            withAnimation(.easeInOut) {
                confirmedBets.removeAll()
                gameRoomVM.animatingCoins.removeAll()
            }
        } else if status == .startBetting {
            gameRoomVM.stopBlinking()
            gameRoomVM.isCofirmEnabled = false
        } else if status == .opening {
            if !unconfirmedBets.isEmpty {
                unconfirmedBets.removeAll()
            }
        } else if status == .shuffling {
            gameRoomVM.stopBlinking()
            gameRoomVM.isCofirmEnabled = false
            gameRoomVM.isRepeatEnable = false
        }
    }
    private func placeBet(on area: String, target: CGPoint) {
        CoinAnimator.animate(using: CoinAnimationConfig(
            selectedChip: gameRoomVM.selectedChip,
            chipPositions: chipPositions,
            currentBets: unconfirmedBets, 
            betArea: area,
            targetPoint: target,
            gameRoomVM: gameRoomVM,
            commit: { updated in
                // 'updated' here is unconfirmedBets with changes
                print("place_bet updated bets:")
                for (betArea, chips) in updated {
                    let values = chips.map { $0.value ?? 0 }
                    print(" place_bet \(betArea): \(values)")
                }
                unconfirmedBets = updated
            }
        ))
    }

    // Final place chip/Bet with validations
    func tryPlaceBet(on betArea: String, target: CGPoint) {
        if gameRoomVM.statusEnum == .startBetting {
            gameRoomVM.isCofirmEnabled = true
            let chipValue = gameRoomVM.selectedChip?.value ?? 0
            let balance = gameRoomVM.userBalance?.balance ?? 0
            
            // Calculate fresh total of all currently placed chips
            let currentTotal = placedBets
                .flatMap { $0.value }
                .compactMap { $0.value }
                .reduce(0, +)
            
            let newTotal = currentTotal + chipValue
            if Double(newTotal) > balance {
                gameRoomVM.showToast("Insufficient balance".localizable)
                
                longPressTimers[betArea]?.invalidate()
                longPressTimers.removeValue(forKey: betArea)
                return
            }
            if gameRoomVM.validateBetLimit(for: betArea, placedBets: placedBets, confirmedBets: confirmedBets) && gameRoomVM.isValidateTimer {
                placeBet(on: betArea, target: target)
            }
        }
    }

    // MARK: Confirm place bets with validations
    private func confirmBetAction() {
        totalBetAmount = 0
        var arrCoinsVal: [PBBetDetail] = []
        let baccaratBetCodeMap: [String: String] = [
            "PLAYER": "1", "P PAIR": "5", "BANKER": "4", "B PAIR": "8",
            "TIE": "7", "LUCKY 6": "a", "SMALL TIGER": "i", "BIG TIGER": "h",
            "CONTRAST": "g", "BEAR 8": "d", "DRAGON 7": "c"
        ]
        
        for (betName, chips) in unconfirmedBets {
            let totalValue = chips.map { $0.value ?? 0 }.reduce(0, +)
            totalBetAmount += totalValue
            
            if totalValue > 0, let betCode = baccaratBetCodeMap[betName] {
                arrCoinsVal.append(
                    PBBetDetail.with {
                        $0.betCode = betCode
                        $0.betMoney = Double(totalValue)
                    }
                )
            }
        }
        
        if validateBetAmount() && gameRoomVM.isValidateTimer && !arrCoinsVal.isEmpty {
            // send request with only unconfirmedBets
            var req = PBPlaceBetRequest()
            req.bootNo = gameRoomVM.selectedtable?.bootNo ?? ""
            req.groupNo = gameRoomVM.groupDataResponse?.groupNo ?? ""
            req.roundNo = gameRoomVM.selectedtable?.roundNo ?? ""
            req.secondCurrency = gameRoomVM.currency ?? ""
            req.freeStatus = Int32(0)
            req.betDetailList = arrCoinsVal
            gameRoomVM.placeBetPB(req: req)
            
            // merge unconfirmed bets into confirmed bets after successful request
            confirmedBets = gameRoomVM.mergeBets(base: confirmedBets, new: unconfirmedBets)
            lastConfirmedBets = confirmedBets
            // clear unconfirmed bets
            unconfirmedBets.removeAll()
            unconfirmedBets = [:]
        }
    }
    func validateBetAmount() -> Bool {
          let balance = gameRoomVM.userBalance?.balance ?? 0
          return Double(totalBetAmount) <= balance
      }
    
    private func repeatPreviousBets() {
        guard gameRoomVM.statusEnum == .startBetting else { return }

        let repeatedChipsTotal = lastConfirmedBets
            .flatMap { $0.value }
            .compactMap { $0.value }
            .reduce(0, +)

        let unconfirmedChipsTotal = unconfirmedBets
            .flatMap { $0.value }
            .compactMap { $0.value }
            .reduce(0, +)

        let balance = gameRoomVM.userBalance?.balance ?? 0
        let newTotal = Double(repeatedChipsTotal + unconfirmedChipsTotal)

        if newTotal > balance {
            gameRoomVM.showToast("Insufficient balance".localizable)
            return
        }

        var updatedUnconfirmed: [String: [CasinoChip]] = unconfirmedBets

        for (area, chips) in lastConfirmedBets {
            guard let target = betAreaTargets[area] else {
                continue
            }
            gameRoomVM.isCofirmEnabled = true

            for chip in chips {
                let currentChip = chip

                CoinAnimator.animate(using: CoinAnimationConfig(
                    selectedChip: currentChip,
                    chipPositions: chipPositions,
                    currentBets: updatedUnconfirmed,
                    betArea: area,
                    targetPoint: target,
                    gameRoomVM: gameRoomVM,
                    commit: { result in
                        updatedUnconfirmed = result
                        DispatchQueue.main.async {
                            unconfirmedBets = updatedUnconfirmed
                        }
                    }
                ))
            }
        }
    }
}
