//
//  AgentReportDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 27/09/23.
//

import Foundation

struct AgentReportDataModel: Codable {    
    let account: String?
    // Amounts
    let allBetAmount: String?
    let allProfitAmount: String?
    let allRechargeAmount: String?
    let directBetAmount: String?
    let directProfitAmount: String?
    let directRechargeAmount: String?
    let otherBetAmount: String?
    let otherProfitAmount: String?
    let otherRechargeAmount: String?

    // Commissions
    let allBetCommission: String?
    let allProfitCommission: String?
    let allRechargeCommission: String?
    let directBetCommission: String?
    let directProfitCommission: String?
    let directRechargeCommission: String?
    let otherBetCommission: String?
    let otherProfitCommission: String?
    let otherRechargeCommission: String?
    let totalCommission: String?

    // Counts
    let allChargeNum: Int?
    let allGroupNum: Int?
    let allNumberOfBuyers: Int?
    let directBetNum: Int?
    let directChargeNum: Int?
    let directGroupNum: Int?
    let otherBetNum: Int?
    let otherChargeNum: Int?
    let otherGroupNum: Int?

    enum CodingKeys: String, CodingKey {

        case account
        case otherProfitCommission
        case allRechargeAmount
        case otherRechargeCommission
        case otherBetNum
        case allProfitCommission
        case directBetNum
        case otherProfitAmount
        case directRechargeAmount
        case allProfitAmount
        case totalCommission
        case allBetAmount
        case allChargeNum
        case directProfitAmount
        case otherRechargeAmount
        case allRechargeCommission
        case allGroupNum
        case directBetCommission
        case allBetCommission
        case allNumberOfBuyers
        case directBetAmount
        case directGroupNum
        case directChargeNum
        case otherBetCommission
        case directProfitCommission
        case otherBetAmount
        case otherChargeNum
        case directRechargeCommission
        case otherGroupNum
    }
}
