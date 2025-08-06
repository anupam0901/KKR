//
//  BetAreasModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 12/07/25.
//

import Foundation

struct BaccaratBetModel: Hashable, BetRepresentable {
    let name: String
    let playName: String
    let color: String
    let img: String
}

struct DTBetModel: Hashable, BetRepresentable {
    let name, color, playName, img: String
}

struct NiuNiuBetModel: Hashable {
    let player: String
    let betType: String
    let betSubType: String
    let playName: String
    let color: String
}

struct BetModelConstants {
   static let arrBaccaratBets: [BaccaratBetModel] = [
        .init(name: "LUCKY 6".localizable, playName: "LUCKY 6", color: "F9C23C", img: ""),
        .init(name: "SMALL TIGER".localizable, playName: "SMALL TIGER", color: "F9C23C", img: "smallTiger"),
        .init(name: "BIG TIGER".localizable, playName: "BIG TIGER", color: "F9C23C", img: "bigTiger"),
        .init(name: "CONTRAST".localizable, playName: "CONTRAST", color: "F9C23C", img: ""),
        .init(name: "P PAIR".localizable, playName: "PLAYER PAIR", color: "9EC4FF", img: ""),
        .init(name: "BEAR 8".localizable, playName: "BEAR 8", color: "9EC4FF", img: "bear"),
        .init(name: "DRAGON 7".localizable, playName: "DRAGON 7", color: "F4B3B3", img: "dragon7"),
        .init(name: "B PAIR".localizable, playName: "BANKER PAIR", color: "F4B3B3", img: ""),
        .init(name: "PLAYER".localizable, playName: "PLAYER", color: "9EC4FF", img: ""),
        .init(name: "TIE".localizable, playName: "TIE", color: "8BE18A", img: ""),
        .init(name: "BANKER".localizable, playName: "BANKER", color: "F4B3B3", img: "")
    ]
    
    static let arrDTBets = [
        DTBetModel(name: "PAIR".localizable, color: "F9C23C", playName: "PAIR", img: ""),
        DTBetModel(name: "SUITED PAIR".localizable, color: "F9C23C", playName: "FLUSH PAIR", img: ""),
        DTBetModel(name: "TIE".localizable, color: "8BE18A", playName: "TIE", img: ""),
        DTBetModel(name: "DRAGON".localizable, color: "F4B3B3", playName: "DRAGON", img: "dragon7"),
        DTBetModel(name: "TIGER".localizable, color: "9EC4FF", playName: "TIGER", img: "bigTiger")
    ]
    
    static let arrNiuNiuBets: [NiuNiuBetModel] = [
        
        .init(player: "P1", betType: "B", betSubType: "Equal", playName: "P1_B_EQUAL", color: "F4B3B3"),
        .init(player: "P1", betType: "B", betSubType: "Double", playName: "P1_B_DOUBLE", color: "F4B3B3"),
        .init(player: "P1", betType: "B", betSubType: "Super", playName: "P1_B_SUPER", color: "F4B3B3"),
        .init(player: "P1", betType: "P", betSubType: "Equal", playName: "P1_P_EQUAL", color: "4EA1E7"),
        .init(player: "P1", betType: "P", betSubType: "Double", playName: "P1_P_DOUBLE", color: "4EA1E7"),
        .init(player: "P1", betType: "P", betSubType: "Super", playName: "P1_P_SUPER", color: "4EA1E7"),
        
        .init(player: "P2", betType: "B", betSubType: "Equal", playName: "P2_B_EQUAL", color: "F4B3B3"),
        .init(player: "P2", betType: "B", betSubType: "Double", playName: "P2_B_DOUBLE", color: "F4B3B3"),
        .init(player: "P2", betType: "B", betSubType: "Super", playName: "P2_B_SUPER", color: "F4B3B3"),
        .init(player: "P2", betType: "P", betSubType: "Equal", playName: "P2_P_EQUAL", color: "4EA1E7"),
        .init(player: "P2", betType: "P", betSubType: "Double", playName: "P2_P_DOUBLE", color: "4EA1E7"),
        .init(player: "P2", betType: "P", betSubType: "Super", playName: "P2_P_SUPER", color: "4EA1E7"),
        
        .init(player: "P3", betType: "B", betSubType: "Equal", playName: "P3_B_EQUAL", color: "F4B3B3"),
        .init(player: "P3", betType: "B", betSubType: "Double", playName: "P3_B_DOUBLE", color: "F4B3B3"),
        .init(player: "P3", betType: "B", betSubType: "Super", playName: "P3_B_SUPER", color: "F4B3B3"),
        .init(player: "P3", betType: "P", betSubType: "Equal", playName: "P3_P_EQUAL", color: "4EA1E7"),
        .init(player: "P3", betType: "P", betSubType: "Double", playName: "P3_P_DOUBLE", color: "4EA1E7"),
        .init(player: "P3", betType: "P", betSubType: "Super", playName: "P3_P_SUPER", color: "4EA1E7")
    ]
}

enum GameStatus: Int {
    case shuffling = 0
    case startBetting = 1
    case opening = 2
    case settling = 4 
    case settled = -1
    var description: String {
        switch self {
        case .shuffling: return "Shuffling"
        case .startBetting: return "Start Betting"
        case .opening: return "Opening"
        case .settling: return "Settling"
        case .settled: return "Settled"
        }
    }
}

protocol BetRepresentable {
    var name: String { get }
    var playName: String { get }
}
class BetData {
    var currency: String
    var boothNum: String
    var freeStatus: Bool
    var groupNum: String
    var roundNo: String
    var arrCoinsValue: [[String: Any]]
    init(currency: String,
         boothNum: String,
         freeStatus: Bool,
         groupNum: String,
         roundNo: String,
         arrCoinsValue: [[String: Any]]) {
        self.currency = currency
        self.boothNum = boothNum
        self.freeStatus = freeStatus
        self.groupNum = groupNum
        self.roundNo = roundNo
        self.arrCoinsValue = arrCoinsValue
    }
}
