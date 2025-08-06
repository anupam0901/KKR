//
//  LoginRouter.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 17/08/23.
//

import Foundation
import Alamofire

enum LoginRouter: @unchecked Sendable, URLRequestConvertible {
    
    case login(dict: [String: Any])
    case getUserInfo
    case getCaptcha(dict: [String: Any])
    case loginUser(dict: [String: Any])
    case sendOtp(dict: [String: Any])
    case forgotPassword(dict: [String: Any])
    case resetPassword(dict: [String: Any])

    var path: String {
        switch self {
        case .login:
            return "/auth/login"
        case .getUserInfo:
            return "/kkr-games-orchestration-center/user/info"
        case .getCaptcha:
            return "/kkr-games-orchestration-center/auth/verification/image"   
        case .loginUser:
            return "/kkr-games-orchestration-center/auth/login"
        case .sendOtp:
            return "/kkr-games-orchestration-center/auth/login" 
        case .forgotPassword:
            return "/kkr-games-orchestration-center/auth/valid/sms/code"     
        case .resetPassword:
            return "/kkr-games-orchestration-center/auth/mobile/reset/login/password"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .login:
            return .post
        case .getUserInfo:
            return .get    
        case .getCaptcha:
            return .get     
        case .sendOtp:
            return .get
        case .loginUser:
            return .post
        case .forgotPassword:
            return .get
        case .resetPassword:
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
        case .login(let dict):
            parameters = dict 
        case .loginUser(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request  
        case .resetPassword(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request
        case .sendOtp(let dict):
            parameters = dict 
        case .getCaptcha(let dict):
            parameters = dict 
        case .forgotPassword(let dict):
            parameters = dict
        default:
            break
        }
        
        request.httpMethod = method.rawValue
        request = try encoding.encode(request, with: parameters)
        
        if method == .post {
            request.httpBody = parameters.percentEncoded()
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        }
        return request
    }
}
