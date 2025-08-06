//
//  BaccaratSmallEye.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 09/07/25.
//
extension BaccaratRoadMapsKK {
    // swiftlint:disable:next line_length cyclomatic_complexity large_tuple
    func drawSmallEyeRoad(row: Int, column: Int, currentPattern: String, node: BigRoadMapDataKK, isForPrediction: Bool) -> (checkEntry: Bool, nextRow: Int?, nextColumn: Int?, pattern: String) {
        let valueArr = self.smallEyeArr.filter({$0.row == row && $0.column == column})
        let patternValue = (node.row == 0) ? self.row0Rule(type: .smallEye, node: node):
        self.rowNon0Rule(type: .smallEye, node: node)
        if row == 6 {
            if currentPattern == patternValue {
                if previousColumnSE == -1 {
                    if isForPrediction == false {
                        self.previousColumnSE = column + 1
                    }
                }
                return (checkEntry: true, nextRow: 5, nextColumn: column + 1, pattern: patternValue)
            } else {
                if previousColumnSE != -1 {
                    let clmValue = previousColumnSE
                    if isForPrediction == false {
                        previousColumnSE = -1
                    }
                    return (checkEntry: true, nextRow: 0, nextColumn: clmValue, pattern: patternValue)
                }
                return (checkEntry: true, nextRow: 0, nextColumn: column + 1, pattern: patternValue)
            }
        } else {
            if currentPattern != patternValue && !(currentPattern.isEmpty) {
                if previousColumnSE != -1 {
                    let clmValue = previousColumnSE
                    if isForPrediction == false {
                        previousColumnSE = -1
                    }
                    return (checkEntry: true, nextRow: 0, nextColumn: clmValue, pattern: patternValue)
                }
                return (checkEntry: true, nextRow: 0, nextColumn: column + 1, pattern: patternValue)
            }
            if valueArr.count > 0 {
                if currentPattern != patternValue && !(currentPattern.isEmpty) {
                    if previousColumnSE != -1 {
                        let clmValue = previousColumnSE
                        previousColumnSE = (isForPrediction == false) ? -1 : previousColumnSE
                        return (checkEntry: true, nextRow: 0, nextColumn: clmValue, pattern: patternValue)
                    }
                    return (checkEntry: true, nextRow: 0, nextColumn: column + 1, pattern: patternValue)
                } else {
                    if previousColumnSE == -1 {
                        previousColumnSE = (isForPrediction == false) ? column + 1 : previousColumnSE
                    }
                    return (checkEntry: false, nextRow: row - 1, nextColumn: column + 1, pattern: patternValue)
                }
            }
            if previousColumnSE != -1 {
                return (checkEntry: true, nextRow: row - 1, nextColumn: column + 1, pattern: patternValue)
            }
            return (checkEntry: true, nextRow: row, nextColumn: column, pattern: patternValue)
        }
    }
}
