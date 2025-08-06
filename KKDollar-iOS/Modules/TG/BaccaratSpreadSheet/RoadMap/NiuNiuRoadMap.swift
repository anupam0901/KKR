//
//  NiuNiuRoadMap.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 11/7/25.
//
class NiuNiuRoadMap {
   @Published var bigMapArr = [BigRoadMapDataKK]()
    var previousColumn = -1
    var currentColumn = 0
    var currentRow  = 0
    var currentIndex  = 0
    var currentPlayer: String?
    var previousPlayer: String?
    var currentMaxRow: Int?
    var previousMaxRow: Int?
    func drawBigRoadMap(row: Int,
                        column: Int,
                        player: String,
                        currentPlayer: String,
                        isForPrediction: Bool) -> RoadMapResult {
        if row < 6 {
            return handleRowLessThanSix(row: row, column: column, player: player, currentPlayer: currentPlayer, isForPrediction: isForPrediction)
        } else {
            return handleRowSixOrMore(row: row, column: column, player: player, currentPlayer: currentPlayer, isForPrediction: isForPrediction)
        }
    }

    private func handleTieCase(row: Int,
                               column: Int,
                               player: String,
                               currentPlayer: String,
                               isForPrediction: Bool) -> RoadMapResult {
        for index in stride(from: currentIndex - 1, through: 0, by: -1) {
            let obj = bigMapArr[index]
            if obj.player != nil && obj.player != "T" && obj.player != player {
                if previousColumn != -1 {
                    return checkPrevDataData(checkEntry: false, nextRow: 0, nextColumn: previousColumn, isForPrediction: isForPrediction)
                }
                return RoadMapResult(checkEntry: false, nextRow: 0, nextColumn: column + 1)
            }
            if obj.row == 0 {
                break
            }
        }
        return RoadMapResult(checkEntry: false, nextRow: 0, nextColumn: column + 1)
    }

    private func handleRowLessThanSix(row: Int,
                                      column: Int,
                                      player: String,
                                      currentPlayer: String,
                                      isForPrediction: Bool) -> RoadMapResult {
        let valueArr = bigMapArr.filter { $0.row == row && $0.column == column }
        if valueArr.count > 0 {
            if currentPlayer != player {
                if previousColumn != -1 {
                    return checkPrevDataData(checkEntry: false, nextRow: 0, nextColumn: previousColumn, isForPrediction: isForPrediction)
                } else {
                    return RoadMapResult(checkEntry: false, nextRow: 0, nextColumn: column + 1)
                }
            } else {
                if previousColumn == -1 && (row - 1) != 0 && !isForPrediction {
                    previousColumn = column + 1
                }
                return RoadMapResult(checkEntry: false, nextRow: row - 1, nextColumn: column + 1)
            }
        } else {
            if currentPlayer != player && !currentPlayer.isEmpty {
                if previousColumn != -1 {
                    return checkPrevDataData(checkEntry: false, nextRow: 0, nextColumn: previousColumn, isForPrediction: isForPrediction)
                } else {
                    return RoadMapResult(checkEntry: true, nextRow: 0, nextColumn: column + 1)
                }
            } else {
                if previousColumn != -1 {
                    return RoadMapResult(checkEntry: true, nextRow: row - 1, nextColumn: column + 1)
                }
                return RoadMapResult(checkEntry: true, nextRow: row, nextColumn: column)
            }
        }
    }

    private func handleRowSixOrMore(row: Int,
                                    column: Int,
                                    player: String,
                                    currentPlayer: String,
                                    isForPrediction: Bool) -> RoadMapResult {
        if currentPlayer != player {
            if previousColumn != -1 {
                return checkPrevDataData(checkEntry: false, nextRow: 0, nextColumn: previousColumn, isForPrediction: isForPrediction)
            } else {
                return RoadMapResult(checkEntry: false, nextRow: 0, nextColumn: column + 1)
            }
        } else {
            if previousColumn == -1 && (row - 1) != 0 && !isForPrediction {
                previousColumn = column + 1
            }
            return RoadMapResult(checkEntry: false, nextRow: 5, nextColumn: column + 1)
        }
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
    func resetData() {
        self.bigMapArr = [BigRoadMapDataKK]()
        // Big Road map
        self.previousColumn = -1
        self.currentColumn = 0
        self.currentRow  = 0
        self.currentIndex  = 0
        self.currentPlayer = nil
        self.previousPlayer = nil
        self.currentMaxRow = nil
        self.previousMaxRow = nil
    }
}
