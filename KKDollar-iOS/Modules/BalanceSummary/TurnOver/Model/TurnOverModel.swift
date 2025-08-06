//
//  TurnOverModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 18/9/23.
//

import Foundation

struct TurnOverModel: Codable {
    let id: UUID = UUID()
    let orderMoney: Double?
    let codeNum: Double?
    let codeNums: Double?
    let codeTimes: Double?
    let remitType: String?
    let date: String?
    
    enum CodingKeys: String, CodingKey {
        
        case orderMoney
        case codeNum
        case codeNums
        case codeTimes
        case remitType
        case date
    }

}
