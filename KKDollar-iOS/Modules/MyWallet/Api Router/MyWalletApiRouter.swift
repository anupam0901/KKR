//
//  MyWalletApiRouter.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 13/9/23.
//

import Foundation
import Alamofire

enum MyWalletApiRouter: URLRequestConvertible {
    case getWalletList
    
    var path: String {
        switch self {
        case .getWalletList:
            return "/kkr-games-orchestration-center/gameWallet/walletList"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getWalletList:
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
        let parameters = Parameters()
        request.httpMethod = method.rawValue
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
