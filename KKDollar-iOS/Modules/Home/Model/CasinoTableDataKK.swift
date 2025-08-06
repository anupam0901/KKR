//
//  CasinoTableDataKK.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 26/06/25.
//

import Foundation

// MARK: - DataElement

struct BacOddsVo: Codable, Equatable {
    let id: Int?
    var bankerPair: Double?
    var dragon7, contrast1, gameID, tie: Double?
    var playerPair, bear8, contrast2, bigTiger: Double?
    var lucky61, bankerFree, player, contrast3: Double?
    var lucky62, smallTiger: Double?
    var banker: Double?
    var dragon, flushPair, pair, tiger: Double?

    enum CodingKeys: String, CodingKey {
        case id, bankerPair, dragon7, contrast1
        case gameID = "gameId"
        case tie, playerPair, bear8, contrast2, bigTiger
        case lucky61 = "lucky6_1"
        case bankerFree, player, contrast3
        case lucky62 = "lucky6_2"
        case smallTiger, banker
        case dragon, flushPair, pair, tiger
    }
}

// MARK: - GameTableResultVo
  struct GameTableResultVoKK: Codable {
      var bootNo, roundNo, result: String?
    enum CodingKeys: String, CodingKey {
        case bootNo, roundNo, result
    }
      init(bootNo: String? = nil, roundNo: String? = nil, result: String? = nil) {
        self.bootNo = bootNo
        self.roundNo = roundNo
        self.result = result
    }

}
  class BigRoadMapDataKK: Equatable, ObservableObject {
      var player: String?
      @Published var name: String?
      var animalIcon: String?
      var row: Int?
      var column: Int?
      var index: Int?
      var nextnode: NextNodeKK?
     @Published var tieCount = 0
      var isAnimate = false
      var isPredict = false
      var roundNum: String?
      var columnEntry: Int?
      var tableNo: String?
      var result: String?
    //  var gameId: Int?
      var gameType: GameType = .baccarat

      static func == (lhs: BigRoadMapDataKK, rhs: BigRoadMapDataKK) -> Bool {
        return lhs.player == rhs.player &&
               lhs.name == rhs.name &&
               lhs.animalIcon == rhs.animalIcon &&
               lhs.row == rhs.row &&
               lhs.column == rhs.column &&
               lhs.index == rhs.index &&
               lhs.tieCount == rhs.tieCount &&
               lhs.isAnimate == rhs.isAnimate &&
               lhs.roundNum == rhs.roundNum &&
               lhs.columnEntry == rhs.columnEntry &&
               lhs.tableNo == rhs.tableNo &&
               lhs.result == rhs.result
    }
}
extension BigRoadMapDataKK {
    var bpTitle: String {
        let name = (self.name ?? "").lowercased()
        let isDragonTiger = self.gameType == .dragonTiger
        switch true {
        case name.contains("player"):
            return isDragonTiger ? "TIGER_T".localizable : "P".localizable
        case name.contains("banker"):
            return isDragonTiger ? "DRAGON_D".localizable : "B".localizable
        case name.contains("tie"):
            return "T".localizable
        default:
            return ""
        }
    }
    var bpTitlePlayer: String {
        let name = (self.name ?? "").lowercased()
        let isDragonTiger = self.gameType == .dragonTiger
        switch true {
        case name.contains("player"):
            return isDragonTiger ? "DRAGON_D".localizable : "B".localizable
        case name.contains("banker"):
            return isDragonTiger ? "TIGER_T".localizable : "P".localizable
        case name.contains("tie"):
            return "T".localizable
        default:
            return ""
        }
    }
    var predicPlayerTitle: String {
        let isDragonTiger = self.gameType == .dragonTiger
        if isDragonTiger {
            return "NEXT_T".localizable
        } else {
            return "Next P".localizable
        }
    }
    var predicBankerTitle: String {
        let isDragonTiger = self.gameType == .dragonTiger
        if isDragonTiger {
            return "NEXT_D".localizable
        } else {
            return "Next B".localizable
        }
    }
}
  class NextNodeKK {
      var row: Int?
      var column: Int?
      var player: String?
      var index: Int?
      var previousDoubleDragonStatus = false
      var previousSingleDragonStatus = false
      var previousColumn = -1
      init() {}
}
enum GameType: Int32 {
    case baccarat = 101
    case dragonTiger = 102
}
enum ScrollTypeKK {
    case delete
    case add
}
class PredictionNode: ObservableObject {
    @Published var breadPlateNode = BigRoadMapDataKK()
    @Published var bigRoadNode = BigRoadMapDataKK()
    @Published var bigEyeNode = BigRoadMapDataKK()
    @Published var smallEyeNode = BigRoadMapDataKK()
    @Published var cockRoachNode = BigRoadMapDataKK()
    @Published var breadPlateNodeP = BigRoadMapDataKK()
    @Published var bigRoadNodeP = BigRoadMapDataKK()
    @Published var bigEyeNodeP = BigRoadMapDataKK()
    @Published var smallEyeNodeP = BigRoadMapDataKK()
    @Published var cockRoachNodeP = BigRoadMapDataKK()
    var predictType: PredictType = .non
    @Published var isAnimate: Bool  = false
}

extension BacOddsVo {
    var asDictionary: [String: Double?] {
        return [
            "banker": banker,
            "bankerFree": bankerFree,
            "player": player,
            "tie": tie,
            "bankerPair": bankerPair,
            "playerPair": playerPair,
            "lucky6_1": lucky61,
            "lucky6_2": lucky62,
            "smallTiger": smallTiger,
            "bigTiger": bigTiger,
            "dragon7": dragon7,
            "bear8": bear8,
            "contrast1": contrast1,
            "contrast2": contrast2,
            "contrast3": contrast3,
            "dragon": dragon,
            "tiger": tiger,
            "pair": pair,
            "flushPair": flushPair
        ]
    }
}
