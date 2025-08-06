//
//  MasterInfoModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 20/8/24.
//

import Foundation

// MARK: - MasterInfoModel
struct MainInfoModel: Codable {
    let merchantID: Int?
    let merchantCode, domainName: String?
    let logoPath: String?
    let siteAddressPC, siteAddressH5, apkAddressIos, apkAddressAndroid: String?
    let currency: [Currency]?
    let otpCodeSecond: Int?
    let maxSupportedBankCard: Int?
    
    let telegramRecharge: String?
    
    let rechargeConfigOnline: String?
    let rechargeConfigOffline: String?
    let rechargeConfigVirtualCoin: String?
    
    let depositConfigBankcard: String?
    let depositConfigVirtualCoin: String?
    
    let withdrawalMinMoney: String?
    let withdrawalMaxMoney: String?
    let onGoingActivity: [OnGoingActivity]?
    enum CodingKeys: String, CodingKey {
        case merchantID = "merchantId"
        case onGoingActivity = "onGoingActivity"
        case merchantCode, domainName, logoPath
        case siteAddressPC = "siteAddressPc"
        case siteAddressH5, apkAddressIos, apkAddressAndroid, currency
        case otpCodeSecond
        case telegramRecharge, rechargeConfigOnline, rechargeConfigOffline, rechargeConfigVirtualCoin
        case depositConfigBankcard, depositConfigVirtualCoin
        case maxSupportedBankCard
        case withdrawalMinMoney
        case withdrawalMaxMoney
    }
}
struct OnGoingActivity: Codable {
    let activityType: Int?
    let activityId: Int?
    let activityName: String?

    enum CodingKeys: String, CodingKey {
        case activityType
        case activityId
        case activityName
    }
}

// MARK: - Currency
struct Currency: Codable {
    let currencyID: Int?
    let currencyCode, currencyName, symbol: String?
    let currencyIcon: String?

    enum CodingKeys: String, CodingKey {
        case currencyID = "currencyId"
        case currencyCode, currencyName, symbol, currencyIcon
    }
}

struct ConfigRechargeModel: Codable {
    let h5: Int
    let pc: Int
    let ios: Int
    let android: Int
}
