//
//  LuckyWheelRouter.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/9/24.
//

import Foundation
import Alamofire

enum LuckyWheelRouter: @unchecked Sendable, URLRequestConvertible {
    case getAnonymousAwardList(activityId: Int)
    case getUserAwardList(dict: [String: Any])
    case getfindTurntableAward(dict: [String: Any])
    case getfindTurntableNum(dict: [String: Any])
    case tapTurntableLottery(dict: [String: Any])
    case receiveTurnTable(dict: [String: Any])
    
    var path: String {
        switch self {
        case .getAnonymousAwardList:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/activity/anonymity/award/list"
        case .getUserAwardList:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/activity/award/list"
        case .getfindTurntableAward:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/findTurntable/award"
        case .getfindTurntableNum:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/findTurntableNum"
        case .tapTurntableLottery:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/turntableLottery"
        case .receiveTurnTable:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/turntableReceive"
        }
    }
    var method: HTTPMethod {
        switch self {
        case .getAnonymousAwardList:
            return .get
        case .getUserAwardList:
            return .post
        case .getfindTurntableAward:
            return .get
        case .getfindTurntableNum:
            return .get
        case .tapTurntableLottery:
            return .get
        case .receiveTurnTable:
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
        var parameters = Parameters()
       
        switch self {
        case .getAnonymousAwardList(let activityId):
            parameters["activityId"] = activityId
        case .getUserAwardList(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        case .getfindTurntableAward(let dict):
            parameters = dict
        case .getfindTurntableNum(let dict):
            parameters = dict
        case .tapTurntableLottery(let dict):
            parameters = dict
        case .receiveTurnTable(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            return request
        }
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
