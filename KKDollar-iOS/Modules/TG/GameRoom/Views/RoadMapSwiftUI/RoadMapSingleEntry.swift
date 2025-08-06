//
//  RoadMapSingleEntry.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 09/07/25.
//
extension RoadMapsKK {
    func generateSingleEntryRoadMap(item: PBHistoryItem) {
        let (playerName, iconName, breadPlateIcon, animalIcon) = BaccaratUtils.getIconName(result: item.result)
        if !playerName.isEmpty && playerName != "T" {
            let obj = mapObj.drawBigRoadMap(row: mapObj.currentRow,
                                            column: mapObj.currentColumn,
                                            player: playerName,
                                            currentPlayer: mapObj.currentPlayer ?? "",
                                            isForPrediction: false)
            let objBB = BigRoadMapDataKK()
            objBB.player =  playerName
            objBB.name = iconName
            objBB.row =  obj.nextRow
            objBB.column =  obj.nextColumn
            objBB.index =  mapObj.currentIndex
            objBB.gameType = self.gameType
            objBB.roundNum = item.roundNo
            mapObj.currentColumn = obj.nextColumn ?? mapObj.currentColumn
            mapObj.currentPlayer = playerName
            if obj.nextRow != nil && obj.nextRow! < 5 {
                mapObj.currentRow = obj.nextRow! + 1
            } else if obj.nextRow != nil && obj.nextRow! == 5 {
                mapObj.currentRow = obj.nextRow! + 1
            } else {
                
            }
            // create next node
            let objNextNode = NextNodeKK()
            objNextNode.row = mapObj.currentRow
            objNextNode.column = mapObj.currentColumn
            objNextNode.index = mapObj.currentIndex + 1
            objNextNode.player = mapObj.currentPlayer
            objNextNode.previousColumn = mapObj.previousColumn
            objBB.nextnode = objNextNode
            mapObj.bigMapArr.append(objBB) // objBB
            mapObj.currentIndex += 1
            // ...
                self.callBreadPlatMap(breadPlateIcon: breadPlateIcon, isForPrediction: false, item: item, animalIcon: animalIcon)
                self.callBigEyeRoadMap(node: objBB, isForPrediction: false)
                self.callSmallEyeRoadMap(node: objBB, isForPrediction: false)
                self.callCockRoachRoadMap(node: objBB, isForPrediction: false)
            // ...
        } else {
            if self.mapObj.bigMapArr.count == 0 {
                self.callBreadPlatMap(breadPlateIcon: breadPlateIcon,
                                      isForPrediction: false, item: item, animalIcon: animalIcon)
            } else {
                if !((self.mapObj.bigMapArr.last?.name ?? "").contains("T")) {
                    self.mapObj.bigMapArr.last?.name = (self.mapObj.bigMapArr.last?.name ?? "") + "T"
                }
                self.mapObj.bigMapArr.last?.tieCount = (self.mapObj.bigMapArr.last?.tieCount  ?? 0) + 1
                    self.callBreadPlatMap(breadPlateIcon: breadPlateIcon,
                                          isForPrediction: false, item: item, animalIcon: animalIcon)
            }
            DispatchQueue.main.async {
                self.bigMapArr = self.mapObj.bigMapArr
                self.breadPlateArr = self.mapObj.breadPlateArr
               // self.tieCount += 1
            }
        }
        DispatchQueue.main.async {
            if let lastMap = self.mapObj.breadPlateArr.last, !self.breadPlateArr.contains(where: {$0.roundNum == lastMap.roundNum}) {
                self.breadPlateArr.append(lastMap)
            }
            if let lastMap = self.mapObj.bigMapArr.last, !self.bigMapArr.contains(where: {$0.roundNum == lastMap.roundNum}) {
                self.bigMapArr.append(lastMap)
            }
            if let lastMap = self.mapObj.bigEyeArr.last, !self.bigEyeArr.contains(where: {$0.roundNum == lastMap.roundNum}) {
                self.bigEyeArr.append(lastMap)
            }
            if let lastMap = self.mapObj.smallEyeArr.last, !self.smallEyeArr.contains(where: {$0.roundNum == lastMap.roundNum}) {
                self.smallEyeArr.append(lastMap)
            }
            if let lastMap = self.mapObj.cockRoachEyeArr.last, !self.cockRoachEyeArr.contains(where: {$0.roundNum == lastMap.roundNum}) {
                self.cockRoachEyeArr.append(lastMap)
            }
            self.setLastPredictDataForBanker { _ in
                                    self.setLastPredictDataForPlayer()
            }
        }
    }
    func checkEntryForSmallEye(node: BigRoadMapDataKK) -> Bool {
        let objArrC2 = mapObj.bigMapArr.filter({$0.column == c2 && $0.row == 1})
        let objArrD1 = mapObj.bigMapArr.filter({$0.column == d1 && $0.row == 0})
        if node.column ?? 0 == c2 && node.row ?? 0 == 1 {
            return true
        } else if node.column ?? 0 == d1 && node.row ?? 0 == 0 {
            return true
        } else if node.column ?? 0 == c2 && node.row ?? 0 > 0 && objArrC2.count > 0 {
            return true
        } else if node.column ?? 0 > c2  && objArrC2.count > 0 {
            return true
        } else if objArrC2.count == 0 && objArrD1.count > 0 {
            return true
        } else {
            return false
        }
    }
    func checkEntryForCockRoach(node: BigRoadMapDataKK) -> Bool {
        let objArrE2 = mapObj.bigMapArr.filter({$0.column == d1 && $0.row == 1})
        let objArrF1 = mapObj.bigMapArr.filter({$0.column == e2 && $0.row == 0})
        if node.column ?? 0 == d1 && node.row ?? 0 == 1 {
            return true
        } else if node.column ?? 0 == e2 && node.row ?? 0 == 0 {
            return true
        } else if node.column ?? 0 == d1 && node.row ?? 0 > 0 && objArrE2.count > 0 {
            return true
        } else if node.column ?? 0 > d1 && objArrE2.count > 0 {
            return true
        } else if objArrE2.count == 0 && objArrF1.count > 0 {
            return true
        } else {
            return false
        }
    }
}
