//
//  BreadPlateMap.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 05/07/25.
//

import SwiftUI
import Kingfisher

struct GameRoadMapView: View {
    var mapArrayChange: [BigRoadMapDataKK] // serverData
    @State var mapArray = [BigRoadMapDataKK]()
    @ObservedObject var predictNode: PredictionNode
    @State var isAnimate = false
    @State var predictCol: Int?
    @State var predictRow: Int?
    let sizeW: CGFloat
    let sizeH: CGFloat
    private let rows = 6
    var mapType: RoadMapType
    private var totalColumns: Int {
        self.getMapTotalCount(for: mapType)
    }
    @State var starting: Int = 0
    @State private var columns: Int = 0
    private var boxWidth: CGFloat {
        sizeW/CGFloat(totalColumns)
    }
    private var boxHeight: CGFloat {
        sizeH/CGFloat(rows)
    }
    private var type: RoadMapType {
        self.mapType
    }
    
    var body: some View {
        let columns =  totalColumns
        let gap: CGFloat = 0
        HStack(spacing: gap) {
            ForEach(starting..<starting + columns, id: \.self) { col in
                
                VStack(spacing: gap) {
                    ForEach(0..<rows, id: \.self) { row in
                        ZStack {
                            RoundedRectangle(cornerRadius: 1)
                                .stroke(.gray.opacity(0.7), lineWidth: 0.3 )
                            if let item = mapArray.first(where: {$0.column == col && $0.row == row}) {
                                let isTie = (item.name ?? "").contains("T") && item.tieCount > 1
                                RoadMapCard(mapType: self.type, dataItem: item, boxWidth: boxWidth, isTie: isTie)
                            } else if isAnimate == true, predictCol ?? -1 == col, predictRow ?? -1 == row {
                                let predictData = self.getPredictImage(type: self.mapType)
                                let bpTitle = self.mapType == .breadPlate ? predictData.bpTitle : ""
                                BlinkingImage(onAnimationEnd: {
                                    self.isAnimate = false
                                    self.predictNode.isAnimate = false
                                }, imageName: predictData.imagename, bpTitle: bpTitle, startBlinking: $isAnimate)
                            } else {
                                Color.clear
                            }
                        }
                        .frame(width: boxWidth, height: boxHeight)
                        .background(.white)
                    }
                }
            }
        }
        .onAppear {
            self.mapArray = mapArrayChange
            self.updateGridBounds(isFromSocket: false)
        }
        .onChange(of: mapArrayChange) { newArr in
            self.mapArray = newArr
            self.updateGridBounds(isFromSocket: false)
        }
        .onChange(of: predictNode.isAnimate) { isAnimateNew in
            if isAnimateNew == true {
                print("")
                let predictAddress = self.getColumnRow(type: mapType, predictType: predictNode.predictType)
                if let col  = predictAddress.column {
                    self.predictCol = col
                }
                self.predictRow = predictAddress.row
            }
            self.isAnimate = isAnimateNew
        }
    }
    func getColumnRow(type: RoadMapType, predictType: PredictType) -> (column: Int?, row: Int?) {
        switch type {
        case .breadPlate:
            let node = predictType == .banker ? self.predictNode.breadPlateNode : self.predictNode.breadPlateNodeP
            return (column: node.column, row: node.row)
        case .bigRoad:
            let node = predictType == .banker ? self.predictNode.bigRoadNode : self.predictNode.bigRoadNodeP
            return (column: node.column, row: node.row)
        case .bigEye:
            let node = predictType == .banker ? self.predictNode.bigEyeNode : self.predictNode.bigEyeNodeP
            return (column: node.column, row: node.row)
        case .smallEye:
            let node = predictType == .banker ? self.predictNode.smallEyeNode : self.predictNode.smallEyeNodeP
            return (column: node.column, row: node.row)
        case .coackRoach:
            let node = predictType == .banker ? self.predictNode.cockRoachNode : self.predictNode.cockRoachNodeP
            return (column: node.column, row: node.row)
        }
    }
    func getPredictImage(type: RoadMapType) -> (imagename: String, bpTitle: String) {
        var imageName: String
        var bpTitle: String
        switch type {
        case .breadPlate:
            imageName = self.predictNode.breadPlateNode.name ?? "empty"
            bpTitle = (self.predictNode.predictType == .banker) ?
            self.predictNode.breadPlateNode.bpTitle:
            self.predictNode.breadPlateNode.bpTitlePlayer
        case .bigRoad:
            imageName = self.predictNode.bigRoadNode.name ?? "empty"
            bpTitle = ""
        case .bigEye:
            imageName = self.predictNode.bigEyeNode.name ?? "empty"
            bpTitle = ""
        case .smallEye:
            imageName = self.predictNode.smallEyeNode.name ?? "empty"
            bpTitle = ""
        case .coackRoach:
            imageName = self.predictNode.cockRoachNode.name ?? "empty"
            bpTitle = ""
        }
        let name = getImageByType(name: imageName)
        return (name, bpTitle)
    }
    func getMapTotalCount(for type: RoadMapType) -> Int {
        switch type {
        case .breadPlate: return 8
        case .bigRoad: return 16
        case .bigEye, .smallEye, .coackRoach: return 10
        }
    }
    private func updateGridBounds(isFromSocket: Bool) {
        let totalCol = totalColumns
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
    func getImageByType(name: String?) -> String {
        if name == nil {
            return "empty"
        }
        if predictNode.predictType == .banker {
            return BaccaratUtils.getImageIconForPredictForbanker(imageIcon: name!)
        } else if predictNode.predictType == .player {
            let predictIcon = BaccaratUtils.getImageIconForPredict(imageIcon: name!)
            return predictIcon
        } else {
            return "empty"
        }
    }
}
struct GIFImageView: UIViewRepresentable {
    var gifName: String
    var size: CGSize
    
    func makeUIView(context: Context) -> UIView {
        let container = UIView(frame: CGRect(origin: .zero, size: size))
        container.backgroundColor = .clear
        
        let imageView = AnimatedImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.autoPlayAnimatedImage = true
        imageView.clipsToBounds = true
        imageView.backgroundColor = .clear
        
        container.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: size.width),
            imageView.heightAnchor.constraint(equalToConstant: size.height),
            imageView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        
        if let path = Bundle.main.path(forResource: gifName, ofType: "gif") {
            let url = URL(fileURLWithPath: path)
            imageView.kf.setImage(with: url)
        }
        
        return container
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        // No update needed here
    }
}
