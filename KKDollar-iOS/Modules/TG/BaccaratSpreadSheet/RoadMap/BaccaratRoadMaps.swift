//
//  BaccaratRoadMaps.swift
//  BaccaratLiveStream
//
//  Created by Mohd Farmood on 9/7/24.
import Foundation
class BaccaratRoadMapsKK {
    var bigMapArr = [BigRoadMapDataKK]()
    var bigEyeArr = [BigRoadMapDataKK]()
    var smallEyeArr = [BigRoadMapDataKK]()
    var cockRoachEyeArr = [BigRoadMapDataKK]()
    var breadPlateArr = [BigRoadMapDataKK]()
    // Big Road map
    var previousColumn = -1
    var currentColumn = 0
    var currentRow  = 0
    var currentIndex  = 0
    var currentPlayer: String?
    var previousPlayer: String?
    var currentMaxRow: Int?
    var previousMaxRow: Int?
    var safeAreaLead = 0.0
    var safeAreaTrail = 0.0
    // ... Variable for BigEyeRoad Map
    var previousDoubleDragonStatusBE = false
    var previousSingleDragonStatusBE = false
    var previousColumnBE = -1
    var currentColumnBE = 0
    var currentRowBE  = 0
    var currentIndexBE  = 0
    var currentPatternBE: String?
    // ... Variable for SmallEyeRoad Map
    var previousDoubleDragonStatusSE = false
    var previousSingleDragonStatusSE = false
    var previousColumnSE = -1
    var currentColumnSE = 0
    var currentRowSE  = 0
    var currentIndexSE  = 0
    var currentPatternSE: String?
    // ... Variable for CockRoach Road Map
    var previousDoubleDragonStatusCR = false
    var previousSingleDragonStatusCR = false
    var previousColumnCR = -1
    var currentColumnCR = 0
    var currentRowCR  = 0
    var currentIndexCR  = 0
    var currentPatternCR: String?
    // .. Varibale for BreadPlate
    var currentColumnBP = 0
    var currentRowBP  = 0
    var currentIndexBP  = 0
    // MARK: - Draw Big Road Map
    // MARK: - Draw Big Road Map
    func resetData() {
        self.bigMapArr.removeAll()
        self.bigEyeArr.removeAll()
        self.smallEyeArr.removeAll()
        self.cockRoachEyeArr.removeAll()
        self.breadPlateArr.removeAll()
        // Big Road map
        self.previousColumn = -1
        self.currentColumn = 0
        self.currentRow  = 0
        self.currentIndex  = 0
        self.currentPlayer = nil
        self.previousPlayer = nil
        self.currentMaxRow = nil
        self.previousMaxRow = nil
        self.safeAreaLead = 0.0
        self.safeAreaTrail = 0.0
        // ... Variable for BigEyeRoad Map
        self.previousDoubleDragonStatusBE = false
        self.previousSingleDragonStatusBE = false
        self.previousColumnBE = -1
        self.currentColumnBE = 0
        self.currentRowBE  = 0
        self.currentIndexBE  = 0
        self.currentPatternBE = nil
        // ... Variable for SmallEyeRoad Map
        self.previousDoubleDragonStatusSE = false
        self.previousSingleDragonStatusSE = false
        self.previousColumnSE = -1
        self.currentColumnSE = 0
        self.currentRowSE  = 0
        self.currentIndexSE  = 0
        self.currentPatternSE = nil
        // ... Variable for CockRoach Road Map
        self.previousDoubleDragonStatusCR = false
        self.previousSingleDragonStatusCR = false
        self.previousColumnCR = -1
        self.currentColumnCR = 0
        self.currentRowCR  = 0
        self.currentIndexCR  = 0
        self.currentPatternCR = nil
        // .. Varibale for BreadPlate
        self.currentColumnBP = 0
        self.currentRowBP  = 0
        self.currentIndexBP  = 0
    }
    // MARK: - Draw Big Eye Road Map
    func row0Rule(type: RoadMapType, node: BigRoadMapDataKK) -> String {
        var patternMatchValue = ""
        var patternMismatchValue = ""
        var isPatternMatch = false
        let currentColumn = node.column ?? 0
        var traverseColumn1 = (node.column ?? 0) - 1
        var traverseColumn2 = (node.column ?? 0) - 3
        switch type {
        case .bigEye:
            patternMatchValue = "red"
            patternMismatchValue = "blue"
            traverseColumn1  = currentColumn - 1
            traverseColumn2 = currentColumn - 2
        case.smallEye:
            patternMatchValue = "redSmall"
            patternMismatchValue = "blueSmall"
            traverseColumn1  = currentColumn - 1
            traverseColumn2 = currentColumn - 3
        case .coackRoach:
            patternMatchValue = "redLine"
            patternMismatchValue = "blueLine"
            traverseColumn1  = currentColumn - 1
            traverseColumn2 = currentColumn - 4
        case .bigRoad:
            break
        case .breadPlate:
            break
        }
        var lenght1 = 0
        var lenght2 = 0
        let node1Arr = bigMapArr.filter({$0.column == traverseColumn1 && $0.row == 0})
        if node1Arr.count > 0 {
            lenght1 = self.getLengthOfColumnNode(indexD: (node1Arr[0].index ?? 0), node: node1Arr[0])
        }
        let node2Arr = bigMapArr.filter({$0.column == traverseColumn2 && $0.row == 0})
        if node2Arr.count > 0 {
            lenght2 = self.getLengthOfColumnNode(indexD: (node2Arr[0].index ?? 0), node: node2Arr[0])
        }
        if lenght1 == lenght2 {
            isPatternMatch = true
        } else {
            isPatternMatch = false
        }
        return  (isPatternMatch ? patternMatchValue : patternMismatchValue)
    }
    func rowNon0Rule(type: RoadMapType, node: BigRoadMapDataKK) -> String {
        var patternMatchValue = ""
        var patternMismatchValue = ""
        var isPatternMatch = false
        var playerArrCurrent = [BigRoadMapDataKK]()
        var playerArrPrev = [String]()
        for index in stride(from: node.index ?? 0, through: 0, by: -1) { // Travese from current index to till first found Row = 0
            let obj = self.bigMapArr[index]
            playerArrCurrent.append(obj)
            if obj.row == 0 {
                break
            }
            //  }
        }
        var traverseColumn = 0
        let currentColumn = playerArrCurrent.last?.column ?? 0
        switch type {
        case .bigEye:
            patternMatchValue = "red"
            patternMismatchValue = "blue"
            traverseColumn  = currentColumn - 1
        case .smallEye:
            patternMatchValue = "redSmall"
            patternMismatchValue = "blueSmall"
            traverseColumn  = currentColumn - 2
        case .coackRoach:
            patternMatchValue = "redLine"
            patternMismatchValue = "blueLine"
            traverseColumn  = currentColumn - 3
        case .bigRoad:
            break
        case .breadPlate:
            print("")
        }
        let preRow0Node = self.bigMapArr.first(where: {$0.row == 0 && $0.column == traverseColumn})
        var lenght = 0
        for index in stride(from: preRow0Node?.index ?? 0, through: self.bigMapArr.last?.index ?? 0, by: +1) {
            let obj = self.bigMapArr[index]
            if obj.row ?? 0 == 0 && lenght > 0 {
                break
            } else {
                playerArrPrev.append(obj.player ?? "")
            }
            lenght += 1
        }
        for index in playerArrCurrent.indices {
            let isIndexValid = playerArrPrev.indices.contains(index)
            if isIndexValid == false {
                playerArrPrev.append("")
            }
        }
        let comprisonIndex = (playerArrCurrent.count - 1)
        if comprisonIndex > 0 {
            if playerArrPrev[comprisonIndex] == playerArrPrev[comprisonIndex - 1] {
                isPatternMatch = true
            } else {
                isPatternMatch = false
            }
        }
        return  (isPatternMatch ? patternMatchValue : patternMismatchValue)
    }
    private func getLengthOfColumnNode(indexD: Int, node: BigRoadMapDataKK? = nil) -> Int {
        var lenght = 0
        for index in stride(from: indexD, through: self.bigMapArr.last?.index ?? 0, by: +1) {
            let obj = self.bigMapArr[index]
            if obj.row == 0 && lenght != 0 {
                break
            } else {
                lenght += 1
            }
        }
        return lenght
    }
    func checkPrevDataData(checkEntry: Bool,
                           nextRow: Int,
                           nextColumn: Int,
                           isForPrediction: Bool) -> RoadMapResult {
        let clmValue = previousColumn
        if !isForPrediction {
            previousColumn = -1
        }

        for index in stride(from: clmValue - 1, through: 0, by: -1) {
            let value = bigMapArr.filter { $0.row == 0 && $0.column == index }
            if !value.isEmpty {
                return RoadMapResult(checkEntry: false, nextRow: 0, nextColumn: index + 1)
            }
        }

        return RoadMapResult(checkEntry: false, nextRow: 0, nextColumn: clmValue)
    }

}
