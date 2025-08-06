//
//  WithdrawalHistoryApiRouter.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 19/9/23.
//

import Foundation
import Alamofire

enum WithdrawalHistoryApiRouter: @unchecked Sendable, URLRequestConvertible {
    case getWithdrawalHistory(dict: [String: Any])
    
    var path: String {
        switch self {
        case .getWithdrawalHistory:
            return "/kkr-games-orchestration-center/charge/withdrawList"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getWithdrawalHistory:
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
        case .getWithdrawalHistory(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request  
        }
    }
}
