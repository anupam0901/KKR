//
//  NiuMapKK.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 19/7/25.
//

extension RoadMapsKK {
    private func buildNiuRoadMap(for map: NiuNiuRoadMap, data: [GameTableResultVoKK]) -> [BigRoadMapDataKK] {
        var resultArr = [BigRoadMapDataKK]()

        for item in data {
            let (playerName, iconName, _, _) = BaccaratUtils.getIconName(result: item.result ?? "")
            if !playerName.isEmpty && playerName != "T" {
                let drawResult = map.drawBigRoadMap(
                    row: map.currentRow,
                    column: map.currentColumn,
                    player: playerName,
                    currentPlayer: map.currentPlayer ?? "",
                    isForPrediction: false
                )

                let objBB = BigRoadMapDataKK()
                objBB.player = playerName
                objBB.name = iconName
                objBB.row = drawResult.nextRow
                objBB.column = drawResult.nextColumn
                objBB.index = map.currentIndex
                objBB.gameType = self.gameType

                // Update map state
                map.currentColumn = drawResult.nextColumn ?? map.currentColumn
                map.currentPlayer = playerName

                if let nextRow = drawResult.nextRow {
                    map.currentRow = min(nextRow + 1, 6) // guard against > 6
                }

                let nextNode = NextNodeKK()
                nextNode.row = map.currentRow
                nextNode.column = map.currentColumn
                nextNode.index = map.currentIndex + 1
                nextNode.player = map.currentPlayer
                nextNode.previousColumn = map.previousColumn
                objBB.nextnode = nextNode

                resultArr.append(objBB)
                map.currentIndex += 1
            }
        }

        return resultArr
    }
    func setNiuP1Roadmap(data: [GameTableResultVoKK]) {
        self.niuP1.resetData()
        self.niuP1.bigMapArr = buildNiuRoadMap(for: self.niuP1, data: data)
    }

    func setNiuP2Roadmap(data: [GameTableResultVoKK]) {
        self.niuP2.resetData()
        self.niuP2.bigMapArr = buildNiuRoadMap(for: self.niuP2, data: data)
    }

    func setNiuP3Roadmap(data: [GameTableResultVoKK]) {
        self.niuP3.resetData()
        self.niuP3.bigMapArr = buildNiuRoadMap(for: self.niuP3, data: data)
    }
   
}
