//
//  TRTCModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 27/06/25.
//

import Foundation

struct GameTableTRTCSDKDataKK: Codable {
    let userSig: String?
    let sdkAppId: UInt32?
}

struct VideoResolution: Codable {
    let roomName: String?
    let liveURL: String?
    let tableID: Int?
    let resolution: String?
    
    enum CodingKeys: String, CodingKey {
        case roomName
        case liveURL = "liveUrl"
        case tableID = "tableId"
        case resolution
    }
}
