//
//  DepositePaySwitchPageModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 30/09/23.
//

import Foundation

struct DepositePaySwitchPageModel: Codable, Equatable {
    let id: Int?
    let payerName, payerCode: String?
    let payerIcon: String?
    let merchantID: Int?
    let singleMinReceive: Double?
    let singleMaxReceive: Double?

    enum CodingKeys: String, CodingKey {
        case id, payerName, payerCode, payerIcon
        case merchantID = "merchantId"
        case singleMinReceive, singleMaxReceive
    }
}
