//
//  BaccaratBigRoadmapView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 05/06/25.
//
import SwiftUI

struct BaccaratBigRoadmapView: View {
    var bigMapArr: [BigRoadMapDataKK]
    let sizeW: CGFloat
    let sizeH: CGFloat
    var tableno: String
    @State private var mapArray: [BigRoadMapDataKK] = []
    private let totalColumns = 16
    private let rows = 6
    @State private var lastIconName: String = ""
    @State var starting: Int = 0
    @State private var columns: Int = 0
    @State var tableNo: String
    private var iconSize: CGFloat {
        sizeW - 4 / CGFloat(totalColumns)
    }
    
    private var spacing: CGFloat {
        let totalIconHeight = iconSize * CGFloat(rows)
        let remainingHeight = sizeH - totalIconHeight
        return max(0, remainingHeight / CGFloat(rows - 1))
    }
    
    private var imageSize: CGFloat {
         iconSize * 0.85
    }
    
    var body: some View {
        let columns =  totalColumns
        let gap: CGFloat = 0
//        let iconSize = (sizeW) / CGFloat(columns)
        let final = (UIScreen.screenWidth - 42 ) / CGFloat(columns)
        let verticalIconSize = (sizeH) / CGFloat(rows)
        
        let finalIconSize = min(final, verticalIconSize)
        let iconPadding: CGFloat = finalIconSize * 0.09
            HStack(spacing: gap) {
            ForEach(starting..<starting + columns, id: \.self) { col in
                VStack(spacing: gap) {
                    ForEach(0..<rows, id: \.self) { row in
                        ZStack {
                                RoundedRectangle(cornerRadius: 1)
                                .stroke(.gray.opacity(0.4), lineWidth: 0.3 )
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
                                    Color.clear
                            }
                        }
                        .frame(width: finalIconSize, height: finalIconSize)
                        .background(.clear)
                    }
                }
            }
        }.background(.bigRoadMapBg)
        .frame(height: sizeH)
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
        let totalCol = totalColumns
        if isFromSocket == true {
            let startingI = self.getStartColumn()
//            let count: Int = mapArray.count
            let maxColumn: Int = mapArray.compactMap { $0.column }.max() ?? 0
            let diff = maxColumn - starting
            if diff >= (totalCol - 2) {
                    starting = startingI
            }
        } else {
            let maxColumn = mapArray.compactMap { $0.column }.max() ?? 0
            
            // Always show last 15 columns + 1 empty (i.e., 16 total)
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
        let totalCol = totalColumns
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
