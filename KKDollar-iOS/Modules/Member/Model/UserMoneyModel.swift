//
//  userMoney.swift
//  KKDollar-iOS
//
//  Created by lyborey on 13/9/23.
//

import Foundation

struct UserMoneyData: Codable {
    let money, drawMoney, unfinshTurnover, washCode: String?
    let shareProfit: String?
}
struct TGCurrencyDatas: Codable {
    var balance: Double?
    let symbol: String?
}
