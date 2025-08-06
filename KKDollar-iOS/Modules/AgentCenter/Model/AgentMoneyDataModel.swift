//
//  GetMoneyDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 19/09/23.
//

import Foundation

// MARK: - AgentMoneyDataModel
struct AgentMoneyDataModel: Codable {
    let unfinshTurnover, money, shareProfit, washCode: String
    let drawMoney: String
}
