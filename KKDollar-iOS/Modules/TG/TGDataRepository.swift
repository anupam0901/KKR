//
//  TGDataRepository.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 16/07/25.
//

import Combine
import SwiftProtobuf

enum WSConnectionStatus: String {
    case connected, connecting, disconnected
}

@MainActor
class TGDataRepository: ObservableObject {
    static let shared = TGDataRepository()
    @Published var lobbyName: String = "TG"
    
    @Published private(set) var tgTables: [PBGameTableListWrapper] = []
    @Published private(set) var filteredTables: [PBGameTableListWrapper] = []
    
    @Published private(set) var gameTables: [PBGameTableList] = []
    @Published var timerArray: [String: TimerObject] = [:]
    @Published private(set) var lobbyCurrency: [PBTableCurrency] = []
    @Published var arrayChips: [Int32] = []
    @Published private(set) var userBalance: PBUserBalanceResponse?
    @Published private(set) var language: PBLanguageResponse?
    @Published private(set) var userSignatureVideo: PBUserSignatureResponse?
    @Published private(set) var chipResponse: PBChipResponse?
    @Published private(set) var groupDataResponse: PBTableGroupResponse?
    @Published private(set) var userPreference: PBUserPreferenceResponse?
    
    @Published private(set) var cardResult: PBCardPush?
    @Published private(set) var addCardResult: PBAddCardPush?
    @Published private(set) var payOffPush: PBPayoffPush?
    @Published var tablestatus: Int?
    
    @Published var connectionStatus: WSConnectionStatus = .disconnected
    @Published var selectedTable: PBTableWrapper?
    @Published private(set) var pBRoundResultPush: PBRoundResultPush?
    @Published private(set) var isBaccaratLoading: Bool = true
    @Published private(set) var wsIsAutoConnectLimitReached: Bool = false
    
    @Published private(set) var sessionExpired: Bool = true
    @Published var isOddsLoaded: Bool = false
    @Published var currentGameType: GameType?
    
//    @Published var userMoney: Double?
    
    @Published private(set) var limitDetailList: [PBGameLimitDetail] = []
    @Published private(set) var oddsMap: [Int32: [PBOdds]] = [:]
    @Published var selectedlimitDetail: PBGameLimitDetail?
    @Published var reloadKey = UUID()
    private var cancellables = Set<AnyCancellable>()
    
    private var countdownTimer: Timer?
    @Published var selectedCurrency: String?
    private init() {
        print("\(Date()) 01 isBaccaratLoading: \(isBaccaratLoading)")
        Publishers.CombineLatest3($tgTables, $lobbyName, $limitDetailList)
            .map { [weak self] tables, lobby, limits in
                self?.filterTables(tables, by: lobby, with: limits) ?? []
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] filtered in
                self?.filteredTables = filtered
                print("[TGDataRepository] ✅ Updated filteredTables with count: \(filtered.count)")
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Update TableList
    func updateTGTableList(_ tables: [PBGameTableList]) {
        self.tgTables = tables.map { PBGameTableListWrapper(gameTableList: $0) }
        for item in tables {
            self.initialize(casinoArr: item.tables)
        }
        resetSelectedTable()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: {
            self.isBaccaratLoading = false
            print("\(Date()) 02 isBaccaratLoading: false")
        })
    }
    func filterTables(
        _ all: [PBGameTableListWrapper],
        by lobby: String,
        with limitDetailList: [PBGameLimitDetail]
    ) -> [PBGameTableListWrapper] {
        return all.compactMap { wrapper in
            let filtered = wrapper.tableWrappers.filter { $0.table.lobby.contains(lobby) }
            guard !filtered.isEmpty else { return nil }
            
            let newWrapper = PBGameTableListWrapper(gameTableList: wrapper.originalTable)
            newWrapper.tableWrappers = filtered
            if let limitDetail = limitDetailList.first(where: { $0.gameID == wrapper.gameId }) {
                
                let alreadyExists = newWrapper.gameLimitDetails?.contains(where: { $0.currency == limitDetail.currency }) ?? false
                
                if !alreadyExists {
                    newWrapper.gameLimitDetails?.append(limitDetail)
                }
                newWrapper.gameLimitDetails?.append(limitDetail)
            }
            return newWrapper
        }
    }
    
    func resetSelectedTable() {
        if let selctedTableNo = self.selectedTable?.tableNo {
            print("before reset selectedTable: \(selctedTableNo)")
            // Find the new instance in the new tgTables
            if let newTable = self.tgTables
                .flatMap({ $0.tableWrappers })
                .first(where: { $0.tableNo == selctedTableNo }) {
                self.selectedTable = newTable
            }
            print("after reset selectedTable: \(self.selectedTable?.tableNo ?? "nil")")
        }
    }
    
    // MARK: - Called when socket status changes
    func updateConnectionStatus(_ status: WSConnectionStatus) {
        self.connectionStatus = status
        LogWriter.shared.log("updateConnectionStatus: \(status.rawValue)")
        if status == .connected {
            // As soon as socket is connected, fetch the table list!
            if UserDataManager.shared.isUserLoggedIn() {
                wsLoginRequest()
            }
        }
    }
    func updateAutoConnectLimitReachedStatus(_ status: Bool) {
        self.wsIsAutoConnectLimitReached = status
    }
    func updateLobbyCurrency(_ data: [PBTableCurrency]) {
        self.lobbyCurrency = data
    }
    func updateUserBalance(_ data: PBUserBalanceResponse) {
            self.userBalance = data
    }
    
    func updateUserMoney(_ data: PBUserMoneyPush) {
        if data.userMoney > 0 {
            self.userBalance?.balance = data.userMoney
        }
    }
    
    func updateBalanceAfterBetting(userMoney: Double) {
        if userMoney > 0 {
            self.userBalance?.balance = userMoney
        }
    }
    func updateUserSigDetails(_ data: PBUserSignatureResponse) {
        self.userSignatureVideo = data
    }
    func updateLimitDetail(_ data: [PBGameLimitDetail]) {
        if let item = data.first {
            let alreadyExists = limitDetailList.contains(where: { $0.currency == item.currency && $0.gameID == item.gameID })
            
            if !alreadyExists {
                self.limitDetailList.append(item)
            }
            
            for gameDetail in data {
                self.oddsMap[gameDetail.gameID] = gameDetail.odds
            }
            self.isOddsLoaded = !oddsMap.isEmpty
        }
    }
    
    func resetStatistics(tableWrapper: PBTableWrapper) {
        tableWrapper.tableStatistics.roundNum = 0
        tableWrapper.tableStatistics.bankerNum = 0
        tableWrapper.tableStatistics.playerNum = 0
        
        tableWrapper.tableStatistics.tieNum = 0
        tableWrapper.tableStatistics.bankerPairNum = 0
        tableWrapper.tableStatistics.playerPairNum = 0
        
        tableWrapper.tableStatistics.lucky6Num = 0
        tableWrapper.tableStatistics.littleTigerNum = 0
        tableWrapper.tableStatistics.bigTigerNum = 0
        
        tableWrapper.tableStatistics.dragon7Num = 0
        tableWrapper.tableStatistics.bear8Num = 0
        tableWrapper.tableStatistics.contrastNum = 0
        
        tableWrapper.tableStatistics.tigerNum = 0
        tableWrapper.tableStatistics.dragonNum = 0
        tableWrapper.tableStatistics.pairNum = 0
    }
    
    func updateTableInfo(_ data: PBTableInfoPush) {
        for gameTableList in tgTables {
            if let tableIndex = gameTableList.tableWrappers.firstIndex(where: { $0.tableNo == data.tableNo }) {
                let tableWrapper = gameTableList.tableWrappers[tableIndex]
                
                // remove table if status is 0
                if data.tableOnlineStatus == 0 {
                    self.removeTable(tableNo: data.tableNo)
                    return
                }
                // Update the table status values
                tableWrapper.table.gameTableStatus.bootNo = data.bootNo
                tableWrapper.table.gameTableStatus.roundNo = data.roundNo
                tableWrapper.table.gameTableStatus.betSecond = data.betSecond
                tableWrapper.table.gameTableStatus.calcSecond = data.calcSecond
                tableWrapper.table.gameTableStatus.status = data.status
                if data.status == 0 {
                    tableWrapper.roapMap.resetDatas()
                    self.resetStatistics(tableWrapper: tableWrapper)
                    
                }
                // Move only if status is 0 or 1
                if data.status == 0 || data.status == 1 {
                    // Remove only if actually moving
                    gameTableList.tableWrappers.remove(at: tableIndex)
                    
                    if data.status == 0 {
                        gameTableList.tableWrappers.append(tableWrapper) // Move to last
                    } else {
                        gameTableList.tableWrappers.insert(tableWrapper, at: 0) // Move to first
                    }
                    
                } else {
                    // Just update the existing element
                    gameTableList.tableWrappers[tableIndex] = tableWrapper
                }
                if data.status == 1 {
                    updateCasinoTimerByTableNo(tableNo: tableWrapper.tableNo, betSecond: Int(tableWrapper.gameTableStatus.betSecond))
                } else {
                    updateCasinoTimerByTableNo(tableNo: tableWrapper.tableNo, betSecond: 0)
                }
                DispatchQueue.main.async {
                    let oldIds = self.filteredTables.flatMap { $0.tableWrappers.map { $0.tableNo } }
                    self.filteredTables = self.filterTables(self.tgTables, by: self.lobbyName, with: self.limitDetailList)
                    let newIds = self.filteredTables.flatMap { $0.tableWrappers.map { $0.tableNo } }
                    
                    if oldIds != newIds {
                        self.reloadKey = UUID()
//                        print("✅ oldIds after Xlist: \(oldIds) self.reloadKey: \(self.reloadKey)")
//                        print("✅ newIds after Xlist: \(newIds) self.reloadKey: \(self.reloadKey)")
                    }
                }
//                print("✅ Updated table \(data.tableNo), status: \(data.status) self.reloadKey: \(self.reloadKey)")
                return
            }
        }
        print("⚠️ No matching table found: \(data.tableNo)")
    }
    
    func updateTableRoundNum(_ data: PBRoundNumPush) {
        for gameTableList in tgTables {
            if let tableIndex = gameTableList.tableWrappers.firstIndex(where: { $0.tableNo == data.tableNo }) {
                // Common
                gameTableList.tableWrappers[tableIndex].tableStatistics.roundNum = data.roundNum
                gameTableList.tableWrappers[tableIndex].tableStatistics.lucky6Num = data.lucky6Num
                gameTableList.tableWrappers[tableIndex].tableStatistics.littleTigerNum = data.littleTigerNum
                gameTableList.tableWrappers[tableIndex].tableStatistics.bigTigerNum = data.bigTigerNum
                gameTableList.tableWrappers[tableIndex].tableStatistics.dragon7Num = data.dragon7Num
                gameTableList.tableWrappers[tableIndex].tableStatistics.bear8Num = data.bear8Num
                gameTableList.tableWrappers[tableIndex].tableStatistics.contrastNum = data.contrastNum
                
                // Baccarat
                gameTableList.tableWrappers[tableIndex].tableStatistics.bankerNum = data.bankerNum
                gameTableList.tableWrappers[tableIndex].tableStatistics.playerNum = data.playerNum
                gameTableList.tableWrappers[tableIndex].tableStatistics.tieNum = data.tieNum
                gameTableList.tableWrappers[tableIndex].tableStatistics.bankerPairNum = data.bankerPairNum
                gameTableList.tableWrappers[tableIndex].tableStatistics.playerPairNum = data.playerPairNum
                
                // Dragon & Tiger
                gameTableList.tableWrappers[tableIndex].tableStatistics.tigerNum = data.tigerNum
                gameTableList.tableWrappers[tableIndex].tableStatistics.dragonNum = data.dragonNum
                gameTableList.tableWrappers[tableIndex].tableStatistics.pairNum = data.pairNum
                gameTableList.tableWrappers[tableIndex].roapMap.statisticsResult.update(from: gameTableList.tableWrappers[tableIndex].tableStatistics)
                // Replace the modified gameTableList in the published array
                // gameTables[index] = gameTableList
//                print("✅ Updated table RoundNum: \(data.tableNo)")
                return
            }
        }
        print("⚠️No matching Updated table RoundNum: \(data.tableNo)")
    }
    func updateTableRoundResult(_ data: PBRoundResultPush) {
        for gameTableList in tgTables {
            if let tableIndex = gameTableList.tableWrappers.firstIndex(where: { $0.tableNo == data.tableNo }) {
                
                var result = PBHistoryItem()
                result.result = data.result
                result.roundNo = data.roundNo
                result.bootNo = data.bootNo
                gameTableList.tableWrappers[tableIndex].history.append(result)
                gameTableList.tableWrappers[tableIndex].roapMap.generateSingleEntryRoadMap(item: result)
//                print("✅ Updated table RoundResult: \(data.tableNo)")
                return
            }
        }
        print("⚠️No matching Updated table RoundResult: \(data.tableNo)")
    }
    
    func addTable(_ data: PBTableAddedPush) {
        print("addNewTable: \(data.tableData.table.tableNo)")
        
        // Check if the game section already exists
        if let sectionIndex = tgTables.firstIndex(where: { $0.gameId == data.tableData.gameID }) {
            let section = tgTables[sectionIndex]
            
            // Check if the table already exists in that section
            if section.tableWrappers.contains(where: { $0.tableNo == data.tableData.table.tableNo }) {
                print("Table already exists in section: \(data.tableData.table.tableNo)")
            } else {
                // Add new table to the existing section
                let newWrapper = PBTableWrapper(table: data.tableData.table)
                section.tableWrappers.insert(newWrapper, at: 0)
                print("✅ Added new table to existing section: \(data.tableData.table.tableNo)")
            }
        } else {
            // Create new section with the new table
            var tblList: PBGameTableList = PBGameTableList()
            tblList.gameID = data.tableData.gameID
            tblList.gameName = data.tableData.gameName
            tblList.tables = [data.tableData.table]
            let newSection = PBGameTableListWrapper(gameTableList: tblList)
            tgTables.append(newSection)
            print("✅ Created new section and added table: \(data.tableData.table.tableNo)")
        }
        // Testing purpose ✅ Print tableNo array in order (for the relevant section)
        if let updatedSection = tgTables.first(where: { $0.gameId == data.tableData.gameID }) {
            let tableNos = updatedSection.tableWrappers.map { $0.tableNo }
            print("🔢 Final table order for gameId \(data.tableData.gameID): \(tableNos)")
        }
    }
    func removeTable(tableNo: String) {
        print("🗑️ Removed Table from all sections  tableNo: \(tableNo)")
        tgTables.removeAll { section in
            section.tableWrappers.removeAll { $0.tableNo == tableNo }
            if section.tableWrappers.isEmpty {
                print("🗑️ Removed section for gameId \(section.gameId) (was empty after removing '\(tableNo)')")
                return true // remove section
            } else if section.tableWrappers.contains(where: { $0.tableNo == tableNo }) == false {
                let remaining = section.tableWrappers.map { $0.tableNo }
                print("📋 Remaining in gameId \(section.gameId): \(remaining.count) - \(remaining)")
            }
            return false
        }
    }
    
    func initialize(casinoArr: [PBTable]) {
        for item in casinoArr {
            let tableNo = item.tableNo
            let remainSecond = Int(item.gameTableStatus.remainSecond)
            let betSecond = Int(item.gameTableStatus.betSecond)
            let initialTime = remainSecond > 1 ? remainSecond - 1 : max(betSecond - 1, 0)
            if let timer = timerArray[tableNo] {
                timer.value = initialTime
            } else {
                timerArray[tableNo] = TimerObject(value: initialTime)
            }
        }
        startTimer()
    }
    
    func startTimer() {
        // 🔁 Remove old timer (and from run loop)
        endTimer()
        
        // ✅ Create and add new timer
        let newTimer = Timer(timeInterval: 1.0, target: self, selector: #selector(updateTime), userInfo: nil, repeats: true)
        RunLoop.current.add(newTimer, forMode: .common)
        countdownTimer = newTimer
    }
    
    @objc func updateTime() {
        for (key, timer) in timerArray {
            DispatchQueue.main.async {
                if timer.value > 0 {
                    self.timerArray[key]?.value = max(timer.value - 1, 0)
                }
            }
        }
    }
    func endTimer() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }
    func getTimerValueByTableNo(tableNo: String) -> Int {
        return timerArray[tableNo]?.value ?? 0
    }
    
    func updateCasinoTimerByTableNo(tableNo: String, betSecond: Int) {
        if let timer = timerArray[tableNo] {
            timer.value = betSecond
        } else {
            timerArray[tableNo] = TimerObject(value: betSecond)
        }
    }
}

extension TGDataRepository {
    // MARK: - Handle all incoming socket messages
    @MainActor
    func handleSocketMessage(_ message: PBServerResponse) {
        switch message.payload {
        case .pong(let pBPong): // ✅
            print("📡 Received Pong: \(pBPong)")
        case .placeBet(let pBPlaceBetResponse): // ✅
            print("🎯 Received PlaceBet: \(pBPlaceBetResponse)")
            self.updateBalanceAfterBetting(userMoney: pBPlaceBetResponse.userMoney)
        case .error(let pBErrorResponse):
            print("❌ Received Error: \(pBErrorResponse.message)")
        case .tableInfo(let pBTableInfoPush): // ✅
//            print("🪑 \(pBTableInfoPush.tableNo)Received TableInfo: \(pBTableInfoPush)")
            self.updateTableInfo(pBTableInfoPush)
        case .userMoney(let pBUserMoneyPush):
            print("💰 Received UserMoney: \(pBUserMoneyPush)")
            self.updateUserMoney(pBUserMoneyPush)
        case .betPot(let pBBetPotPush):
            print("🏆 Received BetPot: \(pBBetPotPush)")
        case .card(let pBCardPush):
            cardResult = pBCardPush
//            print("🃏 Received Card: \(cardResult?.location ?? "no")")
        case .addCard(let pBAddCardPush):
            addCardResult = pBAddCardPush
            print("➕ Received AddCard: \(pBAddCardPush.location)")
        case .roundResult(let pBRoundResultPush): // ✅
//            print("🔁 \(pBRoundResultPush.tableNo) Received RoundResult: \(pBRoundResultPush)")
            self.updateTableRoundResult(pBRoundResultPush)
        case .payoff(let pBPayoffPush):// ✅
            print("💸 Received Payoff: \(pBPayoffPush)")
            self.payOffPush = pBPayoffPush
        case .roundNum(let pBRoundNumPush): // ✅
            //            print("🔢 Received RoundNum: \(pBRoundNumPush)")
            self.updateTableRoundNum(pBRoundNumPush)
        case .tableAdded(let pBTableAddedPush): // ✅
            print("➕ Received TableAdded: \(pBTableAddedPush)")
            self.addTable(pBTableAddedPush)
        case .tableGroup(let pBTableGroupResponse):// ✅
            print("👥 Received TableGroup: \(pBTableGroupResponse)")
            groupDataResponse = pBTableGroupResponse
        case .chips(let pBChipResponse):// ✅
            print("🪙 Received Chips: \(pBChipResponse)")
            self.chipResponse = pBChipResponse
        case .betHistory(let pBBetHistoryResponse):
            // not required we will use api
            print("📜 Received BetHistory: \(pBBetHistoryResponse)")
        case .accountChange(let pBAccountChangeResponse):
            print("🔄 Received AccountChange: \(pBAccountChangeResponse)")
        case .saveChips(let pBSaveChipResponse):  // ✅
            print("💾 Received SaveChips: \(pBSaveChipResponse)")
            self.arrayChips = pBSaveChipResponse.chips
        case .ruleImage(let pBRuleImageResponse):
            // not required we will use api
            print("🖼️ Received RuleImage: \(pBRuleImageResponse)")
        case .exitTable(let pBExitTableResponse):
            print("🚪 Received ExitTable: \(pBExitTableResponse.message)")
        case .tableList(let pBTableListResponse): // ✅
             print("📋 Received TableList: \(pBTableListResponse)")
            self.updateTGTableList(pBTableListResponse.tableListDatas)
        case .gameLimitDetails(let pBGameLimitDetailsResponse):  // ✅
            print("📊 Received GameLimitDetails: \(pBGameLimitDetailsResponse.gameLimitDetails.description)")
            updateLimitDetail(pBGameLimitDetailsResponse.gameLimitDetails)
        case .userSignature(let pBUserSignatureResponse):  // ✅
            print("✍️ Received UserSignature: \(pBUserSignatureResponse)")
            self.updateUserSigDetails(pBUserSignatureResponse)
        case .userBalance(let pBUserBalanceResponse):  // ✅
            print("💳 Received UserBalance: \(pBUserBalanceResponse)")
            self.updateUserBalance(pBUserBalanceResponse)
        case .login(let pBLoginResponse):// ✅
            print("🔐 Received XXX Login: \(pBLoginResponse)")
            self.reloadKey = UUID() // Force fully reload list after login
            self.sessionExpired = false
        case .sessionExpired(let pBSessionExpiredPush):// ✅
            print("⌛ Received XXX SessionExpired: \(pBSessionExpiredPush.message)")
            self.sessionExpired = true
            UserDataManager.shared.logoutUser(isAutoLogout: true, message: pBSessionExpiredPush.message.localizable)
        case .language(let pBLanguageResponse):  // ✅
            self.language = pBLanguageResponse
            print("🌐 Received Language: \(language?.message ?? "")")
        case .tableBetInfo(let pBTableBetInfoResponse):
            print("🧾 Received TableBetInfo: \(pBTableBetInfoResponse)")
        case .tableCurrencyList(let pBTableCurrencyListResponse): // ✅
            // not required we will use api
            print("💱 Received TableCurrencyList count: \(pBTableCurrencyListResponse)")
            // self.updateLobbyCurrency(pBTableCurrencyListResponse.tableCurrencyList)
        case .userPreference(let pbUserPreference):  // ✅
            print("⚙️ Received UserPreference: \(pbUserPreference)")
            self.userPreference = pbUserPreference
        case .none:
            print("💱 Received none")
            DispatchQueue.main.async {
                CustomLoader.hide()
            }
        }
        printPayloadAsJson(wrapper: message)
    }
    
    // This is for log purpose
    private func printPayloadAsJson(wrapper: PBServerResponse) {
        
        var message: SwiftProtobuf.Message?
        
        guard let payload = wrapper.payload else { return }
        switch payload {
        case .placeBet(let res): message = res
        case .error(let res): message = res
        case .pong(let res): message = res
        case .login(let res): message = res
        case .sessionExpired(let res): message = res
        case .userMoney(let res): message = res
        case .card(let res): message = res
        case .addCard(let res): message = res
        case .roundNum(let res): message = res
        case .roundResult(let res): message = res
        case .tableList(let res): message = res
        case .tableInfo(let res): message = res
        case .tableCurrencyList(let res): message = res
        case .userBalance(let res): message = res
        case .language(let res): message = res
        case .userSignature(let res): message = res
        case .chips(let res): message = res
        case .saveChips(let res): message = res
        case .gameLimitDetails(let res): message = res
        case .userPreference(let res): message = res
        case .tableGroup(let res): message = res
        case .payoff(let res): message = res
        case .betPot(let res): message = res
        case .exitTable(let res): message = res
        case .tableBetInfo(let res): message = res
            // ➕ Add more cases as needed
        default:
            print("⚠️ Unhandled payload type for JSON print payload : \(payload)")
            return
        }
        if wrapper.type == "ping" {
            return
        }
        if let msg = message {
            do {
                let json = try msg.jsonString()
                print("📥 WSProto \(TGWSProtoBufClient.shared.getSystemTimeStamp()) \(wrapper.type) \(wrapper.requestID) Payload: \(json)")
            } catch {
                print("❌ Failed to convert to JSON: \(error)")
            }
        }
    }
}

// MARK: - WS protobuf Request
extension TGDataRepository {
    
    func wsPlaceBet(req: PBPlaceBetRequest, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        TGWSProtoBufClient.shared.sendMessage(type: .placeBet, message: req, onResponse: onResponse)
    }
    
    func wsGetTableList(req: PBTableListRequest, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        TGWSProtoBufClient.shared.sendMessage(type: .tableList, message: req) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌❌❌ LoginRequest error: \(errorResponse.message) (code: \(errorResponse.code))")
                    UserDataManager.shared.logoutUser()
                    
                case .tableList(let response):
                    print("✅✅✅ tableList response: \(response)")
                    if self.userSignatureVideo == nil {
                        self.wsGetUserSignature()
                    }
                    
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }
    
    func wsLoginRequest(onResponse: (() -> Void)? = nil) {
        var req = PBLoginRequest()
        req.token = UserDataManager.shared.getUserLoginToken()
        self.userBalance = nil
        TGWSProtoBufClient.shared.sendMessage(type: .login, message: req) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌❌❌ LoginRequest error: \(errorResponse.message) (code: \(errorResponse.code))")
                    UserDataManager.shared.logoutUser()
                    
                case .login(let response):
                    print("✅✅✅ LoginRequest response: \(response)")
                    // re call data after login
                    self.sessionExpired = false
                    self.wsGetUserBalance(currency: self.selectedCurrency ?? "USD")
                    self.wsGetTableList(req: PBTableListRequest())
                    onResponse?()
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }
    func wsGetUserBalance(currency: String, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        guard sessionExpired == false else {return}
        var req = PBUserBalanceRequest()
        req.currency = currency
        
        TGWSProtoBufClient.shared.sendMessage(type: .userBalance, message: req, onResponse: onResponse)
    }
    
    func wsGetLanguage(lang: String, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        var req = PBLangaugeRequest()
        req.language = lang
        
        TGWSProtoBufClient.shared.sendMessage(type: .language, message: req, onResponse: onResponse)
    }
    
    func wsGetUserSignature(onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        guard sessionExpired == false else {return}
        let req = PBUserSignatureRequest()
        TGWSProtoBufClient.shared.sendMessage(type: .userSignature, message: req, onResponse: onResponse)
        
    }
    func wsGetChips(currency: String, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        guard sessionExpired == false else {return}
        if self.connectionStatus != .connected { return }
        var req = PBChipRequest()
        req.currency = currency
        TGWSProtoBufClient.shared.sendMessage(type: .getChips, message: req, onResponse: onResponse)
    }
    
    func wsSaveChips(currency: String, chipList: [Int32], onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        guard sessionExpired == false else {return}
        if self.connectionStatus != .connected { return }
        var req = PBSaveChipsRequest()
        req.currency = currency
        req.chipsList = chipList
        print("ssssssssss", req.currency)
        TGWSProtoBufClient.shared.sendMessage(type: .saveChips, message: req, onResponse: onResponse)
    }
    
    func wsGetBetLimitDetail(req: PBGameLimitDetailsRequest, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        guard sessionExpired == false else {return}
        
        TGWSProtoBufClient.shared.sendMessage(type: .limitDetails, message: req, onResponse: onResponse)
    }
    
    func wsGetUserPreference(req: PBUserPreferenceRequest, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        guard sessionExpired == false else {return}
        
        TGWSProtoBufClient.shared.sendMessage(type: .userPreference, message: req, onResponse: onResponse)
    }
    
    func wsSaveUserPreference(req: PBSaveUserPreferenceRequest, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        guard sessionExpired == false else {return}
        
        TGWSProtoBufClient.shared.sendMessage(type: .savePreference, message: req, onResponse: onResponse)
    }
    
    func wsGetTableGroupData(currency: String, tableNo: String, gameID: Int32, placeID: Int32, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        var req = PBTableGroupRequest()
        req.currency = currency
        req.gameID = gameID
        req.placeID = placeID
        req.tableNo = tableNo
        
        TGWSProtoBufClient.shared.sendMessage(type: .tableGroup, message: req, onResponse: onResponse)
    }
    
    func groupLogout() {
        if sessionExpired == true {
            limitDetailList = []
            userPreference = nil
            userBalance = nil
        }
    }
    func wsExitTable(req: PBExitTableRequest, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        TGWSProtoBufClient.shared.sendMessage(type: .exitTable, message: req, onResponse: onResponse)
    }
    
    func wsGetTableBetInfo(currency: String, groupNo: String, onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
        var req = PBTableBetInfoRequest()
        req.currency = currency
        req.groupNo = groupNo
        
        TGWSProtoBufClient.shared.sendMessage(type: .tableBetInfo, message: req, onResponse: onResponse)
    }
}
