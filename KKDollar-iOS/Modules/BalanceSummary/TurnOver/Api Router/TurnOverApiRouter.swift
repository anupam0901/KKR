//
//  TurnOverApiRouter.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 18/9/23.
//

import Foundation
import Alamofire

enum TurnOverApiRouter: @unchecked Sendable, URLRequestConvertible {
    case getTurnOverHistory(dict: [String: Any])
    
    var path: String {
        switch self {
        case .getTurnOverHistory:
            return "/kkr-games-orchestration-center/rechargeTurnover/findPage"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getTurnOverHistory:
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
        case .getTurnOverHistory(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request
        }
    }
}
