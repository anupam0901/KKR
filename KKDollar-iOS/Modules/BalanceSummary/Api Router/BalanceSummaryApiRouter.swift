//
//  BalanceSummaryApiRouter.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 19/9/23.
//

import Foundation
import Alamofire

enum BalanceSummaryApiRouter: @unchecked Sendable, URLRequestConvertible {
    case getBalanceSummaryHistory(dict: [String: Any])
    
    var path: String {
        switch self {
        case .getBalanceSummaryHistory:
            return "/kkr-games-orchestration-center/accountChange/accountChangeList"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getBalanceSummaryHistory:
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
        case .getBalanceSummaryHistory(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request  
        }
    }
}
