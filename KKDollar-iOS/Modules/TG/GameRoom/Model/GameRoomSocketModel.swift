//
//  GameRoomSocketModel.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 8/7/25.
//
import Foundation

struct LobbySocketData: Codable {
    let code: Int?
    var data: SocketData?
    let type, respMsg: String?

    enum CodingKeys: String, CodingKey {
        case code, data, type
        case respMsg = "resp_msg"
    }
}

struct SocketData: Codable {
    var isFirst: Bool?
    let gameID: Int?
    let result, gameName: String?
    let placeID: Int?
    // Data for "type":"bet_pot"",
    let betPotDetailVos: [BetPotDetailVo]?
    let bootNo, roundNo, tableNo: String?
    let bankerNum, roundNum, playerPairNum, pairNum: Int?
    let  dragonNum, tigerNum: Int?
    let point: Int?
    let bankerPairNum, tieNum, playerNum, calcSecond, betSecond: Int?
    let remainSecond: Int?
    let status: Int?
    // Data for "type":"user_enter",
    let symbol: String?
    let money: Double?
    let groupID: Int?
    let nickname, currency, seatNo: String?
    let userID: Int?
    let username: String?
    // Data for "type":"user_enter",
    var location: String?
    let totalPayoffMoney: Double?
    var userMoney: Double?
    var washCodeMoney: Double?
    let banker2, banker1, banker3: String?
    let player1, player2, player3: String?
    let dragon1, tiger1: String?
    let confirmTime, updateTime, createTime: Int?
    let bankerPoint, playerPoint: Int?
    let dragonPoint, tigerPoint: Int?
    let playerOver, bankerOver: Bool?
    let playerNeedCard, bankerNeedCard: Bool?
    let tableOnlineStatus: Int?
    // for entered Player
    enum CodingKeys: String, CodingKey {
        case gameID = "gameId"
        case result, gameName
        case placeID = "placeId"
        case bootNo, roundNo, tableNo
        case bankerNum, roundNum, playerPairNum, pairNum
        case bankerPairNum, tieNum, playerNum, status, calcSecond, betSecond
        case betPotDetailVos
        // Data for "type":"user_enter",
        case symbol, money
        case groupID = "groupId"
        case nickname, currency, seatNo
        case userID = "userId"
        case username
        case remainSecond
        case totalPayoffMoney
        case userMoney
        case washCodeMoney
        // Data for "type":""type":"add_card",",
        case location
        case point
        case banker2, banker1, banker3
        case player1, player2, player3
        case confirmTime, updateTime, createTime
        case playerPoint, bankerPoint
        case playerOver, bankerOver
        case playerNeedCard, bankerNeedCard
        case isFirst
        case tableOnlineStatus
        case dragonNum, tigerNum
        case dragon1, tiger1
        case dragonPoint, tigerPoint
    }
}
// MARK: - BetPotDetailVo
struct BetPotDetailVo: Codable {
    let potMoney: Double?
    let potCount: Int?
    var location, potMoneyDisplay: String?
}
enum GameResult: String {
    case tableInfo = "table_info"
    case roundResult = "round_result"
    case updateResult = "update_result"
    case roundNum = "round_num"
    case addCard = "add_card"
    case card = "card"
    case betPot = "bet_pot"
    case payoff = "payoff"
    case money = "money"
    case betInfo = "bet_info"
    case userEntered = "user_enter"
    case userLeave = "user_leave"
    case reset = "reset"
    case noData = ""
}

enum TypeStatus {
    case startBet
    case stopBet
    case payout
    case none
}
