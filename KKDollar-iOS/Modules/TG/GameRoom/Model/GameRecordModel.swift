//
//  GameRecordListResponse.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 02/07/25.
//

// MARK: - RecordListResponse
struct RecordListResponse: Codable {
    let datas: RecordListData?
    let respCode: Int?
    let respMsg: String?

    enum CodingKeys: String, CodingKey {
        case datas
        case respCode = "code"
        case respMsg = "message"
    }
}

struct RecordListData: Codable {
    let betTotal: BetTotal?
    let pageResult: PageResult?
    let subBetTotal: BetTotal?
}

struct BetTotal: Codable {
    let betMoney, validBetMoney, winLossMoney: Double?
}

struct PageResult: Codable {
    let count, currPage: Int?
    let data: [PageResultData]?
    let pageSize, totalPage: Int?
}

struct PageResultData: Codable, Identifiable {
    var id: Int {
        return (betTime ?? UUID().uuidString).hashValue
    }
    let betMoney, betValidMoney: Double?
    let bootNo, calcTime: String?
    let gameID: Int?
    let gameName, roundNo, tableNo: String?
    let winLossMoney: Double?
    let betTime: String?
    let status: Int?
    
    enum CodingKeys: String, CodingKey {
        case betMoney, betValidMoney, bootNo, calcTime
        case gameID = "gameId"
        case gameName, roundNo, tableNo, winLossMoney
        case status, betTime
    }
}

// MARK: - MoneyChangeListResponse
struct MoneyChangeListResponse: Codable {
    let datas: MoneyChange?
    let respCode: Int
    let respMsg: String

    enum CodingKeys: String, CodingKey {
        case datas
        case respCode = "code"
        case respMsg = "message"
    }
}
struct MoneyChange: Codable {
    let currPage, pageSize, totalPage, count: Int?
    let data: [MoneyChangeData]?
}
struct MoneyChangeData: Codable {
    var id: Int {
        return (createTime ?? UUID().uuidString).hashValue
    }
    let currency: String?
    let money: Double?
    let beforeMoney, afterMoney: Double?
    let remark: String?
    let orderType: Int?
    let orderTypeName, createTime: String?
    enum CodingKeys: String, CodingKey {
        case currency
        case beforeMoney
        case remark
        case orderType
        case money = "amount"
        case afterMoney = "amountAfter"
        case orderTypeName = "typeStr"
        case createTime = "datetime"
    }
}

// MARK: - Record Detail Model Response
struct RecordDetailsResponse: Codable {
    let datas: [RecordDetailsData]?
    let respCode: Int?
    let respMsg: String?

    enum CodingKeys: String, CodingKey {
        case datas
        case respCode = "code"
        case respMsg = "message"
    }
}

// MARK: - DataElement
struct RecordDetailsData: Codable, Identifiable {
    var id: String {
        calcTime ?? UUID().uuidString
    }
    let playName: String?
    let calcTime: String?
    let betMoney, betValidMoney, winLossMoney: Double?
}

// MARK: - Request model for API
struct RequestGetRecord {
    var pageSize: Int = 20
    var currentPage: Int = 1
    var startDate: String = ""
    var endDate: String = ""
    var gameId: String = ""
    var tableNo: String = ""
    var status: String = ""
    var secondCurrency: String = ""
}

// MARK: - Bet Limit
struct BetLimitResponse: Codable {
    let code: Int?
    let message: String?
}
