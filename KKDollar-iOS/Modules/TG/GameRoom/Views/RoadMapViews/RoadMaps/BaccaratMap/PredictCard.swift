//
//  PredictCard.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 07/07/25.
//

import SwiftUI
struct PredictCard: View {
    var iconSize: CGFloat = 13
    var type: PredictType
    var gameType: GameType
    @ObservedObject var predictNode: PredictionNode
    var body: some View {
        let nodeBE = predictNode.bigEyeNode
        let nodeSE = predictNode.smallEyeNode
        let nodeCR = predictNode.cockRoachNode
        let title = type == .banker ? nodeBE.predicBankerTitle : nodeBE.predicPlayerTitle
        let imageBE = self.getImageByType(name: nodeBE.name)
        let imageSE = self.getImageByType(name: nodeSE.name)
        let imageCR = self.getImageByType(name: nodeCR.name)
        
        VStack(spacing: 2) {
            CustomText(title, textColor: .white, font: .interBold(size: 8))
            HStack(spacing: 5) {
                Image(imageBE)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                Image(imageSE)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                Image(imageCR)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
            }
            .padding(3)
            .background(Color.white.opacity(0.2))
            .cornerRadius(8)
        }
        .padding(4)
        .fixedSize()
    }
    func getImageByType(name: String?) -> String {
        if name == nil {
            return "empty"
        }
        if type == .banker {
            return BaccaratUtils.getImageIconForPredictForbanker(imageIcon: name!)
        } else if type == .player {
            let predictIcon = BaccaratUtils.getImageIconForPredict(imageIcon: name!)
            return predictIcon
        } else {
            return "empty"
        }
    }
}
