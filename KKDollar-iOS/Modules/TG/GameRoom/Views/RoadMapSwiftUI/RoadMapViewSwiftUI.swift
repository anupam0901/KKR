//
//  RoadMapView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 16/05/25.
//

import SwiftUI
struct BaccaratRoadmapView1: View {
    var bigMapArr: [BigRoadMapDataKK]
    let size: CGSize
    var tableNo: String
    var isLiveMode: Bool
    var isBigRoadMode: Bool
    var showSevenCol: Bool
    @State private var mapArray: [BigRoadMapDataKK] = []
    private let totalColumns = 16
    private let sevenColumns = 7
    private let rows = 6
    @State private var lastIconName: String = ""
    @State var starting: Int = 0
    @State private var columns: Int = 0
    @Binding var isBigroad: Bool
    // Width-based sizing to ensure 16 columns
    private var iconSize: CGFloat {
        size.width - 4 / CGFloat(totalColumns)
    }
    
    private var spacing: CGFloat {
        let totalIconHeight = iconSize * CGFloat(rows)
        let remainingHeight = size.height - totalIconHeight
        return max(0, remainingHeight / CGFloat(rows - 1))
    }
    
    private var imageSize: CGFloat {
        isLiveMode ? iconSize : iconSize * 0.85
    }
    
    var body: some View {
        let columns = showSevenCol  ? sevenColumns : totalColumns
        let gap: CGFloat = isLiveMode ? 2 : 0
        let totalGapWidth = CGFloat(columns) * gap
        let iconSize = (size.width - totalGapWidth) / CGFloat(columns)
        let final = isBigroad ? (UIScreen.screenWidth - 42 - totalGapWidth) / CGFloat(columns) : iconSize
        let totalGapHeight = CGFloat(rows - 1) * gap
        let verticalIconSize = (size.height - totalGapHeight) / CGFloat(rows)
        
        let finalIconSize = min(final, verticalIconSize)
        let iconPadding: CGFloat = isLiveMode ? 0 : finalIconSize * 0.09  // shrink icon a bit in non-live

            HStack(spacing: gap) {
            ForEach(starting..<starting + columns, id: \.self) { col in
                VStack(spacing: gap) {
                    ForEach(0..<rows, id: \.self) { row in
                        ZStack {
                            if !isLiveMode {
                                RoundedRectangle(cornerRadius: 1)
                                    .stroke(isBigRoadMode ? .bigRoadModeBorder : Color.gray.opacity(0.5), lineWidth: isBigRoadMode ? 1 : 0.4)
                            }
                            
                            if let item = mapArray.first(where: {$0.column == col && $0.row == row}) {
                                let isTie = (item.name ?? "").contains("T") && item.tieCount > 1
                                let imageName = isTie ? (item.name ?? "").replacingOccurrences(of: "T", with: "") : (item.name ?? "")
                                
                                Image(imageName)
                                    .resizable()
                                    .scaledToFit()
                                    .padding(iconPadding)
                                if isTie {
                                    CustomText("\(item.tieCount)", textColor: Color(hex: "018700"), font: .interBold(size: finalIconSize * 0.6))
                                }
                            } else {
                                if isLiveMode {
                                    Circle()
                                        .fill(Color.gray.opacity(0.5))
                                        .frame(width: 2, height: 2)
                                } else {
                                    Color.clear
                                }
                            }
                        }
                        .frame(width: finalIconSize, height: finalIconSize)
                        .background(.clear)
                    }
                }
            }
        }.background(isLiveMode ? Color.clear : (isBigRoadMode ? .bigRoadMapBg : Color.white.opacity(0.7)))
        .frame(height: size.height)
        .onAppear {
            self.mapArray = bigMapArr
                updateGridBounds(isFromSocket: false)
        }
        .onChange(of: bigMapArr) { newVal in
            if newVal.count == 1 {
                self.starting = 0
                self.columns = 0
            }
            self.mapArray = newVal
            self.lastIconName = newVal.last?.name ?? ""
            updateGridBounds(isFromSocket: true)
        }
    }
    private func updateGridBounds(isFromSocket: Bool) {
        let totalCol = showSevenCol ? sevenColumns : totalColumns
        if isFromSocket == true {
            let startingI = self.getStartColumn()
            let maxColumn: Int = mapArray.compactMap { $0.column }.max() ?? 0
            let diff = maxColumn - starting
            if diff >= (totalCol - 2) {
                    starting = startingI
            }
        } else {
            let maxColumn = mapArray.compactMap { $0.column }.max() ?? 0
            
            if maxColumn < (totalCol - 1) {
                starting = 0
            } else {
                starting = maxColumn - (totalCol - 2)
            }
            columns = starting + totalCol
        }
    }
    func getStartColumn() -> Int {
        let maxColumn = mapArray.last?.column ?? 0
        let totalCol = showSevenCol ? sevenColumns : totalColumns
        var starting = 0
        if maxColumn < (totalCol - 1) {
            starting = 0
        } else {
            starting = maxColumn - (totalCol - 2)
        }
        return starting
    }
    
    private var itemLookup: [String: BigRoadMapDataKK] {
        Dictionary(uniqueKeysWithValues: mapArray.compactMap { item in
            guard let row = item.row, let column = item.column else { return nil }
            return ("\(row)-\(column)", item)
        })
    }
}
