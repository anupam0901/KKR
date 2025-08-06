//
//  ActivityRouter.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 12/09/24.
//

import Foundation
import Alamofire

enum ActivityApiRouter: @unchecked Sendable, URLRequestConvertible {
    case getActivity(dict: [String: Any])
    case getCustomerBaseInfo(dict: [String: Any])
    case getRegisterRewardReceive(dict: [String: Any])
    case getRegchargeRewardReceive(dict: [String: Any])
    case getQrLink(dict: [String: Any])
    case claimReferralAmount(dict: [String: Any])
    case getInviteBoardDetails(dict: [String: Any])
    case redPackRainLottery(dict: [String: Any])
    case redPackRainLotteryResult(dict: [String: Any])
    case joinActivity(dict: [String: Any])
    case getJoinActivityInfo(dict: [String: Any])
    case claimRunningWaterActivity(dict: [String: Any])
    case getRankingList(dict: [String: Any])
    case getPrizeClaimList
    case claimActivityAmount(dict: [String: Any])
    case runningWater(dict: [String: Any])
    case claimActivityReward(dict: [String: Any])
    case claimTournamentReward(dict: [String: Any])
    case getRedEnvelopRemainCount(dict: [String: Any])
    case getRechargeJoinInfo(dict: [String: Any])
    case getNewMemberFDJoinInfo(dict: [String: Any])
    case getDailyFDJoinInfo(dict: [String: Any])

    var path: String {
        switch self {
        case .getActivity:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/activity/detail"
        case .getCustomerBaseInfo:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/activity/rechargeOrRegister/customerBaseInfo"
        case .getRegisterRewardReceive:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/registerRewardReceive"
        case .getRegchargeRewardReceive:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/rechargeRewardReceive"
        case .getQrLink:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/invite/url"
        case .getInviteBoardDetails:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/invite/board"
        case .joinActivity:
            return "/kkr-games-orchestration-center/platformActivityInfo/join/activity"
        case .getJoinActivityInfo:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/activity/join/info"
        case .claimReferralAmount:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/invite/receive" 
        case .redPackRainLottery:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/redPackRainLottery"    
        case .redPackRainLotteryResult:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/redPackRainLotteryResult"
        case .claimRunningWaterActivity:
            return "/kkr-games-orchestration-center/platformActivityInfo/runningWater/receive"
        case .getRankingList:
            return "/kkr-games-orchestration-center/platformActivityInfo/contest/rank"
        case .getPrizeClaimList:
            return "/kkr-games-orchestration-center/activity/pending/incentive"   
        case .claimActivityAmount:
            return "/kkr-games-orchestration-center/activity/pending/incentive/receive"       
        case .runningWater:
            return "/kkr-games-orchestration-center/platformActivityInfo/activity/runningWater"    
        case .claimActivityReward:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/common/activity/receive" 
        case .claimTournamentReward:
            return "/kkr-games-orchestration-center/platformActivityInfo/contest/win/receive"  
        case .getRedEnvelopRemainCount:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/redPackRainLotteryTimes"
        case .getRechargeJoinInfo:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/gameVenue/recharge/joinInfo"  
        case .getNewMemberFDJoinInfo:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/newMember/recharge/joinInfo"
        case .getDailyFDJoinInfo:
            return "/kkr-games-orchestration-center/platformActivityInfo/v1/dailyActivity/recharge/joinInfo"
        }
    }
    var method: HTTPMethod {
        switch self {
        case .getActivity:
            return .get 
        case .getCustomerBaseInfo:
            return .get   
        case .getRegisterRewardReceive:
            return .get    
        case .getRegchargeRewardReceive:
            return .get
        case .getQrLink:
            return .get
        case .getInviteBoardDetails:
            return .get 
        case .claimReferralAmount:
            return .get
        case .joinActivity:
            return .post
        case .getJoinActivityInfo:
            return .get
        case .redPackRainLottery:
            return .post    
        case .redPackRainLotteryResult:
            return .post
        case .claimRunningWaterActivity:
            return .post 
        case .getRankingList:
            return .post
        case .getPrizeClaimList:
            return .get 
        case .claimActivityAmount:
            return .get   
        case .runningWater:
            return .get    
        case .claimActivityReward:
            return .get    
        case .claimTournamentReward:
            return .get
        case .getRedEnvelopRemainCount:
            return .post
        case .getRechargeJoinInfo:
            return .get
        case .getNewMemberFDJoinInfo:
            return .get 
        case .getDailyFDJoinInfo:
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
        case .getActivity(let dict):
            parameters = dict
        case .getCustomerBaseInfo(let dict):
            parameters = dict 
        case .getRegisterRewardReceive(let dict):
            parameters = dict     
        case .getRegchargeRewardReceive(let dict):
            parameters = dict
        case .getQrLink(let dict):
            parameters = dict   
        case .getInviteBoardDetails(let dict):
            parameters = dict
        case .joinActivity(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request
        case .getJoinActivityInfo(let dict):
            parameters = dict
        case .claimReferralAmount(let dict):
            parameters = dict   
        case .redPackRainLottery(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request    
        case .redPackRainLotteryResult(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request  
        case .claimRunningWaterActivity(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue  
            return request  
        case .claimActivityReward(let dict):
            parameters = dict
//            request = try JSONEncoding.default.encode(request, with: parameters)
//            request.httpMethod = method.rawValue
//            return request 
        case .getRankingList(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            return request
        case .claimActivityAmount(let dict):
            parameters = dict
        case .runningWater(let dict):
            parameters = dict    
        case .claimTournamentReward(let dict):
            parameters = dict     
        case .getRedEnvelopRemainCount(let dict):
            parameters = dict
            request = try JSONEncoding.default.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            let customHeaders = [
                           "Authorization": ""
                       ]
            request.setHeader(customHeaders)
            return request
        case .getRechargeJoinInfo(let dict):
            parameters = dict
        case .getNewMemberFDJoinInfo(let dict):
            parameters = dict
        case .getDailyFDJoinInfo(let dict):
            parameters = dict
        default:
            break
        }
        request = try encoding.encode(request, with: parameters)
        return request
    }
}
