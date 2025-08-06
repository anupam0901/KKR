//
//  BaccartLiveModeCard.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 07/05/25.
//

import SwiftUI
import Combine

enum Stats: String {
    case roundNum
    case bankerOrDragon
    case playerOrTiger
    case tie
    case playerPair
    case bankerPair
}
struct BaccartLiveModeCard: View {
    @ObservedObject var timer: TimerObject
    @State private var statusText: (String, String) = ("", "")
    @AppStorage("isDarkMode") private var isDarkMode = false
    @State private var isHorizontalBarHide: Bool = false
    @State private var isCircularBarHide: Bool = false
    @State private var isStatusViewHide: Bool = false
    @State private var isTimertextHide: Bool = false
    @State private var imageLoadingFailed: Bool = false
    
    let isBaccarat: Bool
    let gameName: String
    let isLiveMode: Bool
    @ObservedObject var model: PBTableWrapper
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        // Wrap your timer-dependent views with conditional rendering:
        
        Group {
            let modelStatus = (model.gameTableStatus.status == 1 && timer.value  == 0) ? 2 : model.gameTableStatus.status
            if isLiveMode {
                VStack(spacing: 0) {
                    ZStack(alignment: .top) {
                        CustomImageDynamicView(
                            imageUrl: model.table.info.appIconThree,
                            placeHolder: .placeHolder,
                            contentMode: .fill,
                            roundedCorner: .init(radius: 10, corners: [.topLeft, .topRight]), isTg: true
                        )
                        .cornerRadius(9, corners: [.topLeft, .topRight])
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        
                        VStack {
                            HStack {
                                HStack(spacing: 3) {
                                    Image("tableLeftIcon")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 13, height: 13)
                                    CustomText(model.tableNo.capitalized, textColor: .white, font: .interBold(size: 8))
                                }
                                .padding(EdgeInsets(top: 1, leading: 2, bottom: 1, trailing: 5))
                                .background(
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(LinearGradient(colors: [Color(hex: "FF8165"), Color(hex: "E43C16")], startPoint: .top, endPoint: .bottom))
                                )
                                
                                Spacer()
                                
//                                if let status = self.model.gameTableStatusVo?.status {
                                    if modelStatus == 1 {
                                        CustomCircleProgressBar(
                                            progress: safeProgress(current: timer.value, total: Int(model.table.gameTableStatus.betSecond)),
                                            number: timer.value, isLiveMode: true)
                                        .frame(width: 17, height: 17)
                                        .opacity(modelStatus == 1 ? 1 : 0)
                                        
                                    } else {
                                        CustomText(statusText.0, textColor: .white, font: .interMedium(size: 9))
                                            .padding(EdgeInsets(top: 1.5, leading: 6, bottom: 1.5, trailing: 6))
                                            .background(Color(hex: statusText.1).opacity(0.4))
                                            .background(
                                                RoundedRectangle(cornerRadius: 15)
                                                    .inset(by: 1)
                                                    .stroke(Color(hex: statusText.1), lineWidth: 1.5)
                                                    .opacity(modelStatus == 1 ? 0 : 1)
                                            )
                                            .cornerRadius(15)
                                            .opacity(modelStatus == 1 ? 0 : 1)
                                    }
//                                }
                            }.frame(height: 19)
                            
//                            if let status = self.model.gameTableStatusVo?.status {
                                Spacer()
                                HorizontalProgressBar(progress: safeProgress(current: timer.value, total: Int(model.table.gameTableStatus.betSecond)), isLive: true)
                                    .padding(.bottom, 7)
                                    .opacity(modelStatus == 1 ? 1 : 0)
//                            }
                        }
                        .padding(.horizontal, 5)
                        .padding(.top, model.table.info.appIconThree.count == 0 ? 5 : 3)
                        .padding(.bottom, model.table.info.appIconThree.count == 0 ? 10 : 0)
                    }
                    
                    VStack(spacing: 0) {
                       
                            GeometryReader { geo in
                                BaccaratRoadmapView1(
                                    bigMapArr: model.roapMap.bigMapArr,
                                    size: geo.size,
                                    tableNo: model.tableNo,
                                    isLiveMode: true,
                                    isBigRoadMode: false,
                                    showSevenCol: false,
                                    isBigroad: .constant(false)
                                )
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            
                        }
                        HStack {
                            BottomDotView(img: "mixColorsIc", text: getStatistics(stats: .roundNum, isBaccarat: isBaccarat), isLiveMode: true)
                            Spacer()
                            BottomDotView(img: "redSmall", text: getStatistics(stats: .bankerOrDragon, isBaccarat: isBaccarat), isLiveMode: true)
                            Spacer()
                            BottomDotView(img: "blueSmall", text: getStatistics(stats: .playerOrTiger, isBaccarat: isBaccarat), isLiveMode: true)
                            Spacer()
                            BottomDotView(img: "tieW", text: getStatistics(stats: .tie, isBaccarat: isBaccarat), isLiveMode: true)
                        }
                        .padding(.horizontal, 3)
                        .padding(.bottom, 3)
                    }
                    .background(Color.liveRoadMapBg)
                    .cornerRadius(10, corners: [.bottomLeft, .bottomRight])
                    .clipped()
                }
                .padding(6)
                .frame(width: width/2, height: height)
                .background(.liveModeBg)
                .cornerRadius(10)
                .background(RoundedRectangle(cornerRadius: 10).fill(.liveModeBg).shadow(color: Color.gray.opacity(0.5), radius: 1))
                
            } else {
                ZStack(alignment: .bottomLeading) {
                    CustomImageView(
                        imageUrl: model.table.info.appIcon,
                        imageSize: CGSize(width: width, height: height),
                        contentMode: .fill,
                        cornerRadius: Dimens.largeCornerRadius)
                    .frame(width: width, height: height)
                    
                    VStack(alignment: .leading, spacing: 0) {
//                        if let status = self.model.gameTableStatusVo?.status {
                            CustomCircleProgressBar(
                                progress: safeProgress(current: timer.value, total: Int(model.table.gameTableStatus.betSecond)),
                                number: timer.value, isLiveMode: false)
                            .frame(width: 36, height: 36)
                            .padding(.top, 10).padding(.leading, 10)
                            .opacity(modelStatus == 1 ? 1 : 0)
//                        }
                        
                        Spacer()
                        
                        HStack(spacing: 0) {
                            GeometryReader { geo in
                                BaccaratRoadmapView1(
                                    bigMapArr: model.roapMap.bigMapArr,
                                    size: geo.size,
                                    tableNo: model.tableNo,
                                    isLiveMode: false, isBigRoadMode: false, showSevenCol: false,
                                    isBigroad: .constant(false)
                                )
                                .onAppear {
                                    homeCellHeight = (geo.size.width/16) * 6
                                }
                                .frame(height: geo.size.height)
                            }.frame(height: homeCellHeight).layoutPriority(1).padding(.init(top: 0, leading: 0, bottom: 0, trailing: 2))
                            
                            VStack(alignment: .leading, spacing: 5) {
                                CustomText(gameName, textColor: .white, font: .interBold(size: 10), lineLimit: 1)
                                CustomText(model.tableNo.capitalized, textColor: .white, font: .interBold(size: 9))
                            }.frame(maxWidth: 55).padding(0)
                        }
                        .padding(.init(top: 0, leading: 10, bottom: 0, trailing: 3))
                        
//                        if let status = self.model.gameTableStatusVo?.status {
                            ZStack {
                                HorizontalProgressBar(progress: safeProgress(current: timer.value, total: Int(model.table.gameTableStatus.betSecond)), isLive: false)
                                    .opacity(modelStatus == 1 ? 1 : 0)
                                HStack {
                                    CustomText(statusText.0, textColor: .white, font: .interMedium(size: 9))
                                        .padding(EdgeInsets(top: 2, leading: 6, bottom: 2, trailing: 6))
                                        .background(Color(hex: statusText.1).opacity(0.3))
                                        .background(
                                            RoundedRectangle(cornerRadius: 15)
                                                .inset(by: 1)
                                                .stroke(Color(hex: statusText.1), lineWidth: 1.5)
                                        )
                                        .cornerRadius(15)
                                    Spacer()
                                }
                                .opacity(modelStatus == 1 ? 0 : 1)
                            }
                            .frame(height: 19)
                            .padding(.init(top: 0, leading: 10, bottom: 1, trailing: 10))
//                        }
                    }
                }
                .frame(width: width, height: height)
                .background(Color.cardBg)
                .cornerRadius(Dimens.largeCornerRadius)
            }
        }
        
        .onAppear {
            if model.gameTableStatus.status == 1,
               timer.value == 0 {
                model.gameTableStatus.status = 2
            }
            setupCardView()
        }
        .onChange(of: model.gameTableStatus.status) { newVal in
            setupCardView()
        }
        .onChange(of: timer.value) { newVal in
//            print("501 newVal\(newVal) --")
            if newVal == 0 && model.gameTableStatus.status != 0 {
                // Manually opening Do not wait for socket response
//                print("501 newVal\(newVal) model.gameTableStatus.status\(model.gameTableStatus.status)")
                model.gameTableStatus.status = 2 // Do manually status change because Hide Timer                opening()
            }
        }
    }
    func safeProgress(current: Int, total: Int?) -> CGFloat {
        guard let total = total, total > 0 else { return 0 }
        return CGFloat(Double(current) / Double(total))
    }
    @MainActor
    func getStatistics(stats: Stats, isBaccarat: Bool) -> String {
        if model.gameTableStatus.status == 0 { return "0" }
        switch stats {
        case .roundNum:
            return "\(model.table.tableStatistics.roundNum)"
        case .bankerOrDragon:
            return isBaccarat ? "\(model.table.tableStatistics.bankerNum)" : "\(model.table.tableStatistics.dragonNum)"
        case .playerOrTiger:
            return isBaccarat ? "\(model.table.tableStatistics.playerNum)" : "\(model.table.tableStatistics.tigerNum)"
        case .tie:
            return "\(model.table.tableStatistics.tieNum)"
        case .playerPair:
            return isBaccarat ? "\(model.tableStatistics.playerPairNum)" : "\(model.tableStatistics.pairNum)"
        case .bankerPair:
            return "\(model.tableStatistics.bankerPairNum)"
        }
    }

    func setupCardView() {
         let status = model.gameTableStatus.status
        print("\(model.tableNo) model.gameTableStatus.status --> called", status)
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
//
    func hideStatusView() {
        isHorizontalBarHide = false
        isCircularBarHide = false
        isStatusViewHide = true
    }
    
    func hideTimerView() {
        isHorizontalBarHide = true
        isCircularBarHide = true
        isStatusViewHide = false
    }
    
    func suffeling() {
        hideTimerView()
        statusText.0 = "Shuffling".localizable
        statusText.1 = "00b2ff"
       // model.roapMap.mapObj.resetData()
        model.roapMap.resetDatas()
   }
    
    func startBetting() {
        hideStatusView()
        statusText = ("", "")
        isHorizontalBarHide = false
        isCircularBarHide = false
        isStatusViewHide = true
        print("\(model.tableNo) model.table.gameTableStatus.status --> startBetting", model.table.gameTableStatus.status)
      //  timer.value = Int(self.model.table.gameTableStatus.betSecond)
    }
    
    func opening() {
        hideTimerView()
        statusText.0 = "Opening".localizable
        statusText.1 = "A40C0C"
        print("\(model.tableNo) model.table.gameTableStatus.status --> opening", model.table.gameTableStatus.status)
    }
    
    func settlement() {
        hideTimerView()
        statusText.0 = "Settlement".localizable
        statusText.1 = "25F500"
    }
}

struct BottomDotView: View {
    var img: String
    var text: String
    var isLiveMode: Bool = false
    var body: some View {
        HStack(spacing: 3) {
            Image(img)
                .resizable()
                .scaledToFit()
                .frame(width: isLiveMode ? 10 : 12, height: isLiveMode ? 10 : 12)
            CustomText(text, textColor: .commonText, font: .interBold(size: isLiveMode ? 8 : 12), lineLimit: 1).padding(.horizontal, isLiveMode ? 4 : 2)
        }
    }
}
