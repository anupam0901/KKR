//
//  AgentCenterApiRouter.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 20/09/23.
//

import Foundation
import Alamofire

enum AgentCenterApiRouter: @unchecked Sendable, URLRequestConvertible {
    case getInviteCode
    case getMoney
    case getProxyCentreMyTeam
    case getCommission
    case receiveShareProfit
    case getProxyReport
    case getPerformance(dict: [String: Any])
    case getAgentIntroduction
    case eligibleWithdraw(amount: String)
    case getAgentCenter
    var path: String {
        switch self {
        case .getInviteCode:
            return "/kkr-games-orchestration-center/user/everyoneSpread"
        case .getMoney:
            return "/user/getMoney"
        case .getProxyCentreMyTeam:
            return "/kkr-games-orchestration-center/proxyCentre/myTeam"
        case .getCommission:
            return "/kkr-games-orchestration-center/proxyCentre/getCommission"
        case .receiveShareProfit:
            return "/proxyCentre/receiveShareProfit"
        case .getProxyReport:
            return "/kkr-games-orchestration-center/proxyCentre/agencyReport"
        case .getPerformance:
            return "/kkr-games-orchestration-center/proxyCentre/findAchievementList"  
        case .getAgentIntroduction:
            return "/kkr-games-orchestration-center/proxyCentre/agentRebate"
        case .eligibleWithdraw(let amount):
            return "/kkr-games-orchestration-center/proxyCentre/receiveShareProfit/\(amount)"    
        case .getAgentCenter:
            return "/kkr-games-orchestration-center/proxyCentre/agencyCenter"
        }
    }
    var method: HTTPMethod {
        switch self {
        case .getInviteCode:
            return .get
        case .getMoney:
            return .get
        case .getProxyCentreMyTeam:
            return .get
        case .getCommission:
            return .get
        case .receiveShareProfit:
            return .get
        case .getProxyReport:
            return .get
        case .getPerformance:
            return .post  
        case .getAgentIntroduction:
            return .get
        case .eligibleWithdraw:
            return .get  
        case .getAgentCenter:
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
        case .getPerformance(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request
        default:
            break
        }
        request.httpMethod = method.rawValue
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
