//
//  WithdrawRouter.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 20/9/23.
//

import Foundation
import Alamofire

enum WithdrawRouter: @unchecked Sendable, URLRequestConvertible {

    case withdraw(dict: [String: Any])
    
    case getUserVirtualCoinlist
    case getVirtualCoinlist
    case addAddress(dict: [String: Any])
    case submitCryptoWithdraw(dict: [String: Any])
    
    var path: String {
        switch self {
        case .withdraw:
            return "/kkr-games-orchestration-center/charge/withdraw/submit"
            
        case .getUserVirtualCoinlist:
            return "/kkr-games-orchestration-center/charge/virtualCoinWalletList"
        case .getVirtualCoinlist:
            return "/kkr-games-orchestration-center/bankcard/virtualCoinlist"
        case .addAddress:
            return "/kkr-games-orchestration-center/bankcard/boundWalletAddress"
        case .submitCryptoWithdraw:
            return "/kkr-games-orchestration-center/charge/withdraw/virtualCoinSubmit"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .withdraw:
            return .post
         
        case .getUserVirtualCoinlist:
            return .get
        case .getVirtualCoinlist:
            return .get
        case .addAddress:
            return .post
        case .submitCryptoWithdraw:
            return .post
        }
    }
    
    var encoding: JSONEncoding {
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
        case .withdraw(let dict):
           parameters = dict
            
        case .getUserVirtualCoinlist:
            request = try URLEncoding.default.encode(request, with: parameters)
            return request
        case .getVirtualCoinlist:
            request = try URLEncoding.default.encode(request, with: parameters)
            return request
        case .addAddress(let dict):
            parameters = dict
        case .submitCryptoWithdraw(let dict):
            parameters = dict
        }
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
