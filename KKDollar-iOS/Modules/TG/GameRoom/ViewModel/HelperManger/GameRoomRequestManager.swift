//
//  GameRoomRequestManager.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 29/07/25.
//

@MainActor
struct GameRoomRequestManager {
    private var vm: GameRoomViewModel
    
    init(viewModel: GameRoomViewModel) {
        self.vm = viewModel
    }
    
    func getEnterTableGroupDataPB(gameId: Int32, placeId: Int32, tableNo: String, currency: String, completion: @escaping (Bool) -> Void) {
        self.vm.isBetRecordSuccess = false
        TGDataRepository.shared.wsGetTableGroupData(currency: currency, tableNo: tableNo, gameID: gameId, placeID: placeId) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌  error: \(errorResponse.message) (code: \(errorResponse.code))")
                    completion(false)
                case .tableGroup(let response):
                    print("✅ tableGroup responsetableGroup response: \(response)")
                    self.vm.groupDataResponse = response
                    completion(true)
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                    completion(false)
                }
            }
        }
    }
    
    func getTableBetInfoPB( groupNo: String, currency: String, completion: @escaping (Bool) -> Void) {
        TGDataRepository.shared.wsGetTableBetInfo(currency: currency, groupNo: groupNo) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌  error: \(errorResponse.message) (code: \(errorResponse.code))")
                    completion(false)
                case .tableBetInfo(let response):
                    print("✅ tableBetInfo response: \(response)")
                    self.vm.tableBetInfoResponse = response
                    completion(true)
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                    completion(false)
                }
            }
        }
    }
    
    func placeBetPB(req: PBPlaceBetRequest) {
        CustomLoader.show()
        TGDataRepository.shared.wsPlaceBet(req: req) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌  error: \(errorResponse.message) (code: \(errorResponse.code))")
                    CustomLoader.hide()
                    self.vm.showToast("Betting failed")
                case .placeBet(let response):
                    print("✅ place_bet response: \(response.userMoney)")
                    DispatchQueue.main.async {
                        CustomLoader.hide()
                        self.vm.showToast("Betting sucessful".localizable)
                        self.vm.isCofirmEnabled = false
                        self.vm.isRepeatEnable = true
                    }
                default:
                    CustomLoader.hide()
//                    self.vm.showToast("Betting failed")
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }
    
    func getGameRules(gameId: Int, playType: Int, completion: @escaping (_ success: Bool, _ imgString: String) -> Void) {
        CustomLoader.show()
        RestApi.fetchData(urlRequest: GameRoomRouter.getGameRule(gameId: gameId, playType: playType)) { (data: BetLimitResponse) in
            if data.code == 0 {
                CustomLoader.hide()
                completion(true, data.message ?? "")
            } else {
                CustomLoader.hide()
                completion(false, "")
            }
        } failure: { _ in
            CustomLoader.hide()
            completion(false, "")
        }
    }
    func getChipsFromPB(arrChips: [Int32], secondCurrency: String, completion: @escaping (_ success: Bool) -> Void) {
        let validChips = arrChips.compactMap { Int(exactly: $0) }
        let key = "\(secondCurrency)_selectedChipValues"
        
        // Only save if changed
        let previousChips = UserDefaults.standard.array(forKey: key) as? [Int] ?? []
        
        if validChips != previousChips {
            print("💾 [getChipsFromPB] Overwriting chip list with: \(validChips)")
            UserDefaults.standard.set(validChips, forKey: key)
            UserDefaults.standard.synchronize()
        } else {
            print("🟰 Chip list unchanged — skipping overwrite")
        }
        
        completion(true)
    }
    func saveChipsPB(currency: String, chipList: [Int32]) {
        TGDataRepository.shared.wsSaveChips(currency: currency, chipList: chipList) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌ save Chips error: \(errorResponse.message) (code: \(errorResponse.code))")
                case .saveChips(let response):
                    print("✅ save chips response: \(response)")
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }
}
