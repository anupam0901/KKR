//
//  BalanceSummaryModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 19/9/23.
//

import Foundation

struct BalanceSummaryData: Codable, Identifiable {
    var id: UUID = UUID()
    let datetime: String?
    let amount: Double?
    let amountAfter: Double?
    let typeStr: String?
}
