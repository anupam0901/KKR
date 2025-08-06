//
//  HomeRouter.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 8/8/23.
//

import Foundation
import Alamofire

enum HomeApiRouter: URLRequestConvertible {
    
    case getBanner
    case announcement
//    case homeBottomImage
    case rechargeMethodImage
    case gamePlatformImage
    case contactInfoImage
    case getUserList
    case gameTGList(secondCurrency: String, integration: Int)
    case gamePlaformList
    case subGameListbyId(gameVenueCode: String, gameName: String, pageNum: Int, gameVenueId: Int)
    case gameOpen(gamePlatformId: Int, gameId: Int, isSubGameList: Bool)
    case getService
    case getFileServerUrl
    case getAlertNotice
    case getLogImageUrlApp
    case getFindRegisterActivityInfo
    case getFindRechargeActivityInfo
    case getRegisterButtonStatus
    case findBuoyActivityList
    case getMoneySymbol
    
    // MARK: - Third Party Game Apis
    case gameThirdPartyDownloadUrl(gamePlatformId: Int)
    case gameThirdPartyUpdatePassword(gamePlatformId: Int, password: String)
    case gameThirdPartyTransferToGame(gamePlatformId: Int)
    
    case getTelegramBot

    var path: String {
        switch self {
        case .getUserList:
            return "/users"
        case .getBanner:
            return "/kkr-games-orchestration-center/banner/list"
        case .announcement:
            return "/kkr-games-orchestration-center/notice/list"
//        case .homeBottomImage:
//            return "/kkr-games-orchestration-center/base/bottom/image"
        case .rechargeMethodImage:
            return "/kkr-games-orchestration-center/base/bottom/image/rechargeMethod"
        case .gamePlatformImage:
            return "/kkr-games-orchestration-center/base/bottom/image/thirdGamePlatform"
        case .contactInfoImage:
            return "/kkr-games-orchestration-center/base/bottom/image/information"
        case .gamePlaformList:
            return "/kkr-games-orchestration-center/gameLobby/gamePlatformList"
        case .subGameListbyId:
            return "/kkr-games-orchestration-center/gameLobby/gameList"
        case .gameOpen:
            return "/kkr-games-orchestration-center/play/openGame"
        case .getService:
            return "/kkr-games-orchestration-center/customer/findCustomer"
        case .getFileServerUrl:
            return "/downloadStation/getFileServerUrl"
        case .getAlertNotice:
            return "/notice/alertNotice"
        case .getLogImageUrlApp:
            return "/downloadStation/getLogImageUrlApp"
        case .getFindRegisterActivityInfo:
            return "/platformActivityInfo/v1/findRegisterActivityInfo"
        case .getFindRechargeActivityInfo:
            return "/platformActivityInfo/v1/findRechargeActivityInfo"
        case .getRegisterButtonStatus:
            return "/auth/getRegisterStatus"
        case .findBuoyActivityList:
            return "/platformActivityInfo/v1/findBuoyActivityList"
        case .getMoneySymbol:
            return "/downloadStation/getMoneySymbol"
        
        // MARK: - Third Party Game Apis
        case .gameThirdPartyDownloadUrl:
            return "/gameThirdUser/get/downloadUrl"
        case .gameThirdPartyUpdatePassword:
            return "/gameThirdUser/updatePassword"
        case .gameThirdPartyTransferToGame:
            return "/gameLobby/transferToGame"
        case .getTelegramBot:
            return "/kkr-games-orchestration-center/telegram/bot/list"
        case .gameTGList:
            return "/kkr-games-orchestration-center/game/tg/getGameTableList"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getUserList:
            return .get
        case .getBanner:
            return .post
        case .announcement:
            return .post
//        case .homeBottomImage:
//            return .get
        case .gamePlaformList:
            return .get
        case .subGameListbyId:
            return .post
        case .gameOpen:
            return .post
        case .getService:
            return .get
        case .getFileServerUrl:
            return .get
        case .getAlertNotice:
            return .get
        case .getLogImageUrlApp:
            return .get
        case .getFindRegisterActivityInfo:
            return .get
        case .getFindRechargeActivityInfo:
            return .get
        case .getRegisterButtonStatus:
            return .get
        case .findBuoyActivityList:
            return .get
        case .getMoneySymbol:
            return .get
        case .gameThirdPartyDownloadUrl:
            return .post
        case .gameThirdPartyUpdatePassword:
            return .post
        case .gameThirdPartyTransferToGame:
            return .post
        case .getTelegramBot:
            return .get
        case .gameTGList:
            return .get
        default:
            return .get
        }
    }
    
    var encoding: URLEncoding {
        switch self {
        default:
            return .default
        }
    }
    
    func asURLRequest() throws -> URLRequest {
        var request = URLRequest(url: URL(string: Constants.baseUrl + path)!)
        
        var parameters = Parameters()
        switch self {
        case .getUserList:
            request = URLRequest(url: URL(string: "https://jsonplaceholder.typicode.com/users")!)
            
        case .subGameListbyId(let gameVenueCode, let gameName, let pageNum, let gameVenueId):
            request.httpMethod = method.rawValue
            parameters["gameVenueCode"] = gameVenueCode
            parameters["pageNum"] = pageNum
            parameters["pageSize"] = Constants.pageSize
            parameters["gameName"] = gameName
            parameters["gameVenueId"] = gameVenueId
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        case .gameOpen(let gamePlatformId, let gameId, let isSubGameList):
            request.httpMethod = method.rawValue
            parameters["gamePlatformId"] = gamePlatformId
            if isSubGameList {
                parameters["gameId"] = gameId
            }
            parameters["deviceType"] = "IOS"
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
            
        case .getBanner:
            request.httpMethod = method.rawValue
            parameters["carouselCategory"] = 1
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
            
        case .announcement:
            request.httpMethod = method.rawValue
            
        case .getFindRegisterActivityInfo:
            parameters["userStatus"] = 1
            
        case .getFindRechargeActivityInfo:
            parameters["userStatus"] = 1
            
        case .gameThirdPartyDownloadUrl(let gamePlatformId):
            request.httpMethod = method.rawValue
            parameters["gamePlatformId"] = gamePlatformId
        case .gameThirdPartyUpdatePassword(let gamePlatformId, let password):
            request.httpMethod = method.rawValue
            parameters["gamePlatformId"] = gamePlatformId
            parameters["password"] = password
        case .gameThirdPartyTransferToGame(let gamePlatformId):
            request.httpMethod = method.rawValue
            parameters["gamePlatformId"] = gamePlatformId
        case .gameTGList(let secondCurrency, let integration):
            if integration > 0 { // Do not pass if integration is 0
                parameters["integration"] = integration
            }
            if !secondCurrency.isEmpty {
                parameters["secondCurrency"] = secondCurrency
            }
            request.setHeader()
        default:
            break
        }
        
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
