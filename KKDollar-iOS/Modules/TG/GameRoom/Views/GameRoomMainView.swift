    //
//  GameRoomMainView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 18/06/25.
//

import SwiftUI
import UIKit

struct GameRoomMainView: View {
    @EnvironmentObject var tgTableListVm: TGTableListViewModel
    @ObservedObject var gameRoomVM: GameRoomViewModel
    @ObservedObject var selectedTable: PBTableWrapper
    @StateObject private var gameListVM = GameListViewModel()
    @State var showQualitySheet: Bool = false
    @State var showCommSheet: Bool = false
    @State var showBetLimit: Bool = false
    @State var showSettings: Bool = false
    @State var showSwitchTable: Bool = false
    @State var showGameRules: Bool = false
    @State private var userSignRTC: String = ""
    @State private var showCoinSetting: Bool = false
    @State private var isTableInfoLoaded: Bool = false
    @State private var chipPositions: [CasinoChip.ID: CGPoint] = [:]
    @State private var gameRuleImageString: String = ""
    @State private var localOddsVo: BacOddsVo?
    @Environment(\.scenePhase) var scenePhase
    var options = [
        (title: "B(Comm.)".localizable,
         description: String(format: "Banker wins by any number of points, payout is 1:0.95, and capital refund on a draw".localizable, "1:1")),
        (title: "B(Comm. Free)".localizable,
         description: String(format: "Banker wins on anything other than 6 points, payout at 1:1; Banker with 6 points payout at 1:0.5 and capital refund on a draw.".localizable, "1:1", "1:0.5"))
     ]
    @Environment(\.presentationMode) var presentationMode

    var videoQualitySheetHeight: CGFloat {
        let rowHeight: CGFloat = 40
        let headerHeight: CGFloat = 40
        let padding: CGFloat = 40
        return CGFloat(gameRoomVM.selectedtable?.info.resolutions.count ?? 0) * rowHeight + headerHeight + padding
    }
//    var commSheetHeight: CGFloat {
//        let rowHeight: CGFloat = 100
//        let headerHeight: CGFloat = 40
//        let padding: CGFloat = 40
//        return CGFloat(casinoDataModel?.gameTableInfoVo?.resolutions?.count ?? 0) * rowHeight + headerHeight + padding
//    }
    var bettingLimitHeight: CGFloat {
        let rowHeight: CGFloat = 20
        let headerHeight: CGFloat = rowHeight * 2
        let devider: CGFloat = 1.5 * 2
        let buttonsHeight: CGFloat = 30 + 16
        let padding: CGFloat = 16 * 2
        let detailCount = tgTableListVm.selectedlimitDetail?.limitPlanVoList
            .first(where: { $0.limitID == gameRoomVM.selectedBetLimit?.betLimitId })?
            .detailVoList
            .count ?? 0
        let detailRowSpacingCount = detailCount - 1
        let spacing: CGFloat = 16 * 3 + CGFloat(10 * detailRowSpacingCount)
        
        return CGFloat(detailCount) * rowHeight + headerHeight + devider + buttonsHeight + padding + spacing
    }
    var settingSheetHeight: CGFloat {
        let rowHeight: CGFloat = 40
        let headerHeight: CGFloat = 50
        let padding: CGFloat = 16 * 2
        let spacing: CGFloat = 16 * 4
        return rowHeight * CGFloat(5) + headerHeight + padding + spacing
    }
   
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ZStack {
                    TableVideoPlayerView(
                        showQualitySheet: $showQualitySheet,
                        shouldVideoLoad: $gameRoomVM.shouldVideoLoad,
                        commText: gameRoomVM.selectedComm == 0 ? "Comm. Free".localizable : "Comm.".localizable,
                        commImg: gameRoomVM.selectedComm == 0 ? .freeComm : .noComm,
                        roomId: gameRoomVM.roomId,
                        placeId: Int(gameRoomVM.selectedtable?.info.placeID ?? 0),
                        userSign: gameRoomVM.userSignatureVideo
                    ) {
                        showCommSheet = true
                    }
//                    .id(gameRoomVM.shouldVideoLoad)
                    .frame(height: (UIScreen.screenHeight*0.38))
                    .environmentObject(gameRoomVM)
                }
//                NiuNiuBettingArea(
//                    arrNiuNiuBets: BetModelConstants.arrNiuNiuBets,
//                    totalHeight: UIScreen.screenHeight * 0.42,
//                    gameRoomVM: gameRoomVM,
//                    showCoinSetting: $showCoinSetting,
//                    secondCurrency: secondCurrency
//                ).frame(height: UIScreen.main.bounds.height * 0.42)

                VStack(spacing: 0) {
                    ZStack(alignment: .bottom) {
                        if gameRoomVM.selectedtable?.table.gameID == GameType.baccarat.rawValue {
                            BaccaratBetAreaView(
                                gameRoomVM: gameRoomVM,
                                arrBets: BetModelConstants.arrBaccaratBets,
                                showCoinSetting: $showCoinSetting,
                                isTableInfoLoaded: $isTableInfoLoaded, timerObject: tgTableListVm.timerArray[selectedTable.tableNo] ?? TimerObject(value: 0),
                                secondCurrency: gameRoomVM.currency ?? "USD"
                                )
                            .frame(height: UIScreen.main.bounds.height * 0.40)
                        } else {
                            DTBetView(
                                gameRoomVM: gameRoomVM,
                                arrBets: BetModelConstants.arrDTBets,
                                playType: Int(gameRoomVM.selectedtable?.table.playType ?? 1),
                                showCoinSetting: $showCoinSetting,
                                secondCurrency: gameRoomVM.currency ?? "USD", timerObject: tgTableListVm.timerArray[selectedTable.tableNo] ?? TimerObject(value: 0)
                            )
                            .frame(height: UIScreen.main.bounds.height * 0.40)
                        }
                        
                        PlayerBankerView(
                            playerCardImage1: gameRoomVM.playerCardImage1,
                            playerCardImage2: gameRoomVM.playerCardImage2,
                            playerCardImage3: gameRoomVM.playerCardImage3,
                            isAddCardPlayer: gameRoomVM.isAddCardPlayer,
                            bankerCardImage1: gameRoomVM.bankerCardImage1,
                            bankerCardImage2: gameRoomVM.bankerCardImage2,
                            bankerCardImage3: gameRoomVM.bankerCardImage3,
                            isAddCardBanker: gameRoomVM.isAddCardBanker,
                            isBaccarat: gameRoomVM.selectedtable?.table.gameID == GameType.baccarat.rawValue,
                            playerPoints: gameRoomVM.playerPoints,
                            bankersPoints: gameRoomVM.bankersPoints,
                            isPlayerWin: gameRoomVM.isPlayerWin,
                            isBankerWin: gameRoomVM.isBankerWin,
                            isTie: gameRoomVM.isTie
                        )
                        .offset(y: gameRoomVM.showOpenCard ? 0 : UIScreen.main.bounds.height * 0.20)
                        .animation(.easeInOut(duration: 0.7), value: gameRoomVM.showOpenCard)
                    }
                    GameMapView(statistics: $selectedTable.tableStatistics, mapObj: self.selectedTable.roapMap)
                }
                .overlay(
                    tgTableListVm.socketStatus != .connected ?
                        Color.black.opacity(0.6)
                            .overlay(
                                SocketDisconnectView(isGameRoomView: true, onTabButtonAction: {
                                    print("Go to Home page")
                                    presentationMode.wrappedValue.dismiss()
                                })
                                    .environmentObject(tgTableListVm)
                            )
                            .frame(maxWidth: .infinity, maxHeight: .infinity) // <- Ensures VStack expands
                        : nil
                )
                Spacer(minLength: 0)
            }
            VStack {
                TopBarView(
                    showBalance: $gameRoomVM.showBalance,
                    showRange: $gameRoomVM.showRange,
                    betLimitAmount: gameRoomVM.selectedBetLimit?.betLimitAmount ?? "-",
                    onTapGesture: { tapType in
                        switch tapType {
                        case .backButton:
                         //   self.gameRoomVM.resetStatistics()
                            print("tapType backButton")
                            AudioManager.stopSound()
                            AudioManager.soundQueue.removeAll()
                        case .settingButton:
                            print("tapType settingButton ")
                            showSettings = true
                        case .historyButton:
                            gameRoomVM.isPresentRecordScreen = true
                            print("tapType historyButton")
                        case .betLimitButton:
                            print("tapType betLimitButton")
                            showBetLimit = true
                        case .switchTable:
                            showSwitchTable = true
                        }
                    }
                ).environmentObject(gameRoomVM)
                .padding(.top, UIApplication.safeAreaTopInset - 10)
                HStack {
                    Spacer()
                    if let timerObj = tgTableListVm.timerArray[selectedTable.tableNo] {
                        CountdownProgressView(status: $selectedTable.gameTableStatus.status, timerObject: timerObj, duration: $selectedTable.gameTableStatus.betSecond)
                    }
                }
                .padding(.trailing, 24)
                Spacer()
            }
            if gameRoomVM.isShowToast {
                BettingTaostStatus(model: gameRoomVM.toastStatus, statusType: gameRoomVM.toastTypetoastType, payoffMoney: gameRoomVM.payOffMoney)
            }
            
            if gameRoomVM.showValidationToast {
                ValidationToastView(gameroomVM: gameRoomVM)
            }
        }
        .edgesIgnoringSafeArea(.all)
        .navigationBarHidden(true)
        .onAppear {
            // These below function call only open game room after install app first time only
            if UserDefaults.standard.object(forKey: UserPreferenceAudioVolumeKeys.keyGameSound.rawValue) == nil {
                AudioVolumeManager.shared.gameSoundVolume = 0.5
                UserDefaults.standard.setValue(0.5, forKey: UserPreferenceAudioVolumeKeys.keyGameSound.rawValue)
            }
            if UserDefaults.standard.object(forKey: UserPreferenceAudioVolumeKeys.keyGameVoice.rawValue) == nil {
                AudioVolumeManager.shared.gameVoiceVolume = 0.5
                UserDefaults.standard.setValue(0.5, forKey: UserPreferenceAudioVolumeKeys.keyGameVoice.rawValue)
            }
            let isDT = self.gameRoomVM.selectedtable?.table.gameID == GameType.dragonTiger.rawValue
            GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: isDT ? .enterD : .enter, addInQueue: true)
            if selectedTable.gameTableStatus.status == 1,
               let timerObj = tgTableListVm.timerArray[selectedTable.tableNo],
               timerObj.value == 0 {
                selectedTable.gameTableStatus.status = 2
            }
        }
        .onDisappear {
            AudioManager.stopSound()
            AudioManager.soundQueue.removeAll()
            gameRoomVM.stopBlinking()
            gameRoomVM.shouldVideoLoad = false
            gameRoomVM.wsExitTabel()
            TRTCManager.shared.destroy()
            gameRoomVM.resetCardImage()
            tgTableListVm.didLeaveTable()
        }
        .onChange(of: tgTableListVm.sessionExpired) { isExpired in
            if isExpired {
                presentationMode.wrappedValue.dismiss()
            }
        }
        .onChange(of: scenePhase) { newPhase in
             if newPhase == .background {
                 gameRoomVM.shouldVideoLoad = false // Reset video play flag
            }
        }
        .onChange(of: selectedTable.gameTableStatus.status) { status in
            print(selectedTable.table.tableNo)
            var tempStatus = status
            if status == 1,
               let timerObj = tgTableListVm.timerArray[selectedTable.tableNo],
               timerObj.value == 0 {
                tempStatus = 2
            }
            selectedTable.gameTableStatus.status = tempStatus
            print("Status changed: \(status) \(gameRoomVM.statusEnum)")
            gameRoomVM.updateStatus(from: Int(tempStatus))
            print("onchangeStatus GameRoom")
            gameRoomVM.onchangeStatus()
        }
        .onChange(of: selectedTable.history) { history in
            if let newResult = history.last {
                self.gameRoomVM.updateWinningBets(from: newResult.result, isFirstTime: gameRoomVM.isFirstTime)
            }
        }
        .fullScreenCover(isPresented: $gameRoomVM.isPresentRecordScreen) {
            RecordsContainerView(casinoData: gameRoomVM.selectedtable,
                                 lobbyCurrency: gameRoomVM.currency ?? "USD")
                .environmentObject(gameRoomVM)
        }
        .bottomSheet2(isPresented: $showSwitchTable, detents: [
            .fixed(Int(UIScreen.screenHeight - (UIScreen.screenHeight*0.38) - 35)), .large], shouldScrollExpandSheet: true, cornerRadius: 25,
                     showNavigationBar: false, content: {
            SwitchTableSheetView(isOpen: $showSwitchTable)
                .environmentObject(tgTableListVm)
                .environmentObject(gameRoomVM)

        })
        .bottomSheet2(isPresented: $showQualitySheet, detents: [
            .fixed(Int(videoQualitySheetHeight))], shouldScrollExpandSheet: false,
                      cornerRadius: 25,
                      showNavigationBar: false
        ) {
            VideoQualityListView(isOpen: $showQualitySheet)
                .environmentObject(gameRoomVM)
        }
        .bottomSheet2(isPresented: $showCommSheet, detents: [.medium],
                      shouldScrollExpandSheet: true,
                      cornerRadius: 25,
                      showNavigationBar: false
        ) {
            CommissionView(selectedOption: gameRoomVM.selectedComm == 0 ? 1 : 0, isOpen: $showCommSheet, options: options) { status in
                tgTableListVm.saveUserPreference(freeStatus: status) {
                    gameRoomVM.selectedComm = status
                    showCommSheet = false
                }
            }
        }
        .bottomSheet2(isPresented: $showCoinSetting, detents: [.medium, .large],
                     shouldScrollExpandSheet: true,
                     cornerRadius: 25,
                     showNavigationBar: false) {

            ChipSelectionSheetView(gameRoomVM: gameRoomVM, showCoinSetting: $showCoinSetting, currency: gameRoomVM.currency ?? "USD")

        }
        .bottomSheet2(isPresented: $showBetLimit, detents: [.fixed(Int(bettingLimitHeight)), .large],
                      shouldScrollExpandSheet: true,
                      cornerRadius: 25,
                      showNavigationBar: false) {
            TableBettingLimitView(
                isOpen: $showBetLimit,
                limitPlanVoList: tgTableListVm.selectedlimitDetail?.limitPlanVoList,
                selectedLimitID: Int(gameRoomVM.selectedBetLimit?.betLimitId ?? 0)) { limitPlanVo in
                    tgTableListVm.saveUserPreference(planID: Int(limitPlanVo.limitID)) {
                        gameRoomVM.selectedBetLimit = SelectedBetLimitWrapModel(betLimitId: limitPlanVo.limitID, betLimitAmount: limitPlanVo.name)
                        showBetLimit = false
                    }
            }
        }
        .bottomSheet2(isPresented: $showSettings, detents: [.fixed(Int(settingSheetHeight)), .medium],
                    shouldScrollExpandSheet: true,
                    cornerRadius: 25,
                    showNavigationBar: false) {
            GameRoomSettingView(isOpen: $showSettings, onGameRulesClicked: {
                gameRoomVM.getGameRules(gameId: Int(gameRoomVM.selectedtable?.table.gameID ?? -1), playType: Int(selectedTable.table.playType)) { success, img in
                        if success {
                            gameRuleImageString = img
                            showGameRules = true
                        }
                    }
            }, videoOnOffAction: { isOn in
                print("sdsdsds1 \(isOn)")
            }).environmentObject(gameRoomVM)
            .fullScreenCover(isPresented: $showGameRules) {
                GameRulesSheetView(
                    isOpen: $showGameRules,
                    imageString: $gameRuleImageString
                ).environmentObject(gameRoomVM)
            }
        }
    }
}
