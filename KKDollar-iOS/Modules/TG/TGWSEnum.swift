//
//  TGWSHelper.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 31/07/25.
//

// MARK: - WebSocket Request Type Enum
enum WsRequestType: String {
    case ping = "ping"
    case placeBet = "place_bet"
    case tableList = "table_list"
    case currencyList = "currency_list"
    case login = "login"
    case userBalance = "user_balance"
    case language = "language"
    case userSignature = "user_signature"
    case getChips = "get_chips"
    case saveChips = "save_chips"
    case limitDetails = "limit_details"
    case userPreference = "user_preference"
    case savePreference = "save_preference"
    case tableGroup = "table_group"
    case exitTable = "exit_table"
    case tableBetInfo = "table_bet"
}

enum WsResponseType: String {
    case tableInfo = "table_info"
    case betPot = "bet_pot"
    case card
    case addCard = "add_card"
    case roundResult = "round_result"
    case payOff = "payoff"
    case roundNumber = "round_num"
    case tableAdded = "table_added"
    case getChips = "get_chips"
    case saveChips = "save_chips"
    case savePreference = "save_preference"
    case tableGroup = "table_group"
    case placeBet = "place_bet"
    case userMoney = "money"
    case exitTable = "exit_table"
    case tableBetInfo = "table_bet"
}
