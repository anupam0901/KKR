//
//  EventRouter.swift
//  KKDollar-iOS
//
//  Created by lyborey on 10/8/23.
//

import Foundation
import Alamofire

enum EventApiRouter: URLRequestConvertible {

    case getEvent
    
    var path: String {
        switch self {
        case .getEvent:
//            return "/platformActivityInfo/v1/findPage"
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/activeList"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .getEvent:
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
        request.httpMethod = method.rawValue
        let parameters = Parameters()
//        request.headers
        switch self {
        case .getEvent:
            let customHeaders = [
                           "Authorization": ""
                       ]
            request.setHeader(customHeaders)
        }
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
