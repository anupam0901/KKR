//
//  RegistrationRouter.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 17/08/23.
//

import Foundation
import Alamofire

enum RegistrationRouter: @unchecked Sendable, URLRequestConvertible {
    
    case registration(dict: [String: Any])
    case checkVerificationUI
    case getRegisterSettings
    case getVerificationCode(dict: [String: Any])
    case checkAccountValidation(dict: [String: Any])
    case checkPhoneValidation(dict: [String: Any])
    case getCountryCode
    case sendOtp(dict: [String: Any])
    case register(dict: [String: Any])
    
    var path: String {
        switch self {
        case .registration:
            return "/auth/register"
        case .checkVerificationUI:
            return "/platformConfig/checkVerificationSwitch"
        case .getVerificationCode:
            return "/kkr-games-orchestration-center/auth/verification/image"   
        case .getRegisterSettings:
            return "/kkr-games-orchestration-center/platformConfig/setting"
        case .checkPhoneValidation:
            return "/kkr-games-orchestration-center/auth/checkPhoneIsRegister"
        case .checkAccountValidation:
            return "/kkr-games-orchestration-center/auth/checkAccountIsRegister"
        case .register:
            return "/kkr-games-orchestration-center/auth/register" 
        case .getCountryCode:
            return "/kkr-games-orchestration-center/auth/phone/areaCode"
        case .sendOtp:
            return "/kkr-games-orchestration-center/auth/getVerificationCode"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .registration:
            return .post
        case .checkVerificationUI:
            return .get
        case .getVerificationCode:
            return .get
        case .getRegisterSettings:
            return .get      
        case .checkAccountValidation:
            return .get
        case .checkPhoneValidation:
            return .get
        case .register:
            return .post 
        case .getCountryCode:
            return .get 
        case .sendOtp:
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
        
        var parameters = Parameters()
        switch self {
        case .registration(let dict):
            parameters = dict
        case .getVerificationCode(let dict):
            parameters = dict 
        case .checkAccountValidation(let dict):
            parameters = dict 
        case .checkPhoneValidation(let dict):
            parameters = dict  
        case .register(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request  
        case .sendOtp(let dict):
            parameters = dict
        default:
            break
        }
        request.httpMethod = method.rawValue
        
        request = try encoding.encode(request, with: parameters)
        
        if method == .post {
            request.httpBody = parameters.percentEncoded()
//            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        }
        return request
    }
}
