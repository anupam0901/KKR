//
//  RoadMapKK.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 26/06/25.
//

import Foundation
class RoadMapsKK: ObservableObject {
    var gameId: Int?
    var gameType: GameType = .baccarat
    let mapObj = BaccaratRoadMapsKK()
    @Published var gameTableInfoStatisticsVo: PBTableStatistics?
    @Published var statisticsResult = StatisticsResult()
    @Published var bigMapArr: [BigRoadMapDataKK] = []
    @Published var bigEyeArr: [BigRoadMapDataKK] = []
    @Published var smallEyeArr: [BigRoadMapDataKK] = []
    @Published var cockRoachEyeArr: [BigRoadMapDataKK] = []
    @Published var breadPlateArr: [BigRoadMapDataKK] = []
    @Published var predictNode: PredictionNode = PredictionNode()
    
  //   Niu Map Variables
    let niuP1 = NiuNiuRoadMap()
    let niuP2 = NiuNiuRoadMap()
    let niuP3 = NiuNiuRoadMap()
    
    init () {
    }
}
extension RoadMapsKK {
    func callBigEyeRoadMap(node: BigRoadMapDataKK, isForPrediction: Bool) {
        if checkEntryForBigEye(node: node) == true {
            let obj = mapObj.drawBigEyeRoad(row: mapObj.currentRowBE,
                                            column: mapObj.currentColumnBE,
                                            currentPattern: mapObj.currentPatternBE ?? "",
                                            node: node,
                                            isForPrediction: isForPrediction)
            let objBB = BigRoadMapDataKK()
            objBB.player =  obj.pattern
            objBB.name =   obj.pattern
            objBB.row =  obj.nextRow
            objBB.column =  obj.nextColumn
            objBB.index =  mapObj.currentIndexBE
            mapObj.currentColumnBE = obj.nextColumn ?? mapObj.currentColumnBE
            mapObj.currentPatternBE = obj.pattern
            if obj.nextRow != nil && obj.nextRow! < 5 {
                mapObj.currentRowBE = obj.nextRow! + 1
            } else if obj.nextRow != nil && obj.nextRow! == 5 {
                mapObj.currentRowBE = obj.nextRow! + 1
            } else {
            }
            // ..... create next node
            let objNextNode = NextNodeKK()
            objNextNode.row = mapObj.currentRowBE
            objNextNode.column = mapObj.currentColumnBE
            objNextNode.index = mapObj.currentIndexBE + 1
            objNextNode.player = mapObj.currentPatternBE
            objNextNode.previousSingleDragonStatus = mapObj.previousSingleDragonStatusBE
            objNextNode.previousDoubleDragonStatus = mapObj.previousDoubleDragonStatusBE
            objNextNode.previousColumn = mapObj.previousColumnBE
            objBB.nextnode = objNextNode
            objBB.roundNum = node.roundNum
            objBB.gameType = self.gameType
            mapObj.bigEyeArr.append(objBB)
            mapObj.currentIndexBE += 1
        }
    }
    func callSmallEyeRoadMap(node: BigRoadMapDataKK, isForPrediction: Bool) {
        if checkEntryForSmallEye(node: node) == true {
            let obj = mapObj.drawSmallEyeRoad(row: mapObj.currentRowSE,
                                              column: mapObj.currentColumnSE,
                                              currentPattern: mapObj.currentPatternSE ?? "",
                                              node: node,
                                              isForPrediction: isForPrediction)
            let objBB = BigRoadMapDataKK()
            objBB.player =  obj.pattern
            objBB.name =   obj.pattern
            objBB.row =  obj.nextRow
            objBB.column =  obj.nextColumn
            objBB.index =  mapObj.currentIndexSE
            mapObj.currentColumnSE = obj.nextColumn ?? mapObj.currentColumnSE
            mapObj.currentPatternSE = obj.pattern
            if obj.nextRow != nil && obj.nextRow! < 5 {
                mapObj.currentRowSE = obj.nextRow! + 1
            } else if obj.nextRow != nil && obj.nextRow! == 5 {
                mapObj.currentRowSE = obj.nextRow! + 1
            } else {
            }
            // ..... create next node
            let objNextNode = NextNodeKK()
            objNextNode.row = mapObj.currentRowSE
            objNextNode.column = mapObj.currentColumnSE
            objNextNode.index = mapObj.currentIndexSE + 1
            objNextNode.player = mapObj.currentPatternSE
            objNextNode.previousSingleDragonStatus = mapObj.previousSingleDragonStatusSE
            objNextNode.previousDoubleDragonStatus = mapObj.previousDoubleDragonStatusSE
            objNextNode.previousColumn = mapObj.previousColumnSE
            objBB.nextnode = objNextNode
            objBB.roundNum = node.roundNum
            objBB.gameType = self.gameType
            // ...........
            mapObj.smallEyeArr.append(objBB)
            mapObj.currentIndexSE += 1
        }
    }
    func callCockRoachRoadMap(node: BigRoadMapDataKK, isForPrediction: Bool) {
        if checkEntryForCockRoach(node: node) == true {
            let obj = mapObj.drawCockRoachRoad(row: mapObj.currentRowCR,
                                               column: mapObj.currentColumnCR,
                                               currentPattern: mapObj.currentPatternCR ?? "",
                                               node: node,
                                               isForPrediction: isForPrediction)
            let objBB = BigRoadMapDataKK()
            objBB.player =  obj.pattern
            objBB.name =   obj.pattern
            objBB.row =  obj.nextRow
            objBB.column =  obj.nextColumn
            objBB.index =  mapObj.currentIndexCR
            mapObj.currentColumnCR = obj.nextColumn ?? mapObj.currentColumnCR
            mapObj.currentPatternCR = obj.pattern
            if obj.nextRow != nil && obj.nextRow! < 5 {
                mapObj.currentRowCR = obj.nextRow! + 1
            } else if obj.nextRow != nil && obj.nextRow! == 5 {
                mapObj.currentRowCR = obj.nextRow! + 1
            } else {
            }
            // ..... create next node
            let objNextNode = NextNodeKK()
            objNextNode.row = mapObj.currentRowCR
            objNextNode.column = mapObj.currentColumnCR
            objNextNode.index = mapObj.currentIndexCR + 1
            objNextNode.player = mapObj.currentPatternCR
            objNextNode.previousSingleDragonStatus = mapObj.previousSingleDragonStatusCR
            objNextNode.previousDoubleDragonStatus = mapObj.previousDoubleDragonStatusCR
            objNextNode.previousColumn = mapObj.previousColumnCR
            objBB.nextnode = objNextNode
            objBB.roundNum = node.roundNum
            objBB.gameType = self.gameType
            mapObj.cockRoachEyeArr.append(objBB)
            mapObj.currentIndexCR += 1
        }
    }
    func roadMapGameRoomSetup(data: [PBHistoryItem]) {
        self.predictNodeSetup()
        for item in data where !item.result.isEmpty {
            let (playerName, iconName, breadPlateIcon, animalIcon) = BaccaratUtils.getIconName(result: item.result)
            if !playerName.isEmpty {
                if !playerName.isEmpty && playerName != "T" {
                    let obj = self.mapObj.drawBigRoadMap(row: self.mapObj.currentRow,
                                                         column: self.mapObj.currentColumn,
                                                         player: playerName,
                                                         currentPlayer: self.mapObj.currentPlayer ?? "",
                                                         isForPrediction: false)
                    let objBB = BigRoadMapDataKK()
                    objBB.player =  playerName
                    objBB.name = iconName
                    objBB.row =  obj.nextRow
                    objBB.column =  obj.nextColumn
                    objBB.index =  self.mapObj.currentIndex
                    objBB.gameType = self.gameType
                    objBB.roundNum = item.roundNo
                    // ...
                    self.mapObj.currentColumn = obj.nextColumn ?? self.mapObj.currentColumn
                    self.mapObj.currentPlayer = playerName
                    if obj.nextRow != nil && obj.nextRow! < 5 {
                        self.mapObj.currentRow = obj.nextRow! + 1
                    } else if obj.nextRow != nil && obj.nextRow! == 5 {
                        self.mapObj.currentRow = obj.nextRow! + 1
                    } else {
                    }
                    // ..... create next node
                    let objNextNode = NextNodeKK()
                    objNextNode.row = self.mapObj.currentRow
                    objNextNode.column = self.mapObj.currentColumn
                    objNextNode.index = self.mapObj.currentIndex + 1
                    objNextNode.player = self.mapObj.currentPlayer
                    objNextNode.previousColumn = self.mapObj.previousColumn
                    objBB.nextnode = objNextNode
                    
                    // ...........
                    self.mapObj.bigMapArr.append(objBB)
                    self.mapObj.currentIndex += 1
                    // ...
                        self.callBreadPlatMap(breadPlateIcon: breadPlateIcon, isForPrediction: false, item: item, animalIcon: animalIcon)
                        self.callBigEyeRoadMap(node: objBB, isForPrediction: false)
                        self.callSmallEyeRoadMap(node: objBB, isForPrediction: false)
                        self.callCockRoachRoadMap(node: objBB, isForPrediction: false)
                    // self.mapObj.tieOn = false
                } else {
                    if self.mapObj.bigMapArr.count == 0 {
                        self.callBreadPlatMap(breadPlateIcon: breadPlateIcon,
                                              isForPrediction: false, item: item, animalIcon: animalIcon)
                    } else {
                        if !((self.mapObj.bigMapArr.last?.name ?? "").contains("T")) {
                            self.mapObj.bigMapArr.last?.name = (self.mapObj.bigMapArr.last?.name ?? "") + "T"
                        }
                        self.mapObj.bigMapArr.last?.tieCount = (self.mapObj.bigMapArr.last?.tieCount  ?? 0) + 1
                        // ...
                            self.callBreadPlatMap(breadPlateIcon: breadPlateIcon,
                                                  isForPrediction: false, item: item, animalIcon: animalIcon)
                    }
                }
            }
        }
        DispatchQueue.main.async {
            self.breadPlateArr = self.mapObj.breadPlateArr
            self.bigMapArr = self.mapObj.bigMapArr
            self.bigEyeArr = self.mapObj.bigEyeArr
            self.smallEyeArr = self.mapObj.smallEyeArr
            self.cockRoachEyeArr = self.mapObj.cockRoachEyeArr
            self.setLastPredictDataForBanker { _ in
                                    self.setLastPredictDataForPlayer()
            }
        }
      //  self.mapObj.bigMapArr = self.mapObj.bigMapArr
    }
    func predictNodeSetup() {
        self.predictNode.breadPlateNode.gameType = self.gameType
        self.predictNode.bigRoadNode.gameType = self.gameType
        self.predictNode.bigEyeNode.gameType = self.gameType
        self.predictNode.smallEyeNode.gameType = self.gameType
        self.predictNode.cockRoachNode.gameType = self.gameType
        
        self.predictNode.breadPlateNodeP.gameType = self.gameType
        self.predictNode.bigRoadNodeP.gameType = self.gameType
        self.predictNode.bigEyeNodeP.gameType = self.gameType
        self.predictNode.smallEyeNodeP.gameType = self.gameType
        self.predictNode.cockRoachNodeP.gameType = self.gameType
    }
    func callBreadPlatMap(breadPlateIcon: String, isForPrediction: Bool, item: PBHistoryItem, animalIcon: String) {
        let obj = mapObj.drawBreadPlat(row: mapObj.currentRowBP,
                                       column: mapObj.currentColumnBP,
                                       currentPlayer: mapObj.currentPlayer ?? "")
        let objBB = BigRoadMapDataKK()
        objBB.name = breadPlateIcon
        objBB.row =  obj.nextRow
        objBB.column =  obj.nextColumn
        objBB.index =  mapObj.currentIndexBP
        objBB.roundNum = item.roundNo
        objBB.gameType = self.gameType
        mapObj.breadPlateArr.append(objBB)
        if isForPrediction == false {
            if !animalIcon.isEmpty {
                objBB.animalIcon = animalIcon
            }
            mapObj.currentRowBP = obj.nextRow! + 1
            mapObj.currentColumnBP = obj.nextColumn!
            mapObj.currentIndexBP += 1
        }
    }
    func checkEntryForBigEye(node: BigRoadMapDataKK) -> Bool {
        let objArrB2 = mapObj.bigMapArr.filter({$0.column == bigEyeStartColumn && $0.row == 1})
        let objArrC1 = mapObj.bigMapArr.filter({$0.column == c2 && $0.row == 0})
        if node.column ?? 0 == bigEyeStartColumn && node.row ?? 0 == 1 {
            return true
        } else if node.column ?? 0 == c2 && node.row ?? 0 == 0 {
            return true
        } else if node.column ?? 0 == bigEyeStartColumn && node.row ?? 0 > 0 && objArrB2.count > 0 {
            return true
        } else if node.column ?? 0 > bigEyeStartColumn  && objArrB2.count > 0 {
            return true
        } else if objArrB2.count == 0 && objArrC1.count > 0 {
            return true
        } else {
            return false
        }
    }
}
