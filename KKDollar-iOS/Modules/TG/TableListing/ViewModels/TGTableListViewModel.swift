//
//  TGTableListViewModel.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 17/07/25.
//

import Foundation
import Combine

@MainActor
class TGTableListViewModel: ObservableObject {
    @Published var userBalance: PBUserBalanceResponse?
    @Published var isLoadUserBalance: Bool = false
    
    @Published var lobbyName: String = "TG"
    @Published var currency: String = "USD"
    @Published var allTables: [PBGameTableListWrapper] = []
    @Published var filteredTables: [PBGameTableListWrapper] = []
    @Published var arrayChips: [Int32] = []

    @Published var timerArray: [String: TimerObject] = [:]
    @Published var socketStatus: WSConnectionStatus = .disconnected
    
    @Published var selectedlimitDetail: PBGameLimitDetail?
    @Published var userPreference: PBUserPreferenceResponse?
    
    private let repository: TGDataRepository
    @Published var isBaccaratLoading: Bool = true
    private var cancellables = Set<AnyCancellable>()
    @Published var reloadKey = UUID()
    @Published var wsIsAutoConnectLimitReached: Bool = false
    @Published var sessionExpired: Bool = true

    init(repository: TGDataRepository) {
        self.repository = repository

        // Bind raw tables from repository
        repository.$tgTables
            .assign(to: &$allTables)

        repository.$timerArray
            .assign(to: &$timerArray)

        repository.$userBalance
            .assign(to: &$userBalance)
        
        repository.$reloadKey
            .assign(to: &$reloadKey)
        
        repository.$arrayChips.assign(to: &$arrayChips)
        
        repository.$selectedlimitDetail
            .assign(to: &$selectedlimitDetail)

        // Monitor WebSocket connection
        repository.$connectionStatus
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.socketStatus = status

                if status == .connected {
                    if UserDataManager.shared.isUserLoggedIn() == false {
                        self?.refreshTableList() // Update list if user is not login, Because we are calling Login APi and update table list After login success
                    }
                    self?.getChips(currency: self?.currency ?? "USD")
                    // get bet limits
                }
            }
            .store(in: &cancellables)

        $lobbyName
            .assign(to: &repository.$lobbyName)
        repository.$filteredTables
            .assign(to: &$filteredTables)
        repository.$isBaccaratLoading
            .assign(to: &$isBaccaratLoading)
        repository.$wsIsAutoConnectLimitReached
            .assign(to: &$wsIsAutoConnectLimitReached)
        
        repository.$sessionExpired
            .assign(to: &$sessionExpired)
    }

    func didSelectedTable(section: Int, index: Int) {
        if repository.selectedTable?.tableNo != filteredTables[section].tableWrappers[index].tableNo {
            repository.selectedTable = filteredTables[section].tableWrappers[index]
            repository.selectedCurrency = currency
        }
    }
    
    func didLeaveTable() {
        repository.currentGameType = nil
        repository.selectedTable = nil
        repository.selectedCurrency = nil
        repository.selectedlimitDetail = nil
    }

    func selectLobby(_ lobby: String, currency: String) {
        TGWSProtoBufClient.shared.resetReconnectAttempts()
        self.lobbyName = lobby
        repository.selectedCurrency = currency
        if UserDataManager.shared.isUserLoggedIn() {
            // get user balance
            self.getUserBalance(currency: currency)
        }
    }

    func refreshTableList() {
        let req = PBTableListRequest()
        TGDataRepository.shared.wsGetTableList(req: req) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌ tableList error: \(errorResponse.message) (code: \(errorResponse.code))")
                case .tableList(let response):
                    print("✅ tableList response: \(response)")
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }

    func getUserBalance(currency: String) {
        self.isLoadUserBalance = true
        
        TGDataRepository.shared.wsGetUserBalance(currency: currency) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌ userBalance error: \(errorResponse.message) (code: \(errorResponse.code))")
                    self.isLoadUserBalance = false
                case .userBalance(let response):
                    print("✅ userBalance response: \(response)")
                    self.isLoadUserBalance = false
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                    self.isLoadUserBalance = false
                }
            }
        }
    }
    
    func getBetLimitDetail(currency: String, gameID: Int32, completion: @escaping ([PBGameLimitDetail]) -> Void) {
        var req = PBGameLimitDetailsRequest()
        req.currency = currency
        req.gameID = gameID
        
        TGDataRepository.shared.wsGetBetLimitDetail(req: req) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌❌❌ limitDetails error: \(errorResponse.message) (code: \(errorResponse.code))")
                    
                case .gameLimitDetails(let response):
                    print("✅✅✅ limitDetails response: \(response)")
                    completion(response.gameLimitDetails)
                    
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }

    func getLanguageChange(lang: String) {
        TGDataRepository.shared.wsGetLanguage(lang: lang) { _ in
            self.refreshTableList()
        }
    }
    
    func getChips(currency: String) {
        TGDataRepository.shared.wsGetChips(currency: currency) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌ get chips error: \(errorResponse.message) (code: \(errorResponse.code))")
                case .chips(let response):
                    print("✅ chips response: \(response)")
                    self.repository.arrayChips = response.chips
                    print("✅ chips response2222222: \(response.chips.count)")
                    for chip in self.repository.arrayChips {
                        print("✅ chips response \(chip)")
                    }
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }
    
    func getUserPreference() {
        var req = PBUserPreferenceRequest()
        req.currency = currency
        req.tableNo = repository.selectedTable?.tableNo ?? ""
        req.placeID = Int32(repository.selectedTable?.info.placeID ?? 0)
        req.gameID = Int32(repository.currentGameType?.rawValue ?? 0)
        
        repository.wsGetUserPreference(req: req) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌❌❌ UserPreference error: \(errorResponse.message) (code: \(errorResponse.code))")
                    
                case .userPreference(let response):
                    print("✅✅✅ UserPreference response: \(response)")
                    self.userPreference = response
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }
    
    func saveUserPreference(planID: Int? = nil, freeStatus: Int? = nil, onCompleted: @escaping () -> Void) {
        var req = PBSaveUserPreferenceRequest()
        req.currency = currency
        req.tableNo = repository.selectedTable?.tableNo ?? ""
        if let planID {
            req.planID = Int32(planID)   // if null => no update
        }
        if let freeStatus {
            req.freeStatus = Int32(freeStatus)  // if null => no update
        }
        req.placeID = repository.selectedTable?.info.placeID ?? 0
        req.gameID = Int32(repository.currentGameType?.rawValue ?? 0)
        
        TGDataRepository.shared.wsSaveUserPreference(req: req) { response in
            DispatchQueue.main.async {
                switch response {
                case .error(let errorResponse):
                    print("❌❌❌ UserPreference error: \(errorResponse.message) (code: \(errorResponse.code))")
                    
                case .userPreference(let response):
                    if let wrapper = self.filteredTables.first(where: { $0.gameId == self.repository.selectedTable?.table.gameID ?? 0 }),
                       let tableWrapper = wrapper.tableWrappers.first(where: { $0.tableNo == self.repository.selectedTable?.tableNo ?? "" }),
                       let index = tableWrapper.table.userPreference.firstIndex(where: { $0.currency == self.currency }) {
                        if planID != nil {
                            print("✅✅✅ UserPreference response: \(response.planID)")
                            tableWrapper.table.userPreference[index].planID = response.planID
                        }
                        if freeStatus != nil {
                            print("✅✅✅ UserPreference response: \(response.userFreeStatus)")
                            tableWrapper.table.userPreference[index].userFreeStatus = response.userFreeStatus
                        }
                    }
                    
                    onCompleted()
                default:
                    print("⚠️ Unexpected payload type :\(response)")
                }
            }
        }
    }
}
