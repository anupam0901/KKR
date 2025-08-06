//
//  DepositModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 28/8/23.
//

import Foundation

struct Testing: Codable {
    let msg: String?
    let code: Int?
}

struct CollectBankCardModel: Codable, Equatable {
    let bankcardList: [BankcardList]?
    let bankIcon: String?
    let bankName: String?
    let bankId: Int?
}

// MARK: - BankcardList
struct BankcardList: Codable, Equatable {
    var id: Int?
    var singleMinPayout, singleMaxPayout, singleMinReceive, singleMaxReceive: Double?
    var bankQrScan: String?
    var bankNo, accountName: String?
}

struct ChargeSwitchModel: Codable {
    let msg: String?
    let data: Bool?
    let code: Int?
}

// MARK: - chargeSwitch
struct ChargeSwitch: Codable {
    let msg: String?
    let data: ChargeSwitchData?
    let code: Int?
}

struct ChargeSwitchData: Codable {
    let createTime, updateTime, createBy: String
    let updateBy: String?
    let id, userID: Int
    let orderNo: String
    let payBankcardName: String?
    let status: Int
    let remitter: String
    let remitType: Int
    let chargeAmount: String
    let betRate: Int
    let chargeURL, remark: String
    let bankcardID, firstProxy, secondProxy, thirdProxy: Int
    let lastModifier: String?
    let type, firstType: Int?
    let succeedTime: String?

    enum CodingKeys: String, CodingKey {
        case createTime, updateTime, createBy, updateBy, id
        case userID = "userId"
        case orderNo, payBankcardName, status, remitter, remitType, chargeAmount, betRate
        case chargeURL = "chargeUrl"
        case remark
        case bankcardID = "bankcardId"
        case firstProxy, secondProxy, thirdProxy, lastModifier, type, firstType, succeedTime
    }
}

struct RequestPayModel {
    let isVoucherSwitch: Bool
    let isVoucherIdSwitch: Bool
    let chargeAmount: String
    let remitterName: String
    var bankcardId: String?
    let voucher: String
    let voucherTransactionID: String
    var walletAddress: String?
    var walletAddressID: String?
}

struct ScreenshotModel: Codable {
    let id: Int?
    let createdTime, updatedTime, createdBy, updatedBy: String?
    let fileName: String?
    let isImg: Bool?
    let contentType: String?
    let size: Int?
    let path: String?
    let url: String?
    let source: String?
}

struct ImageData: Decodable {
    let name: String
    let imageData: Data
}

// MARK: - DepositHistory
struct DepositHistory: Codable {
    let id: UUID = UUID()
    let amount: Double?
    let orderStatus: String?
    let method: String?
    let createdTime: String?
    
    enum CodingKeys: String, CodingKey {
        case amount
        case orderStatus
        case method
        case createdTime
    }
    
}
