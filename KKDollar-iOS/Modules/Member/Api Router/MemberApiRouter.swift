//
//  MemberApiRouter.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 1/9/23.
//

import Foundation
import Alamofire

enum MemberApiRouter: URLRequestConvertible {

    case getUserMoney
    case getTGUserMoney(currency: String)
    case oneKeyRestore
    case vipLevelInfo
    case getUserBankList
    case receiveAward(awardType: Int, level: Int)
    case getSingleRecover(gameVenueCode: String)
    case updateUserInfo(email: String, memberAccount: String,phone: String, country: Int, type: UserModifierType)
    
    var path: String {
        switch self {
        case .getUserMoney:
            return "/kkr-games-orchestration-center/user/getMoney"
        case .getTGUserMoney:
            return "/kkr-games-orchestration-center/game/tg/user/balance"
        case .oneKeyRestore:
            return "/kkr-games-orchestration-center/gameWallet/oneKeyRecover"
        case .vipLevelInfo:
            return "/kkr-games-orchestration-center/user/levelInfo"
        case .receiveAward:
            return "/kkr-games-orchestration-center/user/receiveAward"
        case .getSingleRecover:
            return "/kkr-games-orchestration-center/gameWallet/singleRecover"
        case .updateUserInfo:
            return "/kkr-games-orchestration-center/user/updateUserInfo"
        case .getUserBankList:
            return "/kkr-games-orchestration-center/charge/bankList"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .getUserMoney:
            return .get
        case .getTGUserMoney:
            return .get
        case .oneKeyRestore:
            return .post
        case .vipLevelInfo:
            return .get
        case .receiveAward:
            return .post
        case .getSingleRecover:
            return .get
        case .updateUserInfo:
            return .post
        case .getUserBankList:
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
        request.httpMethod = method.rawValue
        var parameters = Parameters()
        switch self {
        case .getUserMoney:
            request.setHeader()
        case .getTGUserMoney(let currency):
            if !currency.isEmpty {
                parameters["secondCurrency"] = currency
            }
            request.setHeader()
        case .oneKeyRestore:
            request.setHeader()
        case .vipLevelInfo:
            request.setHeader()
        case .receiveAward(let awardType, let level):
            request.setHeader()
            parameters["awardType"] = awardType
            parameters["level"] = level
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        case .getSingleRecover(let gameVenueCode):
            parameters["gameVenueCode"] = gameVenueCode
        case .updateUserInfo(let email, let memberAccount, let phone, let country,let type):
            switch type {
            case .username:
                parameters["memberAccount"] = memberAccount
            case  .email:
                parameters["email"] = email
            case .mobile:
                parameters["phoneAreaCode"] = country
                parameters["phone"] = phone
            }
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        case .getUserBankList:
            request.httpMethod = method.rawValue
        }
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
