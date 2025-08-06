//
//  RoadMapData.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 16/05/25.
//

import SwiftUI

struct GameTableListResponse: Decodable {
    let datas: [GameTableInfo]?

    enum CodingKeys: String, CodingKey {
        case datas
    }
}

struct GameTableInfo: Decodable {
    var gameTableResultVos: [RoadMapApiData]?

    enum CodingKeys: String, CodingKey {
        case gameTableResultVos
    }
}

struct RoadMapApiData: Codable, Identifiable {
    let id = UUID()
    var bootNo: String?
    var result: String?
    var roundNo: String?
    
    var icon: String = ""
    var playerType: String = ""
    
    var tieCount: Int = 0
    var dragonCount: Int = 0
    var mLastUpdatedPosition: Int = 0
    var isDragonStarted: Bool = false
    var isBlinking: Bool = false
    var jumpStep: Int = 0
    var lastValidPos: Int = 0

    enum CodingKeys: String, CodingKey {
        case bootNo
        case result
        case roundNo
    }
}

struct PositionedResult: Identifiable {
    var id = UUID()
    var icon: String
    var row: Int
    var col: Int
    // Add any additional info you need
}
