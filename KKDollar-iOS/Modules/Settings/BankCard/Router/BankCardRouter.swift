//
//  BankCardRouter.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 15/9/23.
//

import Foundation
import Alamofire

enum BankCardRouter: URLRequestConvertible {
    
    case getUserBankList
    case getBankCardList
    case registerBankAcc(model: SubmitBankCardModel)
    case updateBankAcc(id: Int, paymentCode: String)

    var path: String {
        switch self {
        case .getUserBankList:
            return "/kkr-games-orchestration-center/charge/bankList"
        case .getBankCardList:
            return "/kkr-games-orchestration-center/bankcard/banklist"
        case .registerBankAcc:
            return "/kkr-games-orchestration-center/bankcard/bound"
        case .updateBankAcc:
            return "/kkr-games-orchestration-center/charge/bank/info/update"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getUserBankList:
            return .get
        case .getBankCardList:
            return .get
        case .registerBankAcc:
            return .post
        case .updateBankAcc:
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
        switch self {
        case .getUserBankList:
            request.httpMethod = method.rawValue
        case .getBankCardList:
            request.httpMethod = method.rawValue
        case .registerBankAcc(let model):
            request.httpMethod = method.rawValue
            parameters["bankId"] = model.bankId
            parameters["bankName"] = model.bankName
            parameters["bankAccount"] = model.bankAccount
            parameters["address"] = model.address
            parameters["realName"] = model.realName
            parameters["bankType"] = model.bankType
            if !model.paymentCode.isEmpty {
                parameters["paymentCode"] = model.paymentCode
            }
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        case .updateBankAcc(let id, let paymentCode):
            request.httpMethod = method.rawValue
            parameters["id"] = id
            parameters["paymentCode"] = paymentCode
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        }
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
