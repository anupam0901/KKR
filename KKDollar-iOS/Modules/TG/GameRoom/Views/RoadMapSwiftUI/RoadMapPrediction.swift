//
//  Untitled.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 09/07/25.
//
extension RoadMapsKK {
    func setLastPredictDataForPlayer() {
        let playerName = "P"
        let iconName = "players"
        let breadPlateIcon = "playerW"

        let objBB = createBigRoadPredictionNode(player: playerName, iconName: iconName)
        predictNode.bigRoadNodeP = objBB

        let objBP = createBreadPlatePredictionNode(player: playerName, iconName: breadPlateIcon)
        predictNode.breadPlateNodeP = objBP
        if checkEntryForBigEye(node: objBB) {
            let objBEC = mapObj.drawBigEyeRoad(row: mapObj.currentRowBE,
                                               column: mapObj.currentColumnBE,
                                               currentPattern: mapObj.currentPatternBE ?? "",
                                               node: objBB, isForPrediction: true)
            let objBE = BigRoadMapDataKK()
            objBE.player = objBEC.pattern
            objBE.name = objBEC.pattern
            objBE.row = objBEC.nextRow
            objBE.column = objBEC.nextColumn
            objBE.index = mapObj.currentIndexBE
            objBE.isAnimate = false
            objBE.gameType = self.gameType
            objBE.isPredict = true
            mapObj.bigEyeArr.append(objBE)
            predictNode.bigEyeNodeP = objBE
        }

        if checkEntryForSmallEye(node: objBB) {
            let obj = mapObj.drawSmallEyeRoad(row: mapObj.currentRowSE,
                                              column: mapObj.currentColumnSE,
                                              currentPattern: mapObj.currentPatternSE ?? "",
                                              node: objBB, isForPrediction: true)
            let objSE = BigRoadMapDataKK()
            objSE.player = obj.pattern
            objSE.name = obj.pattern
            objSE.row = obj.nextRow
            objSE.column = obj.nextColumn
            objSE.index = mapObj.currentIndexSE
            objSE.isAnimate = false
            objSE.gameType = self.gameType
            objSE.isPredict = true
            mapObj.smallEyeArr.append(objSE)
            predictNode.smallEyeNodeP = objSE
        }

        if checkEntryForCockRoach(node: objBB) {
            let obj = mapObj.drawCockRoachRoad(row: mapObj.currentRowCR,
                                               column: mapObj.currentColumnCR,
                                               currentPattern: mapObj.currentPatternCR ?? "",
                                               node: objBB, isForPrediction: true)
            let objCR = BigRoadMapDataKK()
            objCR.player = obj.pattern
            objCR.name = obj.pattern
            objCR.row = obj.nextRow
            objCR.column = obj.nextColumn
            objCR.index = mapObj.currentIndexCR
            objCR.isAnimate = false
            objCR.gameType = self.gameType
            objCR.isPredict = true
            mapObj.cockRoachEyeArr.append(objCR)
            predictNode.cockRoachNodeP = objCR
        }
        self.removeAllPredictValueFromMap()
    }

    private func createBigRoadPredictionNode(player: String, iconName: String) -> BigRoadMapDataKK {
        let obj = mapObj.drawBigRoadMap(row: mapObj.currentRow,
                                        column: mapObj.currentColumn,
                                        player: player,
                                        currentPlayer: mapObj.currentPlayer ?? "",
                                        isForPrediction: true)
        let objBB = BigRoadMapDataKK()
        objBB.player = player
        objBB.name = iconName
        objBB.row = obj.nextRow
        objBB.column = obj.nextColumn
        objBB.index = mapObj.currentIndex
        objBB.isAnimate = false
        objBB.gameType = self.gameType
        objBB.isPredict = true
        mapObj.bigMapArr.append(objBB)
        return objBB
    }
    private func createBreadPlatePredictionNode(player: String, iconName: String) -> BigRoadMapDataKK {
        let obj = mapObj.drawBreadPlat(row: mapObj.currentRowBP,
                                       column: mapObj.currentColumnBP,
                                       currentPlayer: mapObj.currentPlayer ?? "")
        let objBB = BigRoadMapDataKK()
        objBB.player = player
        objBB.name = iconName
        objBB.row = obj.nextRow
        objBB.column = obj.nextColumn
        objBB.index = mapObj.currentIndexBP
        objBB.isAnimate = false
        objBB.gameType = self.gameType
        objBB.isPredict = true
        mapObj.breadPlateArr.append(objBB)
        return objBB
    }
    func setLastPredictDataForBanker(completion: @escaping (Bool) -> Void) {
        let playerName = "B"
        let iconName = "bankers"
        let breadPlateIcon = "bankerW"
        let objBB = createBigRoadPredictionNode(player: playerName, iconName: iconName)
        predictNode.bigRoadNode = objBB

        let objBP = createBreadPlatePredictionNode(player: playerName, iconName: breadPlateIcon)
        predictNode.breadPlateNode = objBP

        if checkEntryForBigEye(node: objBB) {
            let objBEC = mapObj.drawBigEyeRoad(row: mapObj.currentRowBE,
                                               column: mapObj.currentColumnBE,
                                               currentPattern: mapObj.currentPatternBE ?? "",
                                               node: objBB, isForPrediction: true)
            let objBE = BigRoadMapDataKK()
            objBE.player = objBEC.pattern
            objBE.name = objBEC.pattern
            objBE.row = objBEC.nextRow
            objBE.column = objBEC.nextColumn
            objBE.index = mapObj.currentIndexBE
            objBE.isAnimate = false
            objBE.gameType = self.gameType
            objBE.isPredict = true
            mapObj.bigEyeArr.append(objBE)
            predictNode.bigEyeNode = objBE
        }

        if checkEntryForSmallEye(node: objBB) {
            let obj = mapObj.drawSmallEyeRoad(row: mapObj.currentRowSE,
                                              column: mapObj.currentColumnSE,
                                              currentPattern: mapObj.currentPatternSE ?? "",
                                              node: objBB, isForPrediction: true)
            let objSE = BigRoadMapDataKK()
            objSE.player = obj.pattern
            objSE.name = obj.pattern
            objSE.row = obj.nextRow
            objSE.column = obj.nextColumn
            objSE.index = mapObj.currentIndexSE
            objSE.isAnimate = false
            objSE.gameType = self.gameType
            objSE.isPredict = true
            mapObj.smallEyeArr.append(objSE)
            predictNode.smallEyeNode = objSE
        }

        if checkEntryForCockRoach(node: objBB) {
            let obj = mapObj.drawCockRoachRoad(row: mapObj.currentRowCR,
                                               column: mapObj.currentColumnCR,
                                               currentPattern: mapObj.currentPatternCR ?? "",
                                               node: objBB, isForPrediction: true)
            let objCR = BigRoadMapDataKK()
            objCR.player = obj.pattern
            objCR.name = obj.pattern
            objCR.row = obj.nextRow
            objCR.column = obj.nextColumn
            objCR.index = mapObj.currentIndexCR
            objCR.isAnimate = false
            objCR.gameType = self.gameType
            objCR.isPredict = true
            mapObj.cockRoachEyeArr.append(objCR)
            predictNode.cockRoachNode = objCR
        }

        self.removeAllPredictValueFromMap()
        completion(true)
    }
    func removeAllPredictValueFromMap() {
        mapObj.breadPlateArr.removeAll(where: {$0.isPredict == true})
        mapObj.bigMapArr.removeAll(where: {$0.isPredict == true})
        mapObj.bigEyeArr.removeAll(where: {$0.isPredict == true})
        mapObj.smallEyeArr.removeAll(where: {$0.isPredict == true})
        mapObj.cockRoachEyeArr.removeAll(where: {$0.isPredict == true})
    }
    func resetDatas() {
        // reset for BigRoad
        self.mapObj.bigMapArr.removeAll()
        self.mapObj.bigEyeArr.removeAll()
        self.mapObj.smallEyeArr.removeAll()
        self.mapObj.cockRoachEyeArr.removeAll()
        self.mapObj.breadPlateArr.removeAll()
        self.bigMapArr.removeAll()
        self.bigEyeArr.removeAll()
        self.smallEyeArr.removeAll()
        self.cockRoachEyeArr.removeAll()
        self.breadPlateArr.removeAll()
        self.predictNode = PredictionNode()
        self.predictNodeSetup()
        self.mapObj.resetData()
    }
    func resetNiuMapDatas() {
        // reset for BigRoad
        self.niuP1.resetData()
        self.niuP2.resetData()
        self.niuP3.resetData()
    }
}
