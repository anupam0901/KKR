//
//  RegistrationSettingsModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 26/08/24.
//

import Foundation
struct RegistrationSettingsModel: Codable {
    let id: Int?
    let merchantId: Int?
    let merchantCode: String?
    let domainName: String?
    let logoPath: String?
    let siteAddressPc: String?
    let siteAddressH5: String?
    let apkAddressIos: String?
    let apkAddressAndroid: String?
    let maxSupportedBankCard: Int?
    let isRegistrationAllowed: Bool?
    let registrationMaxNumberAllowed: Int?
    let subordinatesMaxNumber: Int?
    let bankAccountVerificationSwitch: Bool?
    let applicationMaintenanceSwitch: Bool?
    let gameMaintenanceSwitch: Bool?
    let rechargedVoucherSwitch: Bool?
    let rechargedVoucherIdSwitch: Bool?
    let thirdPartyPaymentSwitch: String?
    let accountSwitch: Bool?
    let accountVerificationCodeSwitch: Bool?
    let mobileRegisterSwitch: Bool?
    let passwordSwitch: Bool?
    let verificationCodeSwitch: Bool?
    let smsVerificationCodeSwitch: Bool?
    let accountLoginActive: Bool?
    let accountLoginPassword: Bool?
    let accountLoginVerification: Bool?
    let mobileLoginActive: Bool?
    let mobileLoginPassword: Bool?
    let mobileLoginVerification: Bool?
    let mobileLoginGraphics: Bool?
    let socialAccountLoginActive: Bool?
    let socialAccountMasterIds: String?
    let googleAuthenticationSwitch: Bool?
    let remark: String?
    let agentConfig: String?
    let codingZeroPointSetting: String?
    let codingRatio: String?
    let agentRebateLevel1: String?
    let agentRebateLevel2: String?
    let agentRebateLevel3: String?
    let everyoneSwitch: Bool?
    let rechargeMinAmount: String?
    let rechargeMaxAmount: String?
    let loginFailFrequency: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case merchantId
        case merchantCode
        case domainName
        case logoPath
        case siteAddressPc
        case siteAddressH5
        case apkAddressIos
        case apkAddressAndroid
        case maxSupportedBankCard
        case isRegistrationAllowed
        case registrationMaxNumberAllowed
        case subordinatesMaxNumber
        case bankAccountVerificationSwitch
        case applicationMaintenanceSwitch
        case gameMaintenanceSwitch
        case rechargedVoucherSwitch
        case rechargedVoucherIdSwitch
        case thirdPartyPaymentSwitch
        case accountSwitch
        case accountVerificationCodeSwitch
        case mobileRegisterSwitch
        case passwordSwitch
        case verificationCodeSwitch
        case smsVerificationCodeSwitch
        case accountLoginActive
        case accountLoginPassword
        case accountLoginVerification
        case mobileLoginActive
        case mobileLoginPassword
        case mobileLoginVerification
        case mobileLoginGraphics
        case socialAccountLoginActive
        case socialAccountMasterIds
        case googleAuthenticationSwitch
        case remark
        case agentConfig
        case codingZeroPointSetting
        case codingRatio
        case agentRebateLevel1
        case agentRebateLevel2
        case agentRebateLevel3
        case everyoneSwitch
        case rechargeMinAmount
        case rechargeMaxAmount
        case loginFailFrequency
    }
}
