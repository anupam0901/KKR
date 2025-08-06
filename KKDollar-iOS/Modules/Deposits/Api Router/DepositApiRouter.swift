//
//  DepositApiRouter.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 28/8/23.
//

import Foundation
import Alamofire

enum DepositApiRouter: @unchecked Sendable, URLRequestConvertible {
    case collectBankCard
    case uploadScreenshot
    case chargeSubmit(dict: [String: Any])
    case getDepositHistory(dict: [String: Any])
    case generatePaymentLink(dict: [String: Any])
//    case getFindPaySwitch
    case getFindPaySwitchPage
    
    // Crypto
    case getCoinCurrencyList
    case submitCryptoDeposit(dict: [String: Any])
    
    var path: String {
        switch self {
        case .collectBankCard:
            return "/kkr-games-orchestration-center/charge/collect_bankcards"
        case .uploadScreenshot:
            return "/kkr-games-orchestration-center/files/files-anon"
        case .chargeSubmit:
            return "/kkr-games-orchestration-center/charge/submit"
        case .getDepositHistory:
            return "/kkr-games-orchestration-center/charge/chargeOrderList"
        case .generatePaymentLink:
            return "/kkr-games-orchestration-center/pay/generatePaymentLink"
        case .getFindPaySwitchPage:
            return "/kkr-games-orchestration-center/pay/findPaySwitchPage"
        case .getCoinCurrencyList:
            return "/kkr-games-orchestration-center/charge/collect_virtualCoinWallet"
        case .submitCryptoDeposit:
            return "/kkr-games-orchestration-center/charge/virtualCoinWalletSubmit"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .collectBankCard:
               return .get
        case .uploadScreenshot:
            return .post
        case .chargeSubmit:
            return .post
        case .getDepositHistory:
            return .post
        case .generatePaymentLink:
            return .get
        case .getFindPaySwitchPage:
            return .get
        case .getCoinCurrencyList:
            return .get
        case .submitCryptoDeposit:
            return .post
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
        request.httpMethod = method.rawValue
        switch self {
        case .chargeSubmit(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        case .getDepositHistory(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request  
//            parameters["pageCode"] = currentPage
        case .generatePaymentLink(let dict):
            parameters = dict
        case .submitCryptoDeposit(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        default:
            break
        }
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
