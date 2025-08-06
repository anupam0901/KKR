//
//  ActivityDetailsModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 12/09/24.
//

import Foundation
enum AwardStatus {
    case passed
    case lock
    case missed
    case inProgress
    case recieved
}

enum ActivityStatus {
    case notStarted
    case running
    case ended
}

struct ActivityDetailsModel: Codable {
    let activityTimeStart: String?
    let activityTimeEnd: String?
    let activeTemplateRule: ActiveTemplateRule?
    let hotWheelRule: HotWheelRule?
    let rechargeAndRegisterRule: RechargeAndRegisterRule?
    let redPackRain: RedPackRain?
    let invitationRule: InvitationRule?
    let specialVenuesRule: SpecialVenuesRuleModel?
    let dailyFirstRecharge: DailyFirstRecharge?
    let newMemberFirstRecharge: DailyFirstRecharge?
    let appMainPic: String?
    let appListPic: String?
    let pcMainPic: String?
    let pcListPic: String?
    let activeDetail: String?
    let serverTime: Int?
    let activityName: String?
    let activityMainTitle: String?
    let target: Int?
    let periodType: Int?
    let activityStatus: Int?
    let specialVenueDailyRechargeRule: SpecialVenueDailyRechargeRule?
    var activityStatusEnum: ActivityStatus {
        switch activityStatus {
        case -1:
            return .notStarted
        case 0:
            return .running
        case 1:
            return .ended
        default:
            return .notStarted
        }
    }

    enum CodingKeys: String, CodingKey {

        case activityTimeStart
        case activityTimeEnd
        case activeTemplateRule
        case hotWheelRule
        case rechargeAndRegisterRule
        case redPackRain
        case invitationRule
        case specialVenuesRule
        case dailyFirstRecharge
        case newMemberFirstRecharge
        case appMainPic
        case appListPic
        case pcMainPic
        case pcListPic
        case activeDetail
        case periodType
        case serverTime
        case activityName
        case activityMainTitle
        case activityStatus
        case target
        case specialVenueDailyRechargeRule
    }
}

struct ActiveTemplateRule: Codable {
    let activeVenues: [ActiveVenues]?
    let activityApi: String?
    let vipLevel: Int?
    let incentiveMethods: Int?
    let openConditionType: Int?
    let openConditionValue: Int?
    let incentives: [Incentives]?

    enum CodingKeys: String, CodingKey {

        case activeVenues
        case activityApi
        case vipLevel
        case incentiveMethods
        case openConditionType
        case openConditionValue
        case incentives
    }
}

struct ActiveVenues: Codable {
    let activityPlatformId: Int?
    let gameVenueName: String?
    let gameVenueCode: String?
    let categoryId: Int?
    let categoryName: String?

    enum CodingKeys: String, CodingKey {
        case activityPlatformId
        case gameVenueName
        case gameVenueCode
        case categoryId
        case categoryName
    }
}

struct AwardCos: Codable {
//    let id: UUID?
    let awardNames: [AwardNames]?
    let awardType: Int?
    let image: String?
    let amount: Double?
    let freeWinRatio: Int?
    let superWinRatio: Int?
    
//    init(from decoder: any Decoder) throws {
//        let container = try decoder.container(keyedBy: CodingKeys.self)
//        self.id = try container.decode(UUID.self, forKey: .id)
//        self.awardNames = try container.decodeIfPresent([AwardNames].self, forKey: .awardNames)
//        self.awardType = try container.decodeIfPresent(Int.self, forKey: .awardType)
//        self.image = try container.decodeIfPresent(String.self, forKey: .image)
//        self.amount = try container.decodeIfPresent(Int.self, forKey: .amount)
//        self.freeWinRatio = try container.decodeIfPresent(Int.self, forKey: .freeWinRatio)
//        self.superWinRatio = try container.decodeIfPresent(Int.self, forKey: .superWinRatio)
//    }
//    
//    init(uid: UUID = UUID(), awardNames: [AwardNames], awardType: Int, image: String, amount: Int, freeWinRatio: Int, superWinRatio: Int) {
//        self.id = uid
//        self.awardNames = awardNames
//        self.awardType = awardType
//        self.image = image
//        self.amount = amount
//        self.freeWinRatio = freeWinRatio
//        self.superWinRatio = superWinRatio
//    }
    
//    static func == (lhs: AwardCos, rhs: AwardCos) -> Bool {
//        return lhs.id == rhs.id
//    }
//    
//    func hash(into hasher: inout Hasher) {
//        hasher.combine(id)
//    }
}
struct AwardNames: Codable {
    let language: String?
    let detail: String?

    enum CodingKeys: String, CodingKey {

        case language
        case detail
    }
}
struct AwardProgramme: Codable {
    let day: String?
    let amount: Int?
    var isToday: Bool?
    var status: AwardStatus?
    enum CodingKeys: String, CodingKey {
        case day
        case amount
    }
}

struct AwardRules: Codable {
    let invitationCstNum: Int?
    let invitationAwardAmount: Int?
    let invitedAwardAmount: Int?
    let multiple: Int?
    let cellingReceiveAmount: Int?

    enum CodingKeys: String, CodingKey {

        case invitationCstNum
        case invitationAwardAmount
        case invitedAwardAmount
        case multiple
        case cellingReceiveAmount
    }
}

struct HotWheelRule: Codable {
    let loginCnt: Int?
    let costAmount: Double?
    let costCurrency: String?
    let bindCard: Bool?
    let rechargeTimes: Int?
    let freeLotteryRatio: Int?
    let awardCos: [AwardCos]?

    enum CodingKeys: String, CodingKey {
        case loginCnt, costAmount, costCurrency, freeLotteryRatio
        case awardCos, bindCard, rechargeTimes
    }
}

struct Incentives: Codable {
    let id = UUID()
    let vipLevel: Int?
    let amount: Int?
    let entryFee: Int?
    let ratio: Double?
    let magnification: Double?
    let enrolmentRewards: Int?
    let numberOfPrizewinners: Int?
    let bonusRatio: String?

    enum CodingKeys: String, CodingKey {

        case vipLevel = "level"
        case amount
        case entryFee
        case ratio
        case magnification
        case enrolmentRewards
        case numberOfPrizewinners
        case bonusRatio
    }
}
struct InvitationRule: Codable {
    let taskName: String?
    let condition: Int?
    let firstDepositAmount: Int?
    let awardRules: [AwardRules]?

    enum CodingKeys: String, CodingKey {

        case taskName
        case condition
        case firstDepositAmount
        case awardRules
    }
}

struct RechargeAndRegisterRule: Codable {
    let rechargeAmount: Int?
    let getAwardSingleRechargeAmount: Double?
    let getAwardDaySumRechargeAmount: Double?
    let awardProgramme: [AwardProgramme]?

    enum CodingKeys: String, CodingKey {

        case rechargeAmount
        case getAwardSingleRechargeAmount
        case getAwardDaySumRechargeAmount
        case awardProgramme
    }
}

struct RedPackRain: Codable {
    let beginTipTime: Int?
    let delayTime: Int?
    let perRedPackCeilings: Int?
    let countDownSecond: Int?
    let redPackCeilings: Int?
    let auditMultiplier: Int?
    let redPackRainTimes: [RedPackRainTimes]?
    let vipConfigs: [VipConfigs]?

    enum CodingKeys: String, CodingKey {

        case beginTipTime
        case delayTime
        case perRedPackCeilings
        case countDownSecond
        case redPackCeilings
        case auditMultiplier
        case redPackRainTimes
        case vipConfigs
    }
}

struct RedPackRainTimes: Codable {
    let dataStr: String?
    let times: [Times]?
    let status: Int?
    enum CodingKeys: String, CodingKey {
        case dataStr
        case times
        case status
    }
}
struct Times: Codable {
    let timeStr: String?
    let status: Int?

    enum CodingKeys: String, CodingKey {
        case timeStr
        case status
    }
}
struct VipConfigs: Codable {
    let index: Int?
    let vipLevelId: Int?
    let vipLevelName: String?
    let vipLevel: Int?
    let minAmount: Int?
    let maxAmount: Int?
    let maxCount: Int?
    let winRatio: Double?

    enum CodingKeys: String, CodingKey {
        case index
        case vipLevelId
        case vipLevelName
        case vipLevel
        case minAmount
        case maxAmount
        case maxCount
        case winRatio
    }
}

struct JoinFlagModel: Codable {
    var joinFlag: Bool?
    var level, status, awardAmount, turnovers: Int?
    var multiplier: Int?
}

struct AnonymousAwardModel: Codable, Identifiable, Hashable {
    let id = UUID()
    var recordID: Int?
    var memberName, memberAccount: String?
    var awardType: Int?
    var awardAmount: Double?
    var date: String?
    var multiplier: Double?
    var isAdded: Bool = true

    enum CodingKeys: String, CodingKey {
        case recordID = "recordId"
        case memberName, memberAccount, awardType, awardAmount, date
        case multiplier
    }
}

// MARK: - SpecialVenuesRuleModel
struct SpecialVenuesRuleModel: Codable {
    let withdrawMethod: Int?
    let activeVenue: ActiveVenues?
    let awardMethod, numberOfDay: Int?
    let rechargeFloor, rechargeCeil: Double?
}

struct DailyFirstRecharge: Codable {
    let rechargeFloor: Int?
    let currency: String?
    let vipLevel: Int?
    let dailyTimes: Int?
    
    enum CodingKeys: String, CodingKey {
        case rechargeFloor
        case currency
        case vipLevel
        case dailyTimes
    }
}

struct SpecialVenueDailyRechargeRule: Codable {
    let numberOfDay: Int?
    let vipLevel: Int?
    let ruleDetail: [FirstDepositRule]?
    let incentiveMethods: Int?
    let activeVenue: ActiveVenues?
}

struct FirstDepositRule: Codable {
    let bonusCurrency: String?
    let rechargeAmount: Double?
    let rechargeCurrency: String?
    let ratioOrBonus: Double?
    let multiplier: Double?
}
