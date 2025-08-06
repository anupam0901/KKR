//
//  GameListViewModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 30/8/23.
//

import Foundation
import SwiftUI
import Combine

class TimerObject: ObservableObject {
    @Published var value: Int

    init(value: Int) {
        self.value = value
    }
}

class GameListViewModel: ObservableObject, Identifiable {
    private var countdownTimer: Timer?
    @Published var timerArray: [String: TimerObject] = [:]
    @Published var gamePlaform: [GamePlatformModel] = []
    @Published var queryMerchantGame: [QueryMerchantGameModel] = []
    @Published var subGameList: [SubGameModel] = []
    @Published var subGameCount: Int = 0
    
    @Published var gameLink: String?
    var gameLinkContentType: String = ""
    @Published var isLoading = false
    @Published var isSubgameLoading = false
    @Published var isPaginating: Bool = false
    @Published var pageNum: Int = 1
    
    @Published var showWebView = false
    @Published var categoryIndex: Int = 0
    @Published var selectedGame: GamePlatformModel?
    @Published var failCounter: Int = 0
    @Published var itemId: Int = 0
    @Published var allHeights: [CGFloat] = [0]
    
    @Published var isBaccaratLoading = false
    @Published var isLobbyLoading = false
    @Published var isTgLoaded = false
    @Published var isCoinLobbyLoaded = false
    @Published var isFirstTimeLoad = false
    
    func getQueryMerchantGameTableInfo(completion: @escaping ([QueryMerchantGameModel]?) -> Void) {
        RestApi.fetchData(urlRequest: MainApiRouter.queryMerchantGameTable) { (res: ApiResponseDataModel<[QueryMerchantGameModel]>) in
            if let datas = res.datas, !datas.isEmpty {
                self.queryMerchantGame = datas
                completion(datas)
            } else {
                completion(nil)
            }
        } failure: { err in
            debugPrint("failure", err)
            completion(nil)
        }
    }
    
    func getGamePlaformList(completion: @escaping () -> Void) {
        self.gamePlaform = []
        self.getQueryMerchantGameTableInfo { gamesList in
            if let gamesList {
                for game in gamesList {
                    let newGame = GamePlatformModel(id: game.id ?? 0,
                                                    icon: game.appIcon ?? "",
                                                    name: game.name ?? "",
                                                    currency: game.currency,
                                                    integrationRate: game.integrationRate,
                                                    items: [])
                    self.gamePlaform.append(newGame)
                }
            }
            
            RestApi.fetchData(urlRequest: HomeApiRouter.gamePlaformList) { (res: ApiResponseDataModel<[GamePlatformModel]>) in
                if let data = res.datas {
                    self.gamePlaform.append(contentsOf: data)
                }
                completion()
            } failure: { err in
                debugPrint("failure", err)
                completion()
            }
        }
    }
    
    func getSubGameList(gameVenueCode: String, gameVenueId: Int, gameName: String = "", pageNum: Int, completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: HomeApiRouter.subGameListbyId(
            gameVenueCode: gameVenueCode, gameName: gameName, pageNum: pageNum, gameVenueId: gameVenueId)) { (res: ApiResponseDataModel<SubGameListingModel?>) in
             if let datas = res.datas {
                 self.subGameCount = datas?.count ?? 0
                 if let data = datas?.data {
                     if pageNum == 1 {
                         self.subGameList = data
                     } else {
                         self.subGameList.append(contentsOf: data)
                     }
                 }
             }
             completion()
        } failure: { err in
            debugPrint("failure", err)
            completion()
        }
    }
  
    func getGameOpenLink(gamePlatformId: Int, gameId: Int, isSubGameLlist: Bool, completion: @escaping () -> Void) {
        isLoading = true
        RestApi.fetchData(
            urlRequest: HomeApiRouter.gameOpen(
                gamePlatformId: gamePlatformId,
                gameId: gameId,
                isSubGameList: isSubGameLlist
            )
        ) { (res: ApiResponseDataModel<String?>) in
            if let link = res.datas, let url = URL(string: link ?? ""), UIApplication.shared.canOpenURL(url) {
                self.gameLinkContentType = "URL"
                self.isLoading = false
                self.gameLink = link
                self.failCounter = 0
                
                completion()
            } else if let html = res.datas {
                self.gameLinkContentType = "HTML"
                self.isLoading = false
                self.gameLink = html
                self.failCounter = 0
                
                completion()
            } else if res.code == 701 && Configuration.isWmGame {
                self.failCounter += 1
                print("failCOunt", self.failCounter)
                if self.failCounter <= 10 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
                        self.getGameOpenLink(gamePlatformId: gamePlatformId, gameId: gameId, isSubGameLlist: isSubGameLlist) {
                            completion()
                          
                        }
                    })
                   
                } else {
                    self.isLoading = false
                    self.failCounter = 0
                    AlertMessage.shared
                        .showAlertTopOnView(title: mobileAlert.localizable, message: mobilePleaseTryAgainLater.localizable) { btn in
                            if btn == 0 {
                                self.failCounter = 0
                            }
                        }
                }
            } else {
                self.isLoading = false
                Toast.showNegativeMessage(message: res.message)
            }
        } failure: { err in
            self.isLoading = false
            debugPrint("15 failure", err)
        }
    }
    
    func getGameThirdPartyDownloadUrl(gamePlatformId: Int, completion: @escaping (_ data: String) -> Void) {
        RestApi.fetchData(urlRequest: HomeApiRouter.gameThirdPartyDownloadUrl(gamePlatformId: gamePlatformId)) { (data: ApiResponseDataModel<String>) in
            if data.code == 999 || data.code == -2 {
                Toast.showNegativeMessage(message: data.message)
            } else {
                completion(data.datas ?? "")
            }
        } failure: { err in
            self.isLoading = false
            debugPrint("14 failure", err)
        }
    }
    
    func getGameThirdPartyUpdatePassword(gamePlatformId: Int, password: String) {
        RestApi.fetchData(urlRequest: HomeApiRouter.gameThirdPartyUpdatePassword(gamePlatformId: gamePlatformId,
                                                                                 password: password)) { (data: ApiResponseDataModel<String>) in
            if data.code == 999 || data.code == -2 {
                Toast.showNegativeMessage(message: data.message)
            } else {
                Toast.showPositiveMessage(message: "tp_password_has_been_changed".localizable)
            }
        } failure: { err in
            self.isLoading = false
            debugPrint("13 failure", err)
        }
    }
    
    func getGameThirdPartyTransferToGame(gamePlatformId: Int, completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: HomeApiRouter.gameThirdPartyTransferToGame(gamePlatformId: gamePlatformId)) { (data: ApiResponseDataModel<String>) in
            if data.code == 999 || data.code == -2 {
                Toast.showNegativeMessage(message: data.message)
            } else {
                completion()
            }
        } failure: { err in
            self.isLoading = false
            debugPrint("12 failure", err)
        }
    }
    
    func getGameThirdPartyTransferToCentralWallet(gameVenueCode: String, completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: MemberApiRouter.getSingleRecover(gameVenueCode: gameVenueCode)) { (data: ApiResponseDataModel<String?>) in
            if data.code == 999 || data.code == -2 {
                Toast.showNegativeMessage(message: data.message)
            } else {
                completion()
            }
        } failure: { err in
            self.isLoading = false
            debugPrint("11 failure", err)
        }
    }
    
    func findGame(gameList: [GamePlatformModel], redirectUrl: Int) -> Items? {
        return gameList.first { game in
            game.items.contains(where: { $0.gameVenueID == redirectUrl })
        }?.items.first(where: { $0.gameVenueID == redirectUrl })
    }
    
    func getScrollToOffset(isBigRoadMode: Bool, isLightRoadMode: Bool, section: Int, sectionListArr: [PBGameTableListWrapper]) -> CGPoint {
        let firstSection = (UIScreen.screenWidth-32)/3 + 20 + 50
        if section == 0 {
            return CGPoint(x: 0, y: firstSection)
        } else {
            var totalHeight: Double = 0
            let cardItemHeight = isLightRoadMode ? (UIScreen.screenWidth - 22) / 2 : (UIScreen.screenWidth - 42)/2
            
            for (index, item) in sectionListArr.enumerated() {
                if index == section {
                    break
                }
                let pairCardCell = isBigRoadMode ? CGFloat(item.tableWrappers.count) * cardItemHeight : ceil(Double(item.tableWrappers.count)/2) * cardItemHeight
                let spacing = isBigRoadMode ? CGFloat(item.tableWrappers.count) * 10 : ceil(Double(item.tableWrappers.count)/2) * 10
                let singleSectionHeight = (pairCardCell) + Double(spacing)
                totalHeight += 35 // header height
                totalHeight += singleSectionHeight
            }
            return CGPoint(x: 0, y: firstSection + totalHeight)
        }
    }
}
