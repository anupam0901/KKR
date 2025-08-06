//
//  BettingRecordView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 02/07/25.
//

import SwiftUI

enum BetResult {
    case win, loss, draw, none
}

struct BettingRecordView: View {
    @Binding var isOpenFilterScreen: Bool
    var casinoData: PBTableWrapper?
    var lobbyCurrency: String
    
    @EnvironmentObject var gameRoomVM: GameRoomViewModel
    @State private var selectedButton: DateSelectedType = .today
    
    // Private
    @State private var selectedResultDetails: PageResultData?
    @State var lastSelectedFilter: [FilterType: GameFilterListInfo] = [:]

    @State private var currentPage = 1
    @State private var startDate = ""
    @State private var endDate = ""
    @State private var startDateD = Date()
    @State private var endDateD = Date()
    @State private var isLoadingMore = false

    var body: some View {
        VStack(spacing: 0) {
            // Filter bar
            HStack(spacing: 10) {
                Button(action: {
                    if selectedButton == .today {
                        return
                    }
                    setStartEndDateForAccount(dateType: .today)
                    getBetsRecords()
                }, label: {
                    Text("Today".localizable)
                        .font(.robotoBold(size: 14))
                        .buttonStyle(.plain)
                        .foregroundColor(selectedButton == .today ? .black : .white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedButton == .today ? Color.gameRoomGold : Color.inactiveBg)
                        .cornerRadius(4)
                })
                .buttonStyle(.plain)
                
                Button(action: {
                    if selectedButton == .yesterday {
                        return
                    }
                    setStartEndDateForAccount(dateType: .yesterday)
                    getBetsRecords()
                }, label: {
                    Text("Yesterday".localizable)
                        .font(.robotoBold(size: 14))
                        .buttonStyle(.plain)
                        .foregroundColor(selectedButton == .yesterday ? .black : .white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedButton == .yesterday ? Color.gameRoomGold : Color.inactiveBg)
                        .cornerRadius(4)
                })
                .buttonStyle(.plain)
                
                Button(action: {
                    if selectedButton == .lastWeek {
                        return
                    }
                    setStartEndDateForAccount(dateType: .lastWeek)
                    getBetsRecords()
                }, label: {
                    Text("Last 7 days".localizable)
                        .font(.robotoBold(size: 14))
                        .buttonStyle(.plain)
                        .foregroundColor(selectedButton == .lastWeek ? .black : .white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedButton == .lastWeek ? Color.gameRoomGold : Color.inactiveBg)
                        .cornerRadius(4)
                })
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 8)
            
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(gameRoomVM.betRecordResultList.enumerated()), id: \.offset) { index, record in
                        BettingRecordCellView(record: record)
                            .padding(.vertical, 4)
                            .onTapGesture {
                                selectedResultDetails = record
                            }
                            .onAppear {
                                if index == gameRoomVM.betRecordResultList.count - 1 {
                                    if gameRoomVM.betRecordData?.pageResult?.count ?? 0 > gameRoomVM.betRecordResultList.count {
                                        loadMoreDataIfNeeded()
                                    }
                                }
                            }
                    }
                    if isLoadingMore {
                        ProgressView().padding()
                    }
                }
                .padding(.horizontal, 10)
            }
            .padding(.bottom, 4)
            if gameRoomVM.betRecordResultList.isEmpty && isLoadingMore == false {
                DataView(isEmpty: true, content: {})
                                    .padding(.bottom, UIScreen.screenHeight/4)
            }
            // Footer summary
            if !gameRoomVM.betRecordResultList.isEmpty {
                Divider().frame(height: 1).background(Color.gameRoomGold)

                HStack {
                    VStack(spacing: 4) {
                        Text("Bet Times".localizable)
                            .font(.robotoBold(size: 12))
                            .foregroundColor(.white)
                        Text("\(gameRoomVM.betRecordData?.pageResult?.count ?? 0)")
                            .foregroundColor(.white)
                    }
                    Spacer()
                    
                    if let betMoney = gameRoomVM.betRecordData?.betTotal?.betMoney {
                        VStack(spacing: 4) {
                            Text("Total Bet".localizable)
                                .font(.robotoBold(size: 12))
                                .foregroundColor(.white)
                            Text("\(betMoney.afterDecimal2Digit)")
                                .foregroundColor(.white)
                        }
                        Spacer()
                    }
                    if let winLoss = gameRoomVM.betRecordData?.betTotal?.winLossMoney {
                        VStack(spacing: 4) {
                            Text("Total Amount".localizable)
                                .font(.robotoBold(size: 12))
                                .foregroundColor(.white)
                            Text("\(winLoss.afterDecimal2Digit)")
                                .foregroundColor(
                                    winLoss == 0.0 ? Color.white :
                                        (winLoss < 0.0 ? Color(hex: "EB3236") : Color(hex: "A8CF45"))
                                )
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
            }
        }
        .fullScreenCover(item: $selectedResultDetails) { details in
            BaccaratDetailView(resultDetails: details)
                .environmentObject(gameRoomVM)
        }
        .fullScreenCover(isPresented: $isOpenFilterScreen) {
            RecordsFilterScreen(secondCurrency: lobbyCurrency,
                                lastSelectedFilter: lastSelectedFilter,
                                selectedDayFromMenu: selectedButton,
                                onTapConfirm: { filterData, selectedDayFromMenu in
                self.selectedButton = selectedDayFromMenu
                gameRoomVM.filterCount = 0
                lastSelectedFilter = filterData
                
                gameRoomVM.filterCount = lastSelectedFilter.filter({$0.value.id != "-1"}).count
                getBetsRecords()
            })
            .environmentObject(gameRoomVM)
        }
        .onAppear {
            startDate = Utilize.getDateStringWithFormate(date: Date())
            endDate = Utilize.getDateStringWithFormate(date: Date())
            
            let dateObj: GameFilterListInfo = GameFilterListInfo(id: "0", name: "dateButtonTitle", sDate: startDate, eDate: endDate, index: 0)
            lastSelectedFilter[.today] = dateObj

            let tblCurrency = lobbyCurrency.isEmpty ? UserPreference.shared.getUserCurrencyCode() : lobbyCurrency
            lastSelectedFilter[.currency] = .init(id: "0", name: tblCurrency, index: 0)
            print("01 lastSelectedFilter tblCurrency: \(tblCurrency)")

            lastSelectedFilter[.game] = .init(id: "\(casinoData?.table.gameID ?? 101)", name: casinoData?.table.gameName ?? "", index: 0)
            lastSelectedFilter[.table] = .init(id: "0", name: casinoData?.tableNo ?? "", index: 0)
            lastSelectedFilter[.status] = .init(id: "-1", name: "All Status".localizable, index: 0)

            print("01 lastSelectedFilter : \(lastSelectedFilter.count)")
            print("Betting record tableNo: \(casinoData?.tableNo ?? "")")
            gameRoomVM.filterCount = lastSelectedFilter.filter({$0.value.id != "-1"}).count
            getBetsRecords()
        }
    }
    private func getBetsRecords() {
        // Reset when view visible
        currentPage = 0 // set 0 because below function do + 1
        gameRoomVM.betRecordResultList.removeAll()
        isLoadingMore = false
        self.loadMoreDataIfNeeded()
    }
    private func loadMoreDataIfNeeded() {
        guard !isLoadingMore else { return }
        isLoadingMore = true
        currentPage += 1
        self.getDataWithFilterDetails()
    }
    func setStartEndDateForAccount(dateType: DateSelectedType) {
        selectedButton = dateType
        switch dateType {
        case .today:
            let startDateStr = Utilize.getDateStringWithFormate(date: Date())
            self.startDate = startDateStr
            self.endDate = startDateStr
            
        case .yesterday:
            if let sDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) {
                let startDateStr = Utilize.getDateStringWithFormate(date: sDate)
                self.startDate = startDateStr
            }
            if let eDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) {
                let endDateStr = Utilize.getDateStringWithFormate(date: eDate)
                self.endDate = endDateStr
            }
            
        case .lastWeek:
            if let sDate = Calendar.current.date(byAdding: .day, value: -7, to: Date()) {
                self.startDate = (Utilize.getDateStringWithFormateUTC(date: sDate))
            }
            let eDate = Date()
            let endDateStr = Utilize.getDateStringWithFormate(date: eDate)
            self.endDate = endDateStr
        case .customDate, .last30Days:
            print("Nothing to do")
        }
        lastSelectedFilter[.today] = .init(id: "0", name: "dateButtonTitle", sDate: startDate, eDate: endDate, index: 0)
    }
    
    // MARK: - Helpers
    func getDataWithFilterDetails() {
        //        lblFilterCount.text = "\(lastSelectedFilter.count)"
        
        var gameId: String = ""
        var tableNo: String = ""
        var status: String = ""
        var currency: String = ""
        //                self.isLoadMoreData = false
        
        for (type, value) in lastSelectedFilter {
            if value.index != -1 { // -1 means All Data (Do not pass anything in API)
                switch type {
                case .today:
                    startDate = value.sDate
                    endDate = value.eDate
                    print("today value.index: \(value.index)")
                    //                            setStartEndDateForBet(index: value.index, isFromFilter: true)
                    
                case .game:
                    gameId = value.id
                case .table:
                    tableNo = value.name
                case .status:
                    status = value.id
                case .currency:
                    currency = value.name
                }
            }
        }
        
        var reqParam = RequestGetRecord()
        reqParam.pageSize = Constants.pageSize
        reqParam.currentPage = currentPage
        reqParam.startDate = startDate + Utilize.prefixStartTime
        reqParam.endDate = endDate + Utilize.prefixEndTime
        reqParam.gameId = gameId
        reqParam.tableNo = tableNo
        reqParam.status = status
        reqParam.secondCurrency = currency
        
        gameRoomVM.getRecordList(data: reqParam) { isFinish in
            print("isFinishisFinishisFinish: \(isFinish)")
            isLoadingMore = false
        }
    }
}

// MARK: - cell view
struct BettingRecordCellView: View {
    var record: PageResultData
    
    var body: some View {
        HStack(spacing: 4) {
            VStack(alignment: .leading, spacing: 8) {
                // Settlement Time
                HStack {
                    Text("Settlement Time".localizable)
                        .foregroundColor(.commonDarkGray)
                        .font(.roboto(size: 10))
                    Text("\(record.betTime ?? "-")")
                        .foregroundColor(.white)
                        .font(.roboto(size: 10))
                    Spacer()
                    if let winLoseAmount = record.winLossMoney {
                        let gameStatus = getIsWin(amount: winLoseAmount)
                        Spacer()
                        Text("\(gameStatus.0)")
                            .foregroundColor(.white)
                            .font(.roboto(size: 10))
                            .frame(width: 40, height: 16)
                            .background(gameStatus.1)
                            .cornerRadius(4)
                    }
                }
                HStack {
                    // Game Name
                    Text(record.gameName?.capitalizingFirstLetter() ?? "")
                        .font(.robotoBold(size: 16))
                        .foregroundColor(Color(hex: "00AAE7"))
                    Spacer()
                    if let winLoseAmount = record.winLossMoney {
                        HStack {
                            Spacer()
                            Text("Win or lose".localizable)
                                .foregroundColor(.commonDarkGray)
                                .font(.roboto(size: 10))
                            Text("\(winLoseAmount.afterDecimal2Digit)")
                                .foregroundColor(getIsWin(amount: winLoseAmount).1)
                                .font(.robotoBold(size: 16))
                        }
                    }
                }
                HStack {
                    // Table Name
                    Text("\(record.tableNo?.capitalizingFirstLetter() ?? "") - \(record.bootNo ?? "") - \(record.roundNo ?? "")")
                        .font(.roboto(size: 10))
                        .foregroundColor(Color(hex: "A8CF45"))
                    Spacer()
                    Text("Bet Amount".localizable)
                        .foregroundColor(.commonDarkGray)
                        .font(.roboto(size: 10))
                    Text("\((record.betMoney ?? 0.0).afterDecimal2Digit)")
                        .font(.robotoBold(size: 16))
                        .foregroundColor(.white)
                }
            }
            Image("roundedArrow")
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .padding(10)
        }
        .padding()
        .background(Color.gray.opacity(0.2))
        .cornerRadius(10)
    }
    
    enum GameStatus {
        case win
        case lose
        case tie
    }
    
    private func getIsWin(amount: Double) -> (String, Color) {
        if amount == 0.0 {
            return ("DRAW".localizable, Color(hex: "727376"))
        } else if amount > 0.0 {
            return ("WIN".localizable, Color(hex: "A8CF45"))
        } else if amount < 0.0 {
            return ("LOSE".localizable, Color(hex: "EB3236"))
        }
        return ("LOSE".localizable, Color(hex: "EB3236"))
    }
}
