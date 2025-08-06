import SwiftUI
import Kingfisher

struct GameMapView: View {
    @Binding var statistics: PBTableStatistics
    @ObservedObject var mapObj: RoadMapsKK
   // @Binding var statisticsResult: StatisticsResult
    var body: some View {
        ZStack {
            Color(.black)
            VStack(spacing: 0) {
                // Round Numbers View
                HStack(spacing: 5) {
                    HStack(spacing: 7) {
                        CustomText("#\(statistics.roundNum)", textColor: .white, font: .interSemiBold(size: 11))
                            .padding(.leading, 3)
                        RoundNumCard(round: roundResult(roundType: .bankerNum, statistics: statistics))
                        RoundNumCard(round: roundResult(roundType: .playerNum, statistics: statistics))
                        RoundNumCard(round: roundResult(roundType: .tieNum, statistics: statistics))
                        if mapObj.gameType != .dragonTiger {
                            RoundNumCard(round: roundResult(roundType: .bankerPairNum, statistics: statistics))
                        }
                        RoundNumCard(round: roundResult(roundType: .playerPairNum, statistics: statistics))
                    }
                    Spacer()
                    // Prediction Card View
                    Button(action: {
                        mapObj.predictNode.predictType = .banker
                        mapObj.predictNode.isAnimate = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + (mapObj.predictNode.isAnimate == true ? 0.01 : 0)) {
                            mapObj.predictNode.isAnimate = true
                        }
                    }, label: {
                        PredictCard(type: .banker, gameType: mapObj.gameType, predictNode: mapObj.predictNode)
                    })
                    Button(action: {
                        mapObj.predictNode.predictType = .player
                        mapObj.predictNode.isAnimate = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + (mapObj.predictNode.isAnimate == true ? 0.01 : 0)) {
                            mapObj.predictNode.isAnimate = true
                        }
                    }, label: {
                        PredictCard(type: .player, gameType: mapObj.gameType, predictNode: mapObj.predictNode)
                    })
                }.frame(height: 35)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.predictionBg)
                VStack {  // Road Map View
                    GeometryReader { geo in
                        HStack(spacing: 0) {
                            // breadPlate Road Map
                            let bpWidth = 0.40
                            let gameWidth = geo.size.width - 1
                            let gameHeight = geo.size.height
                            GameRoadMapView(mapArrayChange: mapObj.breadPlateArr,
                                            predictNode: mapObj.predictNode,
                                            sizeW: (gameWidth - 1) * bpWidth,
                                            sizeH: gameHeight,
                                            mapType: .breadPlate)
                            .padding(.horizontal, 0.5)
                            .frame(width: gameWidth * bpWidth, height: gameHeight)
                         //   .clipped()
                            VerticalDivider(color: .black, height: geo.size.height)
                                .padding(.top, -1)
                            VStack(spacing: 0) {
                                let width = gameWidth - gameWidth * bpWidth
                                let height = gameHeight * 0.65
                                // Big Road Map
                                GameRoadMapView(mapArrayChange: mapObj.bigMapArr,
                                                predictNode: mapObj.predictNode,
                                                sizeW: width - 1,
                                                sizeH: height,
                                                mapType: .bigRoad)
                                .padding(.horizontal, 0.5)
                                .frame(width: width, height: height)
                             //   .clipped()
                                HorizontalDivider(color: .black, width: width)
                                    .padding(.leading, -1)
                                //  Sub Maps: BigEye, SmallEye, CockRoach
                                HStack(spacing: 0) {
                                    let widthBE = (width - 2)/3
                                    let heightBE = gameHeight - height - 2
                                    // Big Eye Road Map
                                    GameRoadMapView(mapArrayChange: mapObj.bigEyeArr,
                                                    predictNode: mapObj.predictNode,
                                                    sizeW: widthBE - 1,
                                                    sizeH: heightBE,
                                                    mapType: .bigEye)
                                    .padding(.horizontal, 0.5)
                                    .frame(width: widthBE, height: heightBE)
                                //    .clipped()
                                    VerticalDivider(color: .black, height: heightBE)
                                    // Small Eye Road Map
                                    GameRoadMapView(mapArrayChange: mapObj.smallEyeArr,
                                                    predictNode: mapObj.predictNode,
                                                    sizeW: widthBE - 1,
                                                    sizeH: heightBE,
                                                    mapType: .smallEye)
                                    .padding(.horizontal, 0.5)
                                    .frame(width: widthBE, height: heightBE)
                                 //   .clipped()
                                    VerticalDivider(color: .black, height: heightBE)
                                    // CockRoach  Road Map
                                    GameRoadMapView(mapArrayChange: mapObj.cockRoachEyeArr, predictNode: mapObj.predictNode,
                                                    sizeW: widthBE - 1,
                                                    sizeH: heightBE,
                                                    mapType: .coackRoach)
                                    .padding(.horizontal, 0.5)
                                    .frame(width: widthBE, height: heightBE)
                                  //  .clipped()
                                }.padding(.vertical, 0.5)
                            }
                        }
                    }
                 //   .padding(2)
                }
                .background(.white)
                .cornerRadius(5)
                .padding(.bottom, 14)
                .padding(.horizontal, 2)
                .padding(.top, 1)
            }
            .background(.clear)
        }
        .ignoresSafeArea()
    }
    func roundResult(roundType: RoundType, statistics: PBTableStatistics) -> RoundCardResult {
        let result = statistics
        var cardResult = RoundCardResult(title: "", num: 0, image: "")
        switch roundType {
        case .bankerNum:
            cardResult.image = "bankerW"
            cardResult.num = mapObj.gameType != .dragonTiger ?
            result.bankerNum :
            result.dragonNum
            cardResult.title = mapObj.gameType != .dragonTiger ?
            "B".localizable :
            "DRAGON_D".localizable
        case .playerNum:
            cardResult.image = "playerW"
            cardResult.num = mapObj.gameType != .dragonTiger ?
            result.playerNum :
            result.tigerNum
            cardResult.title = mapObj.gameType != .dragonTiger ?
            "P".localizable :
            "TIGER_T".localizable
        case .tieNum:
            cardResult.image = "tieW"
            cardResult.num = result.tieNum
            cardResult.title = "T".localizable
        case .bankerPairNum:
            cardResult.image = "bankerPairTg"
            cardResult.num = result.bankerPairNum
        case .playerPairNum:
            cardResult.image = "playerPairTg"
            cardResult.num = result.playerPairNum
            cardResult.num = mapObj.gameType != .dragonTiger ?
            result.playerPairNum  :
            result.pairNum
        }
        return cardResult
        
    }
}
class StatisticsResult: ObservableObject {
    @Published var roundNum: Int32 = 0
    @Published var bankerNum: Int32 = 0
    @Published var playerNum: Int32 = 0
    @Published var tieNum: Int32 = 0

    @Published var bankerPairNum: Int32 = 0
    @Published var playerPairNum: Int32 = 0

    @Published var lucky6Num: Int32 = 0
    @Published var littleTigerNum: Int32 = 0
    @Published var bigTigerNum: Int32 = 0
    @Published var dragon7Num: Int32 = 0
    @Published var bear8Num: Int32 = 0
    @Published var contrastNum: Int32 = 0

    @Published var tigerNum: Int32 = 0
    @Published var dragonNum: Int32 = 0
    @Published var pairNum: Int32 = 0

    func update(from pb: PBTableStatistics) {
        DispatchQueue.main.async {
            self.roundNum = pb.roundNum
            self.bankerNum = pb.bankerNum
            self.playerNum = pb.playerNum
            self.tieNum = pb.tieNum
            
            self.bankerPairNum = pb.bankerPairNum
            self.playerPairNum = pb.playerPairNum
            
            self.lucky6Num = pb.lucky6Num
            self.littleTigerNum = pb.littleTigerNum
            self.bigTigerNum = pb.bigTigerNum
            self.dragon7Num = pb.dragon7Num
            self.bear8Num = pb.bear8Num
            self.contrastNum = pb.contrastNum
            self.tigerNum = pb.tigerNum
            self.dragonNum = pb.dragonNum
            self.pairNum = pb.pairNum
            self.objectWillChange.send()
        }
    }
}
