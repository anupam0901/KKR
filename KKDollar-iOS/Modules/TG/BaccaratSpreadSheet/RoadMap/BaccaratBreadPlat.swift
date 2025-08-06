//
//  BaccaratBreadP.swift
//  KKDollar-iOS
//  Created by Mohd Farmood on 09/07/25.
extension BaccaratRoadMapsKK {
    func drawBreadPlat(row: Int,
                       column: Int,
                       currentPlayer: String) -> RoadMapResult {
        if row == 6 {
            return RoadMapResult(checkEntry: true, nextRow: 0, nextColumn: column + 1)
        } else {
            return RoadMapResult(checkEntry: true, nextRow: row, nextColumn: column)
        }
    }
}

struct RoadMapResult {
    let checkEntry: Bool
    let nextRow: Int?
    let nextColumn: Int?
}
