//
//  NiuRoadMap.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 11/7/25.
//

import SwiftUI

struct NiuRoadMap: View {
    var mapArrayChange: [BigRoadMapDataKK] // Server data
    @State private var mapArray: [BigRoadMapDataKK] = []

    let sizeW: CGFloat
    let sizeH: CGFloat

    private let rows = 6
    private let totalColumns = 8

    @State private var starting: Int = 0

    private var boxWidth: CGFloat {
        sizeW / CGFloat(totalColumns)
    }

    private var boxHeight: CGFloat {
        sizeH / CGFloat(rows)
    }

    var body: some View {
        let gap: CGFloat = 0
        let lookup = itemLookup

        HStack(spacing: gap) {
            ForEach(starting..<starting + totalColumns, id: \.self) { col in
                VStack(spacing: gap) {
                    ForEach(0..<rows, id: \.self) { row in
                        ZStack {
                            RoundedRectangle(cornerRadius: 1)
                                .stroke(Color.gray.opacity(0.7), lineWidth: 0.3)

                            if let item = lookup["\(row)-\(col)"] {
//                            if let item = mapArray.first(where: {$0.column == col && $0.row == row}) {
                                RoadMapCard(
                                    mapType: .bigRoad,
                                    dataItem: item,
                                    boxWidth: boxWidth,
                                    isTie: false
                                )
                            } else {
                                Color.clear
                            }
                        }
                        .frame(width: boxWidth, height: boxHeight)
                        .background(Color.white)
                    }
                }
            }
        }
        .onAppear {
            mapArray = mapArrayChange
            self.updateGridBounds(isFromSocket: true)
        }
        .onChange(of: mapArrayChange) { newArr in
            self.mapArray = newArr
            self.updateGridBounds(isFromSocket: false)
        }
    }

    // MARK: - Grid Logic

    private func updateGridBounds(isFromSocket: Bool) {
        let maxColumn = mapArray.compactMap { $0.column }.max() ?? 0

        if isFromSocket {
            let newStart = getStartColumn()
            let diff = maxColumn - starting
            if diff >= (totalColumns - 2) {
                starting = newStart
            }
        } else {
            starting = max(0, maxColumn - (totalColumns - 2))
        }
    }

    private func getStartColumn() -> Int {
        let maxColumn = mapArray.last?.column ?? 0
        return max(0, maxColumn - (totalColumns - 2))
    }

    private var itemLookup: [String: BigRoadMapDataKK] {
        Dictionary(uniqueKeysWithValues: mapArray.compactMap { item in
            guard let row = item.row, let column = item.column else { return nil }
            return ("\(row)-\(column)", item)
        })
    }
}
