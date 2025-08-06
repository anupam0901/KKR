//
//  BetRecordManager.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 29/07/25.
//

@MainActor
struct RecordsManager {
    private var vm: GameRoomViewModel
    
    init(viewModel: GameRoomViewModel) {
        self.vm = viewModel
    }
    func getRecordList(data: RequestGetRecord,
                       completion: @escaping (_ isFinish: Bool) -> Void) {
        RestApi.fetchData(urlRequest: GameRoomRouter.getRecordList(data: data)) { (response: RecordListResponse) in
            if response.respCode == 0 {
                self.vm.betRecordData = response.datas
                self.vm.betRecordResultList.append(contentsOf: response.datas?.pageResult?.data ?? [])
            } else if let errorMsg = response.respMsg {
                self.vm.showToast(errorMsg)
            }
            completion(true)
        } failure: { backendError in
            self.vm.showToast(backendError.errorDescription)
            completion(false)
        }
    }
    func getChangeMoneyList(pageSize: Int,
                            currentPage: Int,
                            startDate: String,
                            endDate: String,
                            completion: @escaping (_ isFinish: Bool) -> Void) {
        CustomLoader.show()
        RestApi.fetchData(urlRequest: GameRoomRouter.getMoneyChangeList(pageSize: pageSize,
                                                                        currentPage: currentPage,
                                                                        startDate: startDate,
                                                                        endDate: endDate)) { (data: MoneyChangeListResponse) in
            CustomLoader.hide()
            if data.respCode == 0 {
                self.vm.recordMoneyListResponse = data
                self.vm.moneyChangeList.append(contentsOf: data.datas?.data ?? [])
                
            } else {
                self.vm.showToast(data.respMsg)
            }
            completion(true)
        } failure: { backendError in
            CustomLoader.hide()
            self.vm.showToast(backendError.errorDescription)
            completion(false)
        }
    }
    func getRecordDetail(data: PageResultData, completion: @escaping (_ isFinish: Bool) -> Void) {
        CustomLoader.show()
        RestApi.fetchData(urlRequest: GameRoomRouter.getRecordDetail(data: data)) { (data: RecordDetailsResponse) in
            CustomLoader.hide()
            if data.respCode == 0 {
                self.vm.recordDetailsList = data.datas ?? []
            } else if let message = data.respMsg {
                self.vm.showToast(message)
            }
            completion(true)
        } failure: { backendError in
            CustomLoader.hide()
            completion(false)
            self.vm.showToast(backendError.errorDescription)
        }
    }
    func getGameNameListFromAPI(completion: @escaping (_ isFinish: Bool, _ list: [GameFilterListInfo]) -> Void) {
        CustomLoader.show()
        RestApi.fetchData(urlRequest: GameRoomRouter.getFilterGameNameList) { (data: FilterGameListResponse) in
            CustomLoader.hide()
            if data.code == 0, let list = data.datas {
                let gameInfoList: [GameFilterListInfo] = list.compactMap { model in
                    if let id = model.gameID, let name = model.name {
                        return GameFilterListInfo(id: "\(id)", name: name)
                    } else {return nil }
                }
                completion(true, gameInfoList)
            } else {
                completion(false, [])
                // Error
                if let message = data.message {
                    self.vm.showToast(message)
                }
            }
        } failure: { backendError in
            CustomLoader.hide()
            completion(false, [])
            self.vm.showToast(backendError.errorDescription)
        }
    }
    
    func getTableNumberFromAPI(gameId: String, completion: @escaping (_ isFinish: Bool, _ list: [GameFilterListInfo]) -> Void) {
        CustomLoader.show()
        RestApi.fetchData(urlRequest: GameRoomRouter.getFilterGameTableList(gameId: gameId)) { (data: FilterTableListResponse) in
            CustomLoader.hide()
            if data.code == 0, let list = data.datas {
                let gameInfoList: [GameFilterListInfo] = list.compactMap { model in
                    if let id = model.gameTableInfoVo?.gameID, let name = model.gameTableInfoVo?.tableNo {
                        return GameFilterListInfo(id: "\(id)", name: name)
                    } else {return nil }
                }
                completion(true, gameInfoList)
            } else {
                // Error
                completion(false, [])
                if let message = data.message {
                    self.vm.showToast(message)
                }
            }
        } failure: { backendError in
            CustomLoader.hide()
            completion(false, [])
            self.vm.showToast(backendError.errorDescription)
        }
    }
    func getCurrencyFromAPI(completion: @escaping (_ isFinish: Bool, _ list: [GameFilterListInfo]) -> Void) {
        CustomLoader.show()
        RestApi.fetchData(urlRequest: GameRoomRouter.getFilterCurrencyList) { (data: FilterCurrencyListResponse) in
            CustomLoader.hide()
            if data.code == 0, let list = data.datas {
                let gameInfoList: [GameFilterListInfo] = list.compactMap { model in
                    if let id = model.currencyCode, let name = model.currencyCode {
                        return GameFilterListInfo(id: id, name: name)
                    } else {return nil }
                }
                completion(true, gameInfoList)
            } else {
                completion(false, [])
                // Error
                if let message = data.message {
                    self.vm.showToast(message)
                }
            }
        } failure: { backendError in
            CustomLoader.hide()
            completion(false, [])
            self.vm.showToast(backendError.errorDescription)
        }
    }
}
