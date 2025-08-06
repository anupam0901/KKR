//
//  BaccaratCockRoach.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 09/07/25.
extension BaccaratRoadMapsKK {
    // swiftlint:disable:next line_length cyclomatic_complexity large_tuple
    func drawCockRoachRoad(row: Int, column: Int, currentPattern: String, node: BigRoadMapDataKK, isForPrediction: Bool) -> (checkEntry: Bool, nextRow: Int?, nextColumn: Int?, pattern: String) {
        let valueArr = self.cockRoachEyeArr.filter({$0.row == row && $0.column == column})
        let patternValue = (node.row == 0) ? self.row0Rule(type: .coackRoach, node: node):
        self.rowNon0Rule(type: .coackRoach, node: node)
        if row == 6 {
            if currentPattern == patternValue {
                if previousColumnCR == -1 {
                    self.previousColumnCR = (isForPrediction == false) ? column + 1 : self.previousColumnCR
                }
                return (checkEntry: true, nextRow: 5, nextColumn: column + 1, pattern: patternValue)
            } else {
                if previousColumnCR != -1 {
                    let clmValue = previousColumnCR
                    previousColumnCR = (isForPrediction == false) ? -1 : previousColumnCR
                    return (checkEntry: true, nextRow: 0, nextColumn: clmValue, pattern: patternValue)
                }
                return (checkEntry: true, nextRow: 0, nextColumn: column + 1, pattern: patternValue)
            }
        } else {
            if currentPattern != patternValue && !(currentPattern.isEmpty) {
                if previousColumnCR != -1 {
                    let clmValue = previousColumnCR
                    previousColumnCR = (isForPrediction == false) ? -1 : previousColumnCR
                    return (checkEntry: true, nextRow: 0, nextColumn: clmValue, pattern: patternValue)
                }
                return (checkEntry: true, nextRow: 0, nextColumn: column + 1, pattern: patternValue)
            }
            if valueArr.count > 0 {
                if currentPattern != patternValue && !(currentPattern.isEmpty) {
                    if previousColumnCR != -1 {
                        let clmValue = previousColumnCR
                        previousColumnCR = (isForPrediction == false) ? -1 : previousColumnCR
                        return (checkEntry: true, nextRow: 0, nextColumn: clmValue, pattern: patternValue)
                    }
                    return (checkEntry: true, nextRow: 0, nextColumn: column + 1, pattern: patternValue)
                } else {
                    if previousColumnCR == -1 {
                        previousColumnCR = (isForPrediction == false) ? column + 1 : previousColumnCR
                    }
                    return (checkEntry: false, nextRow: row - 1, nextColumn: column + 1, pattern: patternValue)
                }
            }
            if previousColumnCR != -1 {
                return (checkEntry: true, nextRow: row - 1, nextColumn: column + 1, pattern: patternValue)
            }
            return (checkEntry: true, nextRow: row, nextColumn: column, pattern: patternValue)
        }
    }
}
