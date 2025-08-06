//
//  GameRoomViewModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 27/06/25.
//
import Foundation
import SwiftUI
import Combine
@MainActor
class GameRoomViewModel: ObservableObject {
    private var cancellables = Set<AnyCancellable>()
    let roadMapsKK = RoadMapsKK()
    private let repository: TGDataRepository
    private var chipManager: ChipManager!
    private var oddsManager: OddsManager!
    private var videoManager: VideoManager!
    private var gameRoomRequestManager: GameRoomRequestManager!
    private var recordsManager: RecordsManager!
    @Published var chips: [CasinoChip] = []
    @Published var selectedChips: [CasinoChip] = []
    @Published var animatingCoins: [AnimatingCoin]  = []
    @Published var previewedBets: [String: [CasinoChip]] = [:]
    @Published var arrayChips: [Int32] = []
    @Published var selectedChip: CasinoChip?
    var isChipSelectionSet: Bool = false
    @Published var isCofirmEnabled: Bool = false
    @Published var selectedQuality: PBResolution?
    @Published var userSignatureVideo: PBUserSignatureResponse?
    @Published var isRepeatEnable: Bool = false
    @Published var bacOddsVo: BacOddsVo?
    // View Header Details
    @Published var showBalance = false
    @Published var showRange = true
    @Published var currencySymbol = "$"
    @Published var balance = "0.00"
    @Published var selectedBetLimit: SelectedBetLimitWrapModel?
    @Published var selectedComm: Int = 0

    @Published var currency: String?
    @Published var oddsDisplayText: String = "1: 0"
    @Published var isPresentRecordScreen: Bool = false
    @Published var isTableInfoLoaded: Bool = false
    
    // Record data
    @Published var betRecordData: RecordListData?
    @Published var betRecordResultList: [PageResultData] = []
    @Published var recordMoneyListResponse: MoneyChangeListResponse?
    @Published var moneyChangeList: [MoneyChangeData] = []
    
    // Record Details data
    @Published var filterCount: Int = 0
    @Published var recordDetailsList: [RecordDetailsData] = []
    
    @Published var cardResult: PBCardPush?
    
    // Game Setting
    @Published var shouldVideoLoad: Bool = false

    @Published var isSoundActive = true
    @Published var isFirstTime = true
    @Published var defaultGameVoice: Double = 0.5
    @Published var defaultSoundEffect: Double = 0.5
    
    @Published var selectedGameVoice: Float = 0
    @Published var selectedSoundEffect: Float = 0
        
    @Published var  selectedChipIndex: Int = 0
    @Published var oddsTextMap: [String: String] = [:]
    
    @Published var playerCardImage1: String = ""
    @Published var playerCardImage2: String = ""
    @Published var playerCardImage3: String = ""
    @Published var bankerCardImage1: String = ""
    @Published var bankerCardImage2: String = ""
    @Published var bankerCardImage3: String = ""
    
    @Published var playerPoints: Int = 0
    @Published var bankersPoints: Int = 0
//    @Published var userMoney: Double?
    @Published var showOpenCard: Bool = false
    
    @Published var isPlayerWin: Bool = false
    @Published var isBankerWin: Bool = false
    @Published var isTie: Bool = false
    
    @Published var isAddCardPlayer: Bool = false
    @Published var isAddCardBanker: Bool = false
    @Published var statusEnum: GameStatus = .settling
    @Published var winningBetNames: Set<String> = []
    @Published var blinkTrigger: Bool = false
    var blinkTimer: Timer?
    @Published var isShowToast: Bool = false
    @Published var showValidationToast: Bool = false
    @Published var toastMessage: String = ""
    @Published var toastStatus: BettingToastModel?
    @Published var selectedtable: PBTableWrapper?
    @Published var groupDataResponse: PBTableGroupResponse?
    @Published var tableBetInfoResponse: PBTableBetInfoResponse?
    @Published var userBalance: PBUserBalanceResponse?
    @Published var selectedlimitDetail: PBGameLimitDetail?
    @Published var roomId: String = ""
    @Published var payOffMoney: String = ""
    @Published var toastTypetoastType: TypeStatus = .none
    @Published var selectedOddsList: [PBOdds] = []
    @Published var socketStatus: WSConnectionStatus = .disconnected
    @Published var isValidateTimer: Bool = false
    @Published var isBetRecordSuccess: Bool = false
    @Published var internetPing: InternetPing?
    @Published var videoTableViewReload: String?

    init(repository: TGDataRepository) {
        self.repository = repository
        // Inject self into manager after initialization
        self.chipManager = ChipManager(viewModel: self)
        self.oddsManager = OddsManager(viewModel: self)
        self.videoManager = VideoManager(viewModel: self)
        self.gameRoomRequestManager = GameRoomRequestManager(viewModel: self)
        self.recordsManager = RecordsManager(viewModel: self)

        repository.$userBalance
            .assign(to: &$userBalance)
//        
//        repository.$userMoney
//            .sink { money in
//                self.userMoney = money
//            }
//            .store(in: &cancellables)
//        
        repository.$selectedCurrency
            .assign(to: &$currency)
        
        repository.$selectedTable
            .dropFirst()
           // .removeDuplicates() // avoid redundant requests but need to make pbtablewrapper equatable (removeDuplicates() if Equatable)
            .sink { [weak self] table in
                guard let self = self, let table = table else { return }
                self.selectedtable = table
                self.resetCardImage()
                self.gameRoomRequest()
            }
            .store(in: &cancellables)
        
        repository.$userSignatureVideo
            .assign(to: &$userSignatureVideo)
        
        repository.$arrayChips
            .assign(to: &$arrayChips)
        
        repository.$cardResult
            .dropFirst()
            // .removeDuplicates() // Optional, if PBCardResult is Equatable and you want to ignore duplicate values
            .sink { [weak self] card in
                guard let self = self, let card, self.selectedtable != nil else { return }
                let type = card.location
                let result = card.result
                let point = Int(card.point)
                self.showCardResult(type, result, point: point, isSound: card.isFirst)
            }
            .store(in: &cancellables)
        
        repository.$payOffPush
            .sink { payoff in
                if let payOff = payoff {
                    
                     if payOff.totalPayoffMoney > 0 && payoff?.tableNo == self.selectedtable?.tableNo {
                        let symbol = self.userBalance?.symbol ?? "$"
                        let money = payOff.totalPayoffMoney.afterDecimal2DigitNoZero
                        self.payOffMoney = "\(symbol)\(money)"
                            self.showToastStatus("Receive payout", statusType: .payout)
                    }
                }
            }
            .store(in: &cancellables)
        
        repository.$addCardResult
            .dropFirst()
            .sink { [weak self] card in
                if let card, self?.selectedtable != nil {
                    if card.location == "player" && self?.isAddCardPlayer == false {
                        // show player third card
                        self?.isAddCardPlayer = true
                        GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: .playerDraw, addInQueue: true)
                    } else if card.location == "banker" && self?.isAddCardBanker == false {
                        // show banker third card
                        self?.isAddCardBanker = true
                        GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: .bankerDraw, addInQueue: true)
                    }
                    
                }
            }
            .store(in: &cancellables)
        
        repository.$selectedlimitDetail
            .sink { [weak self] selectedlimitDetail in
                guard let self = self else { return }
                self.selectedlimitDetail = selectedlimitDetail
                if let preference = self.repository.selectedTable?.table.userPreference.first(where: { $0.currency == self.currency }) {
                    self.selectedBetLimit?.betLimitId = preference.planID
                    self.selectedComm = Int(preference.userFreeStatus)
                }
                if let matched = selectedlimitDetail?.limitPlanVoList.compactMap({ $0 }).first(where: { $0.limitID == self.selectedBetLimit?.betLimitId }) {
                    self.selectedBetLimit?.betLimitAmount = matched.name
                } else if let fallback = selectedlimitDetail?.limitPlanVoList.first {
                    self.selectedBetLimit = SelectedBetLimitWrapModel(betLimitId: fallback.limitID, betLimitAmount: fallback.name)
                }
            }
            .store(in: &cancellables)
        
        repository.$oddsMap
            .combineLatest(repository.$selectedTable)
            .sink { [weak self] newMap, selectedTable in
                guard let self = self,
                      let selectedTable = selectedTable else {
                    print("⚠️ Waiting for selectedTable, gameType or gameId")
                    return
                }
                
                let playType = selectedTable.table.playType
                let oddsList = newMap[Int32(selectedtable?.table.gameID ?? 0)] ?? []
                
                self.selectedOddsList = oddsList
                print("✅ selectedOddsList updated for gameID: \(String(describing: selectedtable?.table.gameID)), odds count: \(oddsList.count)")
                
                guard oddsList.contains(where: { $0.playType == playType }) else {
                    print("⚠️ oddsList does not contain playType: \(playType)")
                    return
                }
                
                if selectedtable?.table.gameID == Int32(GameType.baccarat.rawValue) {
                    self.updateOddsText(for: BetModelConstants.arrBaccaratBets)
                } else {
                    self.updateOddsText(for: BetModelConstants.arrDTBets)
                }
            }
            .store(in: &cancellables)
            $currency
            .sink { currency in
                self.initializeChips(currency: currency ?? "USD")
            }
            .store(in: &cancellables)
        repository.$isOddsLoaded
            .assign(to: &$isTableInfoLoaded)
        
        repository.$connectionStatus
            .assign(to: &$socketStatus)
    }
    
    // chipManager
    func initializeChips(currency: String) {
        self.chipManager.initializeChips(currency: currency)
    }
    func loadChips(currency: String = "USD") {
        self.chipManager.loadChips(currency: currency)
    }
    
    func saveChips(currency: String, chips: [CasinoChip], selectedIndex: Int) {
        self.chipManager.saveChips(currency: currency, chips: chips, selectedIndex: selectedIndex)
    }
    
    func sortSelectedChips(_ chips: [CasinoChip]) {
        self.chipManager.sortSelectedChips(chips)
    }
    func getChipsForBetRecord(for amount: Int) -> [CasinoChip] {
        self.chipManager.getChipsForBetRecord(for: amount)
    }
     func getSelfBets(
        from records: [PBTableBetRecord],
        into confirmedBets: inout [String: [CasinoChip]],
        and lastConfirmedBets: inout [String: [CasinoChip]], playtype: Int, gameId: Int
    ) {
        self.chipManager.getSelfBets(from: records, into: &confirmedBets, and: &lastConfirmedBets, playtype: playtype, gameId: gameId)
    }
    // odds Manager
    func updateOddsText<T: BetRepresentable>(for bets: [T]) {
        self.oddsManager.updateOddsText(for: bets)
    }
    
    func getOddsText<T: BetRepresentable>(for bet: T) -> String {
        return self.oddsManager.getOddsText(for: bet)
    }
    
    func getOddsPlaceholder<T: BetRepresentable>(for bet: T) -> String {
        return self.oddsManager.getOddsPlaceholder(for: bet)
    }
    
    func updateBankerDisplay(useBankerFree: Bool) {
        self.oddsManager.updateBankerDisplay(useBankerFree: useBankerFree)
    }
    
    func updateStatus(from value: Int) {
        if let newStatus = GameStatus(rawValue: value) {
            statusEnum = newStatus
        } else {
            // Optional: handle unexpected values
            print("⚠️ Unknown game status received: \(value)")
        }
    }
     func resetStatistics() {
         self.selectedtable?.tableStatistics.roundNum = 0
         self.selectedtable?.tableStatistics.bankerNum = 0
         self.selectedtable?.tableStatistics.playerNum = 0
         
         self.selectedtable?.tableStatistics.tieNum = 0
         self.selectedtable?.tableStatistics.bankerPairNum = 0
         self.selectedtable?.tableStatistics.playerPairNum = 0
         
         self.selectedtable?.tableStatistics.lucky6Num = 0
         self.selectedtable?.tableStatistics.littleTigerNum = 0
         self.selectedtable?.tableStatistics.bigTigerNum = 0
         
         self.selectedtable?.tableStatistics.dragon7Num = 0
         self.selectedtable?.tableStatistics.bear8Num = 0
         self.selectedtable?.tableStatistics.contrastNum = 0
         
         self.selectedtable?.tableStatistics.tigerNum = 0
         self.selectedtable?.tableStatistics.dragonNum = 0
         self.selectedtable?.tableStatistics.pairNum = 0
     }
    
    func validateBetLimit(for betArea: String, placedBets: [String: [CasinoChip]], confirmedBets: [String: [CasinoChip]]) -> Bool {
        let gType = GameType(rawValue: selectedtable?.table.gameID ?? 101)
        guard let gameType = gType,
              let chipValue = self.selectedChip?.value else {
            return false
        }
        
        let playIdMapping: [String: String]
        switch gameType {
        case .baccarat:
            playIdMapping = [
                "PLAYER": "1", "BANKER": "4", "TIE": "7",
                "P PAIR": "5", "B PAIR": "8",
                "LUCKY 6": "a", "SMALL TIGER": "i", "BIG TIGER": "h",
                "CONTRAST": "g", "BEAR 8": "d", "DRAGON 7": "c"
            ]
        case .dragonTiger:
            playIdMapping = [
                "DRAGON": "4", "TIE": "7",
                "TIGER": "1",
                "PAIR": "5",
                "SUITED PAIR": "7"
            ]
        }
        
        guard let playId = playIdMapping[betArea] else {
            return false
        }
        
        let limitMap = buildSelectedLimitMap()
        let total = placedBets[betArea]?.compactMap({ $0.value }).reduce(0, +) ?? 0
        //        let confirmed = confirmedBets[betArea]?.compactMap({ $0.value }).reduce(0, +) ?? 0
        let nextTotal = total + chipValue
        
        if let (minLimit, maxLimit) = limitMap[playId] {
            if total == 0 && chipValue < Int(minLimit) {
                self.showToast("The Betting Amount Is Below The Betting Limit".localizable)
                return false
            }
            if nextTotal > Int(maxLimit) {
                self.showToast("The betting amount is higher than the betting limit".localizable)
                return false
            }
        }
        
        return true
    }
    
    func validateTimer(totalBetTime: Int) -> Bool {
        if totalBetTime >= 2 {
            return true
        } else {
            return false
        }
    }
    
    func mergeBets(base: [String: [CasinoChip]], new: [String: [CasinoChip]]) -> [String: [CasinoChip]] {
        var merged = base
        for (betArea, chips) in new {
            var existing = merged[betArea] ?? []
            existing.append(contentsOf: chips)
            merged[betArea] = existing
        }
        return merged
    }

    private func buildSelectedLimitMap() -> [String: (Double, Double)] {
        guard let selectedPlan = repository.selectedlimitDetail?.limitPlanVoList.first(where: { $0.limitID == self.selectedBetLimit?.betLimitId })
        else {
            return [:]
        }
        
        var map: [String: (Double, Double)] = [:]
        for detail in selectedPlan.detailVoList {
            let playID = detail.playID
            let min = detail.min
            let max = detail.max
            map[playID] = (min, max)
        }
        
        return map
    }

    func showToast(_ msg: String, duration: TimeInterval = 2.0) {
        withAnimation(.easeInOut(duration: 0.2)) {
            toastMessage = msg
            if !showValidationToast {
                showValidationToast = true
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            withAnimation(.easeInOut(duration: 0.2)) {
                self.showValidationToast = false
            }
        }
    }
   
    func onchangeStatus(isSound: Bool = true) {
        switch self.statusEnum {
        case .startBetting:
            self.resetCardImage()
            if isSound == true {
                self.showToastStatus(statusType: .startBet, isSound: isSound)
            }
        case .opening:
            self.showOpenCard = true
            if isSound == true {
                self.showToastStatus(statusType: .stopBet, isSound: isSound)
            }
        case .settling, .settled:
            break
        case .shuffling:
            self.resetCardImage()
            self.resetStatistics()
        }
    }
    
}

// MARK: Video manager
extension GameRoomViewModel {
    
    func startVideo(resolution: PBResolution?) {
        self.videoManager.startVideo(resolution: resolution)
    }
}
// MARK: API calling only (Request)
extension GameRoomViewModel {
    
    func getEnterTableGroupDataPB(gameId: Int32, placeId: Int32, tableNo: String, currency: String, completion: @escaping (Bool) -> Void) {
        self.gameRoomRequestManager.getEnterTableGroupDataPB(gameId: gameId, placeId: placeId, tableNo: tableNo, currency: currency, completion: completion)
    }
    
    func getTableBetInfoPB(groupNo: String, currency: String, completion: @escaping (Bool) -> Void) {
        self.gameRoomRequestManager.getTableBetInfoPB(groupNo: groupNo, currency: currency, completion: completion)
    }
    
    func placeBetPB(req: PBPlaceBetRequest) {
        self.gameRoomRequestManager.placeBetPB(req: req)
    }
    
    func getGameRules(gameId: Int, playType: Int, completion: @escaping (_ success: Bool, _ imgString: String) -> Void) {
        self.gameRoomRequestManager.getGameRules(gameId: gameId, playType: playType, completion: completion)
    }
    
    func getChipsFromPB(arrChips: [Int32], secondCurrency: String, completion: @escaping (_ success: Bool) -> Void) {
        self.gameRoomRequestManager.getChipsFromPB(arrChips: arrChips, secondCurrency: secondCurrency, completion: completion)
    }
    func saveChipsPB(currency: String, chipList: [Int32]) {
        self.gameRoomRequestManager.saveChipsPB(currency: currency, chipList: chipList)
    }
    
    func wsExitTabel() {
        var req: PBExitTableRequest = PBExitTableRequest()
        req.gameID = Int32(selectedtable?.table.gameID ?? 0)
        req.placeID = Int32(selectedtable?.info.placeID ?? 0)
        req.tableNo = selectedtable?.tableNo ?? ""
        req.currency = selectedtable?.tableNo ?? ""
        
        TGDataRepository.shared.wsExitTable(req: req) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌  error: \(errorResponse.message) (code: \(errorResponse.code))")
                case .exitTable(let response):
                    print("✅ exitTable response: \(response)")
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }
}
// MARK: Bet record Manager
extension GameRoomViewModel {
    func getRecordList(data: RequestGetRecord,
                       completion: @escaping (_ isFinish: Bool) -> Void) {
        self.recordsManager.getRecordList(data: data, completion: completion)
    }
    func getChangeMoneyList(pageSize: Int,
                            currentPage: Int,
                            startDate: String,
                            endDate: String,
                            completion: @escaping (_ isFinish: Bool) -> Void) {
        self.recordsManager.getChangeMoneyList(pageSize: pageSize,
                                                       currentPage: currentPage,
                                                       startDate: startDate,
                                                       endDate: endDate,
                                                       completion: completion)
    }
    func getRecordDetail(data: PageResultData, completion: @escaping (_ isFinish: Bool) -> Void) {
        self.recordsManager.getRecordDetail(data: data, completion: completion)
    }
    
    func getGameNameListFromAPI(completion: @escaping (_ isFinish: Bool, _ list: [GameFilterListInfo]) -> Void) {
        self.recordsManager.getGameNameListFromAPI(completion: completion)
    }
    
    func getTableNumberFromAPI(gameId: String, completion: @escaping (_ isFinish: Bool, _ list: [GameFilterListInfo]) -> Void) {
        self.recordsManager.getTableNumberFromAPI(gameId: gameId, completion: completion)
    }
    
    func getCurrencyFromAPI(completion: @escaping (_ isFinish: Bool, _ list: [GameFilterListInfo]) -> Void) {
        self.recordsManager.getCurrencyFromAPI(completion: completion)
    }
}

extension GameRoomViewModel {
    func gameRoomRequest() {
        CustomLoader.show(autoHide: true)
        isFirstTime = true
        let group = DispatchGroup()
        self.internetPing = nil
        if self.selectedtable?.info.videoType.lowercased() == "rtc" {
            if let defaultQuality = self.selectedtable?.info.resolutions.first(where: { $0.resolution.contains("480") == true }) {
                self.startVideo(resolution: defaultQuality)
            } else if let quality = self.selectedtable?.info.resolutions.first {
                self.startVideo(resolution: quality)
            } else {
                var quality = PBResolution()
                quality.resolution = "-"
                quality.roomName = self.selectedtable?.tableNo ?? ""
                self.startVideo(resolution: quality)
                print("⛔️⛔️⛔️ TRTCManager Video type is RTC but resolutions not available ⛔️⛔️⛔️ for Table \(self.selectedtable?.tableNo ?? "")")
            }
            TRTCManager.shared.pingUpdateHandler = { [weak self] ping, isGoodInternet in
                guard let self = self else { return }
                self.setupPingDataUI(pingInMilliseconds: Int(ping), isStableInternet: isGoodInternet)
            }
        } else {
            self.shouldVideoLoad = false
            if let defaultQuality = self.selectedtable?.info.resolutions.first(where: { $0.resolution.contains("480") == true }) {
                self.selectedQuality = defaultQuality
            } else if let quality = self.selectedtable?.info.resolutions.first {
                self.selectedQuality = quality
            } else {
                self.selectedQuality = nil
            }
            print("⛔️⛔️⛔️ Video type is not RTC. Type is \(self.selectedtable?.info.videoType ?? "") ⛔️⛔️⛔️")
        }
        
        group.enter()
        self.getEnterTableGroupDataPB(
            gameId: Int32(selectedtable?.table.gameID ?? 0),
            placeId: self.selectedtable?.info.placeID ?? 0,
            tableNo: self.selectedtable?.tableNo ?? "",
            currency: self.currency ?? "USD"
        ) { success in
            if success {
                group.leave()
                
                group.enter()
                self.getTableBetInfoPB(groupNo: self.groupDataResponse?.groupNo ?? "", currency: self.currency ?? "USD") { success in
                    if success {
                        self.isBetRecordSuccess = success
                        group.leave()
                    } else {
                        self.isBetRecordSuccess = success
                        group.leave()
                    }
                }
            } else {
                group.leave()
            }
        }
        
        self.selectedBetLimit = nil
        self.selectedlimitDetail = nil
        if let limitDetail = repository.filteredTables.first(where: {$0.gameId == Int(self.selectedtable?.table.gameID ?? 0 )})?
            .gameLimitDetails?.first(where: { $0.currency == self.currency }) {
            // filter to get game limit detail from session table by game id and base on currency
            self.selectedlimitDetail = limitDetail
        } else {
            var req = PBGameLimitDetailsRequest()
            req.currency = self.currency ?? "USD"
            req.gameID = Int32(selectedtable?.table.gameID ?? 0)
            group.enter()
            repository.wsGetBetLimitDetail(req: req) { response in
                DispatchQueue.main.async {
                    switch response {
                    case .error(let errorResponse):
                        print("❌❌❌ limitDetails error: \(errorResponse.message) (code: \(errorResponse.code))")
                        group.leave()
                    case .gameLimitDetails(let response):
                        print("✅✅✅ limitDetails response: \(response)")
                        self.repository.selectedlimitDetail = response.gameLimitDetails.first(where: { $0.gameID == Int(self.selectedtable?.table.gameID ?? 0 )})
                        group.leave()
                    default:
                        print("⚠️ Unexpected payload type :\(response)")
                        group.leave()
                    }
                }
            }
        }
        self.updateStatus(from: Int(self.selectedtable?.gameTableStatus.status ?? 0))
        print("onchangeStatus gameRoomRequest")
        self.onchangeStatus(isSound: false)
        
        group.notify(queue: .main) {
            CustomLoader.hide()
            self.isFirstTime = false
            self.videoTableViewReload = UUID().uuidString
            print("fdsfsdfsdfdsfdsf", self.videoTableViewReload ?? "")
        }
    }
    
    func setupPingDataUI(pingInMilliseconds: Int, isStableInternet: Bool) {
        if pingInMilliseconds > 0 {
            switch pingInMilliseconds {
            case ..<150: // Excellent
                self.internetPing = .init(text: "Good", icon: .wifiGreen, color: .green)
            case 150..<500: // Fair
                self.internetPing = .init(text: "Average", icon: .wifiYellow, color: .yellow)
            default:  // Poor
                self.internetPing = .init(text: "Poor", icon: .wifiRed, color: .red)
            }
        } else {
            self.internetPing = .init(text: "-", icon: .wifiRed, color: .red)
        }
    }
}
