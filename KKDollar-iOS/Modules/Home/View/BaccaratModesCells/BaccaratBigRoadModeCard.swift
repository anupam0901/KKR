//
//  BaccaratBigRoadModeCard.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 30/05/25.
//
import SwiftUI
struct BaccaratBigRoadModeCard: View {
    @ObservedObject var model: PBTableWrapper

    @State private var statusText: (String, String) = ("", "")
    @ObservedObject var timerObject: TimerObject
    @State var isHorizontalBarHide: Bool = false
    @State var isStatusViewHide: Bool = false
    
    @AppStorage("isDarkMode") private var isDarkMode = false
    var cardHeight: CGFloat
    var isBaccarat: Bool
    var gameName: String
    var body: some View {
        VStack(spacing: 0) {
            let progress = CGFloat(Double(timerObject.value) / Double(model.gameTableStatus.betSecond))
            
          //  let showProgress = (model.gameTableStatus.status == 1 && !model.gameTableStatus.roundNo.isEmpty)
            let modelStatus = (model.gameTableStatus.status == 1 && timerObject.value  == 0) ? 2 : model.gameTableStatus.status
            Spacer()
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    CustomText(model.tableNo.capitalized, textColor: .main, font: .interBold(size: 11))
                    Spacer()
                    Image(.blueTimer)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 13, height: 13)
                        .opacity(modelStatus == 1 ? 1 : 0)
                    CustomText("\(timerObject.value)", textColor: .green, font: .interBold(size: 13))
                        .frame(width: 20)
                        .opacity(modelStatus == 1 ? 1 : 0)
                }
                .frame(height: 13)
                
                HorizontalProgressBar(progress: progress, isLive: true)
                    .frame(height: 5)
                    .padding(.top, 3)
                    .padding(.bottom, 0)
                    .opacity(modelStatus == 1 ? 1 : 0)
            }
            .frame(height: 20).padding(.top, 2).padding(.bottom, 2)
            
            //            Spacer()
            BaccaratBigRoadmapView(
                bigMapArr: model.roapMap.bigMapArr,
                sizeW: UIScreen.screenWidth - 52,
                sizeH: ((UIScreen.screenWidth - 60) / 16) * 6,
                tableno: model.tableNo,
                tableNo: model.tableNo
            )
            .frame(maxHeight: .infinity)
            .padding(.horizontal, 0)
            
            HStack {
                HStack(spacing: 12) {
                    BottomDotView(img: "mixColorsIc", text: getStatistics(stats: .roundNum, isBaccarat: isBaccarat))
                    BottomDotView(img: "redSmall", text: getStatistics(stats: .bankerOrDragon, isBaccarat: isBaccarat))
                    BottomDotView(img: "blueSmall", text: getStatistics(stats: .playerOrTiger, isBaccarat: isBaccarat))
                    BottomDotView(img: "tieW", text: getStatistics(stats: .tie, isBaccarat: isBaccarat))
                    if isBaccarat {
                        BottomDotView(img: "bankerPair", text: getStatistics(stats: .bankerPair, isBaccarat: isBaccarat))
                    }
                    BottomDotView(img: "playerPair", text: getStatistics(stats: .playerPair, isBaccarat: isBaccarat))
                }.fixedSize(horizontal: true, vertical: false)
                
                Spacer()
                
                CustomText(statusText.0, textColor: Color.commonText, font: .interMedium(size: 12), lineLimit: 1)
                    .padding(.vertical, 2)
                    .padding(.horizontal, 9)
                    .background(Color(hex: statusText.1).opacity(0.3))
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .inset(by: 1)
                            .stroke(Color(hex: statusText.1), lineWidth: 1.5)
                          //  .opacity(isHorizontalBarHide ? 1 : 0)
                    )
                    .cornerRadius(15)
                   // .opacity(modelStatus == 1 ? 0 : 1)
                    
                    .frame(height: 20)
            }
            .padding(.top, 2)
            Spacer()
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .frame(height: cardHeight)
        .background(RoundedRectangle(cornerRadius: 10).fill(.bigModeCardBg))
        .cornerRadius(10)
        .background(RoundedRectangle(cornerRadius: 10).fill(.bigModeCardBg)
            .shadow(color: isDarkMode ? .clear : Color.gray.opacity(0.15), radius: 2, x: 0, y: 0)
            .shadow(color: isDarkMode ? .clear : Color.gray.opacity(0.35), radius: 2, x: 0, y: 2))
        .onAppear {
            if model.gameTableStatus.status == 1,
               timerObject.value == 0 {
                model.gameTableStatus.status = 2
            }
            setupCardView()
        }
        .onChange(of: model.gameTableStatus.status) { _ in
            setupCardView()
        }
        .onChange(of: timerObject.value) { newVal in
            if newVal == 0 && model.gameTableStatus.status != 0 {
                model.gameTableStatus.status = 2
            }
        }
    }
    
    @MainActor
    func setupCardView() {
        let status = model.gameTableStatus.status
        switch status {
        case 0:
            suffeling()
        case 1:
            startBetting()
        case 2:
            opening()
        case 4:
            settlement()
        case -1:
            settlement()
        default:
            statusText = ("", "")
            
        }
    }
    
    @MainActor
    func getStatistics(stats: Stats, isBaccarat: Bool) -> String {
        if model.gameTableStatus.status == 0 { return "0" }
        switch stats {
        case .roundNum:
            return "\(model.tableStatistics.roundNum)"
        case .bankerOrDragon:
            return isBaccarat ? "\(model.tableStatistics.bankerNum)" : "\(model.tableStatistics.dragonNum)"
        case .playerOrTiger:
            return isBaccarat ? "\(model.tableStatistics.playerNum)" : "\(model.tableStatistics.tigerNum)"
        case .tie:
            return "\(model.tableStatistics.tieNum)"
        case .playerPair:
            return isBaccarat ? "\(model.tableStatistics.playerPairNum)" : "\(model.tableStatistics.pairNum)"
        case .bankerPair:
            return "\(model.tableStatistics.bankerPairNum)"
        }
    }
    
    func suffeling() {
        hideTimerView()
        statusText.0 = "Shuffling".localizable
        statusText.1 = "00b2ff"
        model.history.removeAll()
//        model.table.mapData?.bigMapArr = []
        model.roapMap.resetDatas()
    }
    
    func startBetting() {
        hideStatusView()
        statusText.0 = "Start betting".localizable
        statusText.1 = "D77D00"
    }
    
    func opening() {
        hideTimerView()
        statusText.0 = "Opening".localizable
        statusText.1 = "A40C0C"
    }
    
    func settlement() {
        hideTimerView()
        statusText.0 = "Settlement".localizable
        statusText.1 = "25F500"
    }
    
    func hideStatusView() {
        isHorizontalBarHide = false
      //  isStatusViewHide = true
    }
    
    func hideTimerView() {
        isHorizontalBarHide = true
        isStatusViewHide = false
    }
}
