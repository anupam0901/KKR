//
//  RollingRouter.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/9/23.
//

import Foundation
import Alamofire

enum RollingRouter: URLRequestConvertible {

    case getRollingDetail(pageNum: Int, startTime: String, endTime: String)
    case receiveRolling
    
    var path: String {
        switch self {
        case .getRollingDetail:
            return "/kkr-games-orchestration-center/washCode/list"
        case .receiveRolling:
            return "/kkr-games-orchestration-center/washCode/receiveWashCode"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .getRollingDetail:
            return .post
        case .receiveRolling:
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
        case .getRollingDetail(let pageNum, let startTime, let endTime):
            parameters["pageNum"] = pageNum
            parameters["pageSize"] = Constants.pageSize
            parameters["startTime"] = startTime
            parameters["endTime"] = endTime
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        case .receiveRolling:
            break
        }
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
