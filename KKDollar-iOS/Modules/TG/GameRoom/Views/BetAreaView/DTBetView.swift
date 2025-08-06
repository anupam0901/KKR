//
//  DTBetView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 19/06/25.
//

// swiftlint:disable type_body_length
import SwiftUI

struct DTBetView: View {
    @ObservedObject var gameRoomVM: GameRoomViewModel
    var arrBets: [DTBetModel]
    
    @State private var longPressTimers: [String: Timer] = [:]
    @State private var confirmedBets: [String: [CasinoChip]] = [:]
    @State private var chipPositions: [CasinoChip.ID: CGPoint] = [:]
    @State private var unconfirmedBets: [String: [CasinoChip]] = [:]
    @State var arrCoinsVal: [PBBetDetail] = []
    let playType: Int
    @Binding var showCoinSetting: Bool
    var secondCurrency: String
    @State private var betAreaTargets: [String: CGPoint] = [:]
    @ObservedObject var timerObject: TimerObject
    private let totalHeight = UIScreen.main.bounds.height * 0.28
    private let oddsFont: Font = .interSemiBold(size: 12)
    private let betAreaNameFont: Font = .interSemiBold(size: 14)
    @State private var lastConfirmedBets: [String: [CasinoChip]] = [:]
    // computed property for UI to merge bets
    private var placedBets: [String: [CasinoChip]] {
        gameRoomVM.mergeBets(base: confirmedBets, new: unconfirmedBets)
    }
    private var indices: [Int] {
        playType == 1 ? [0, 1, 3, 4] : [2, 3, 4]
    }
    @State var totalBetAmount: Int = 0
    var body: some View {
        VStack(spacing: 0) {
            betAreasGrid()
            BetChipsView(
                gameRoomVM: gameRoomVM,
                showCoinSetting: $showCoinSetting,
                chipPositions: $chipPositions, currency: secondCurrency, cancelAction: {
                    withAnimation(.easeInOut) {
                        unconfirmedBets.removeAll()
                        gameRoomVM.animatingCoins.removeAll()
                    }
                }, confirmAction: {
                    confirmBetAction()
                }, repeatAction: { repeatPreviousBets() })
        }
        .overlay(flyingCoinsOverlay)
        .coordinateSpace(name: "ROOT")
        .onChange(of: gameRoomVM.statusEnum) { newStatus in
            onChangeStatus(status: newStatus)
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
                        playtype: playType,
                        gameId: Int(gameRoomVM.selectedtable?.table.gameID ?? 0)
                    )
                }
            }
        }
    }
    
    private var flyingCoinsOverlay: some View {
        ForEach(gameRoomVM.animatingCoins) { coin in
            Image(coin.chip.slandingImage)
                .resizable().scaledToFit()
                .frame(width: 15, height: 15)
                .clipShape(Circle())
                .position(coin.currentPosition)
                .zIndex(1000)
        }
    }
    
    // grid
    @ViewBuilder
    private func betAreasGrid() -> some View {
        
        let spacing: CGFloat = 7
        let rowHeight = (totalHeight - 12 - spacing) / 2
        let cols = [GridItem(.flexible(), spacing: spacing),
                    GridItem(.flexible(), spacing: 0)]
        
        ZStack {
            Color.betAreaBG.frame(height: totalHeight)
            
            VStack(spacing: spacing) {
                if playType == 1 {                    // 4 areas
                    LazyVGrid(columns: cols, spacing: 6) {
                        ForEach(indices.prefix(2), id: \.self) { i in
                            cell(arrBets[i], h: rowHeight)
                        }
                    }
                    .frame(height: rowHeight)
                    .padding(.top, 6)
                    
                    LazyVGrid(columns: cols, spacing: 6) {
                        ForEach(indices.suffix(2), id: \.self) { i in
                            cell(arrBets[i], h: rowHeight)
                        }
                    }
                    .frame(height: rowHeight)
                    .padding(.bottom, 6)
                    
                } else {                              // 3 areas
                    cell(arrBets[indices[0]], h: rowHeight)
                         .frame(maxWidth: .infinity)
                         .padding(.top, 6)
                    
                    LazyVGrid(columns: cols, spacing: 0) {
                        ForEach(indices.suffix(2), id: \.self) { i in
                            cell(arrBets[i], h: rowHeight)
                        }
                    }
                    .frame(height: rowHeight)
                    .padding(.bottom, 6)
                }
            }
            .padding(.horizontal, 6)
        }
    }
    
    // single cell
    @ViewBuilder
    private func cell(_ item: DTBetModel,
                      h: CGFloat,
                      customName: String? = nil,
                      customColor: String? = nil) -> some View {
        
        GeometryReader { geo in
            let frame = geo.frame(in: .named("ROOT"))
            let size: CGFloat = 15
            let pad: CGFloat = 8
            let target = CGPoint(x: frame.midX,
                                 y: frame.maxY - pad - size/2)
            
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(gameRoomVM.statusEnum == .startBetting ? Color.betEnableBg : Color.betDisableBg).frame(height: h)
                
                if !item.img.isEmpty {
                    Image(item.img).resizable()
                        .scaledToFit()
                        .frame(width: 51, height: 51)
                }
                
                VStack(spacing: 5) {
                    CustomText(
                        item.name.uppercased(),
                        textColor: Color(hex: item.color).opacity(gameRoomVM.statusEnum == .startBetting ? 1 : 0.5),
                        font: betAreaNameFont,
                        lineLimit: 1,
                        isScaleText: true
                    )
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 1)
                    Group {
                        if gameRoomVM.isTableInfoLoaded {
                            CustomText(gameRoomVM.getOddsText(for: item), textColor: .white.opacity(gameRoomVM.statusEnum == .startBetting ? 1 : 0.5), font: oddsFont)
                        } else {
                            CustomText(gameRoomVM.getOddsPlaceholder(for: item), textColor: .white.opacity(gameRoomVM.statusEnum == .startBetting ? 1 : 0.5), font: oddsFont)
                        }
                    }
                    .id(gameRoomVM.isTableInfoLoaded)
                }
                if let chips = placedBets[item.name], !chips.isEmpty {
                    VStack {
                        Spacer()
                        ChipStackView(chips: chips, seatNo: gameRoomVM.groupDataResponse?.seatNo ?? "")
                            .padding(.bottom, 8)
                    }
                }
                
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.betViewsBorder, lineWidth: 1.5)
                    .frame(height: h)
                
            }
            .overlay(
                Group {
                    if gameRoomVM.winningBetNames.contains(item.name) {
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
                    if gameRoomVM.winningBetNames.contains(item.name) {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.yellow, lineWidth: 1.5)
                    }
                }
            )
            .onTapGesture {
                tryPlaceBet(on: item.name, target: target)
            }
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.5)
                    .onEnded { _ in
                        tryPlaceBet(on: item.name, target: target)
                        longPressTimers[item.name]?.invalidate()
                        longPressTimers[item.name] = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { _ in
                            tryPlaceBet(on: item.name, target: target)
                        }
                    }
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { _ in
                        longPressTimers[item.name]?.invalidate()
                        longPressTimers.removeValue(forKey: item.name)
                    }
            )
            .onAppear {
                DispatchQueue.main.async {
                    betAreaTargets[item.name] = target
                }
            }
        }
        .frame(height: h)
       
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
                print("place_bet updated bets:")
                for (betArea, chips) in updated {
                    let values = chips.map { $0.value ?? 0 }
                    print(" place_bet \(betArea): \(values)")
                }
                unconfirmedBets = updated
            }

        ))
    }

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
        let dragonTigerBetCodeMap: [String: String] = [
            "TIE": "7",
            "DRAGON": "4",
            "TIGER": "1",
            "PAIR": "5",
            "SUITED PAIR": "7"
        ]
        for (betName, chips) in unconfirmedBets {
            let totalValue = chips.map { $0.value ?? 0 }.reduce(0, +)
            totalBetAmount += totalValue
            if totalValue > 0, let betCode = dragonTigerBetCodeMap[betName] {
                arrCoinsVal.append(
                    PBBetDetail.with {
                        $0.betCode = betCode
                        $0.betMoney = Double(totalValue)
                    }
                )
            }
        }
        if validateBetAmount() && gameRoomVM.isValidateTimer && !arrCoinsVal.isEmpty {
            var req = PBPlaceBetRequest()
            req.bootNo = gameRoomVM.selectedtable?.bootNo ?? ""
            req.groupNo = gameRoomVM.groupDataResponse?.groupNo ?? ""
            req.roundNo = gameRoomVM.selectedtable?.roundNo ?? ""
            req.secondCurrency = gameRoomVM.currency ?? ""
            req.freeStatus = Int32(0)
            req.betDetailList = arrCoinsVal
            gameRoomVM.placeBetPB(req: req)

            confirmedBets = gameRoomVM.mergeBets(base: confirmedBets, new: unconfirmedBets)
            lastConfirmedBets = confirmedBets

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
