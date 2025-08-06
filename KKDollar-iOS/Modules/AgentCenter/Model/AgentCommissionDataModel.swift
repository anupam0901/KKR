//
//  AgentCommissionDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 19/09/23.
//

import Foundation

// MARK: - AgentCommissionDataModel
struct AgentCommissionDataModel: Codable {
    let yesterdayCommission, todayCommission, weekCommission: String
}
