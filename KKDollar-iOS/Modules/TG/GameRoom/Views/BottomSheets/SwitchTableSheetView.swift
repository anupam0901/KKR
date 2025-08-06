//
//  SwitchTableSheetView.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 30/6/25.
//

import SwiftUI

struct SwitchTableSheetView: View {
    @EnvironmentObject var tgTableListVm: TGTableListViewModel
    @EnvironmentObject var gameRoomVm: GameRoomViewModel
    @Binding var isOpen: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            CommonBottomSheetHeader(title: "Switch Table".localizable, leadingIcon: nil, trailingIcon: .crossWithoutBg, leftIconAction: {}, rightIconAction: {
                isOpen = false
            })
            Divider().frame(height: 1.5).background(Color.goldenBright)
                .padding(EdgeInsets(top: 0, leading: 16, bottom: 10, trailing: 16))
            
            ScrollView {
                VStack {
                    if !tgTableListVm.filteredTables.isEmpty {
                        ForEach(0..<tgTableListVm.filteredTables.count, id: \.self) { section in
                            let casinoTable = tgTableListVm.filteredTables[safe: section]?.tableWrappers ?? []
                            ForEach(Array(casinoTable.enumerated()), id: \.element.tableId) { index, table in
                                let timerObj = tgTableListVm.timerArray[table.tableNo] ?? TimerObject(value: 0)
                                SwitchTableCard(
                                    tableWrapper: $tgTableListVm.filteredTables[section].tableWrappers[index],
                                    isSelectTable: table.tableNo == gameRoomVm.selectedtable?.tableNo,
                                    isBaccarat: tgTableListVm.filteredTables[section].gameId == 101 ? true : false,
                                    timerObject: timerObj,
                                    cardHeight: (UIScreen.screenWidth - 54)/2
                                )
                                .onTapGesture {
                                    isOpen = false
                                    tgTableListVm.didSelectedTable(section: section, index: index)
                                }
                            }
                        }
                    }
                }
                .padding(EdgeInsets(top: 0, leading: 16, bottom: 10, trailing: 16))
            }
        }
        .background(.sheetsBg)
    }
}

struct SwitchTableCard: View {
    @Binding var tableWrapper: PBTableWrapper
    var isSelectTable: Bool
    var isBaccarat: Bool = false
    @State private var statusText: (String, String) = ("", "")
    @ObservedObject var timerObject: TimerObject
    @State private var isHorizontalBarHide: Bool = false
    @State private var isStatusViewHide: Bool = false
    
    var cardHeight: CGFloat

    var body: some View {
        // Use local computed properties for cleaner access to wrapped values
        var tableNo: String { $tableWrapper.wrappedValue.tableNo }
       // var tempStatus: Int32 { $tableWrapper.wrappedValue.status }
        let status = ($tableWrapper.wrappedValue.status == 1 && timerObject.value  == 0) ? 2 : $tableWrapper.wrappedValue.status
       
        var betSecond: Int32 { $tableWrapper.wrappedValue.gameTableStatus.betSecond }
        var appIcon: String { $tableWrapper.wrappedValue.info.appIcon }
        var statistics: PBTableStatistics { $tableWrapper.wrappedValue.tableStatistics }
        var roadMap: RoadMapsKK { $tableWrapper.wrappedValue.roapMap }

        VStack(spacing: 0) {
            let progress = CGFloat(Double(timerObject.value) / Double(betSecond))
            let showProgress = status == 1
            //  let modelStatus = (model.gameTableStatus.status == 1 && timer.value  == 0) ? 2 : model.gameTableStatus.status
            Spacer()
            
            // Header with table info and status
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    CustomText(tableNo.capitalized, textColor: .normalRed, font: .interBold(size: 11))
                    Spacer()
                    if showProgress {
                        CustomText("\(timerObject.value)", textColor: .green, font: .interBold(size: 12))
                    }
                    
                    if status != 1 {
                        CustomText(statusText.0, textColor: .black, font: .interMedium(size: 12))
                            .padding(.vertical, 2)
                            .padding(.horizontal, 9)
                            .background(Color(hex: statusText.1)).opacity(isHorizontalBarHide ? 0.3 : 0)
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .inset(by: 1)
                                    .stroke(Color(hex: statusText.1), lineWidth: 1.5)
                                    .opacity(isHorizontalBarHide ? 1 : 0)
                            )
                            .cornerRadius(15)
                            .frame(height: 20)
                    }
                }
                .frame(height: 13)

                HorizontalProgressBar(progress: progress, isLive: true)
                    .frame(height: 5)
                    .padding(.top, 3)
                    .padding(.bottom, 0)
                    .opacity(showProgress ? 1 : 0)
            }
            .frame(height: 20)
            .padding(.top, 2)
            .padding(.bottom, 2)

            // Table content area
            HStack(spacing: 0) {
                let width = UIScreen.screenWidth - 54
                
                CustomImageView(
                    imageUrl: appIcon,
                    imageSize: CGSize(width: 1, height: 1),
                    cornerRadius: 0
                )
                .frame(width: width * 0.25, height: width * 0.25)
                
                    BaccaratBigRoadmapView(
                        bigMapArr: roadMap.mapObj.bigMapArr,
                        sizeW: width * 0.75,
                        sizeH: ((width * 0.75) / 16) * 6,
                        tableno: tableNo,
                        tableNo: tableNo
                    )
                    .frame(maxHeight: .infinity)
            }

            // Statistics row
            HStack {
                Spacer()
                HStack(spacing: 10) {
                    BottomDotView(img: "mixColorsIc", text: "\(statistics.roundNum)")
                    BottomDotView(img: "redSmall", text: isBaccarat ? "\(statistics.bankerNum)" : "\(statistics.dragonNum)")
                    BottomDotView(img: "blueSmall", text: isBaccarat ? "\(statistics.playerNum)" : "\(statistics.tigerNum)")
                    BottomDotView(img: "tieW", text: "\(statistics.tieNum)")
                }
            }
            .padding(.top, 2)
            Spacer()
        }
        .padding(.vertical, 5)
        .padding(.horizontal, 16)
        .frame(height: cardHeight)
        .background(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(isSelectTable ? Color(hex: "FFB500") : .white, lineWidth: 1.5))
        .background(isSelectTable ? Color(hex: "FFF8E3") : .white)
        .cornerRadius(10)
        .onAppear {
            setupCardView()
        }
        .onChange(of: $tableWrapper.wrappedValue.status) { _ in
            setupCardView()
        }
    }
    
    private func setupCardView() {
        updateStatusView()
    }
    
    private func updateStatusView() {
        switch $tableWrapper.wrappedValue.status {
        case 0:  // Shuffling
            hideTimerView()
            statusText = ("Shuffling".localizable, "20bdff")
        case 1:  // Betting
            hideStatusView()
            statusText = ("", "")
        case 2:  // Opening
            hideTimerView()
            statusText = ("Opening".localizable, "CF2913")
        case 4, -1:  // Settlement
            hideTimerView()
            statusText = ("Settlement".localizable, "25F500")
        default:
            statusText = ("", "")
        }
    }
    
    private func hideStatusView() {
        isHorizontalBarHide = false
        isStatusViewHide = true
    }
    
    func hideTimerView() {
        isHorizontalBarHide = true
        isStatusViewHide = false
    }
}
