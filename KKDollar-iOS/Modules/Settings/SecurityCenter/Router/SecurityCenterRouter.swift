//
//  SecurityCenterRouter.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 13/9/23.
//

import Foundation
import Alamofire

enum SecurityCenterRouter: URLRequestConvertible {
    
    case loginSetting(old: String, new: String, confirm: String)
    case withdrawSetting(old: String, new: String, confirm: String)
    case isFirstUpdateWithdrawPassword
    
    var path: String {
        switch self {
        case .withdrawSetting:
            return "/kkr-games-orchestration-center/user/updateWithdrawPassword"
        case .loginSetting:
            return "/kkr-games-orchestration-center/user/updateLoginPassword" 
        case .isFirstUpdateWithdrawPassword:
            return "/kkr-games-orchestration-center/user/isFirstUpdateWithdrawPassword"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .withdrawSetting:
            return .post
        case .loginSetting:
            return .post
        case .isFirstUpdateWithdrawPassword:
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
        case .withdrawSetting(let old, let new, let confirm):
            parameters["oldPassword"] = old
            parameters["newPassword"] = new
            parameters["confirmPassword"] = confirm
            
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        case .loginSetting(let old, let new, let confirm):
            parameters["oldPassword"] = old
            parameters["newPassword"] = new
            parameters["confirmPassword"] = confirm
            
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        case .isFirstUpdateWithdrawPassword:
            break
        }
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
