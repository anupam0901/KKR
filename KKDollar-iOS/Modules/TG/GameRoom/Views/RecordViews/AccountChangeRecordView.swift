//
//  AccountChangeRecordView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 02/07/25.
//

import SwiftUI

struct AccountChangeRecordView: View {
    @EnvironmentObject var gameRoomVM: GameRoomViewModel
    @State var currentPage = 0
    @State var strStartDate = ""
    @State var strEndDate = ""
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var showCalendar: Bool = false

    @State private var isLoadingMore = false
    @State private var showDatePicker = false
    @State private var selectedDayFromMenu: DateSelectedType = .today
    
    @State private var menuItem = ["Today".localizable,
                                   "Yesterday".localizable,
                                   "Last 7 days".localizable,
                                   "Last 30 days".localizable]
    @State private var lastMenuIndex: Int = 0
    @State private var showingPickerFor: PickerType?

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                // Date selection view
                CommonActionView(
                    selectedDayFromMenu: selectedDayFromMenu,
                    buttons: [
                        .button(title: strStartDate),
                        .button(title: strEndDate),
                        .menu(title: menuItem[lastMenuIndex], items: menuItem)
                    ],
                    onButtonTap: { index in
                        print("onButtonTap showingPickerIndex :\(index)")
                        showingPickerFor = index == 0 ? .start : .end
                        showCalendar = true
                    },
                    onMenuSelect: { _, value in
                        guard let idx = menuItem.firstIndex(where: {$0 == value}) else {
                            return
                        }
                        if lastMenuIndex == idx {
                            print("last and current index are same")
                            return
                        }
                        lastMenuIndex = idx
                        switch idx {
                        case 0:
                            print("Today")
                            selectedDayFromMenu = .today
                        case 1:
                            print("yesterday")
                            selectedDayFromMenu = .yesterday
                        case 2:
                            print("lastWeek")
                            selectedDayFromMenu = .lastWeek
                        case 3:
                            print("last30Days")
                            selectedDayFromMenu = .last30Days
                        default:
                            print("not in range")
                        }
                        setStartEndDateForAccount(dateType: selectedDayFromMenu)
                        currentPage = 0
                        getAccountRecords()
                    }
                )
                .padding(.horizontal, 12)
                .padding(.bottom, 10)
                // Table Header
                HStack {
                    Text("Time".localizable).frame(maxWidth: .infinity, alignment: .center)
                    Text("Type".localizable).frame(maxWidth: .infinity, alignment: .center)
                    Text("Pre-transaction balance".localizable).frame(maxWidth: .infinity, alignment: .center)
                    Text("Post-transaction balance".localizable).frame(maxWidth: .infinity, alignment: .center)
                }
                .font(.roboto(size: 10))
                .padding(8)
                .background(Color.black)
                .padding(.horizontal, 12)

                // Table Rows
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(gameRoomVM.moneyChangeList.enumerated()), id: \.offset) { index, item in
                            HStack(spacing: 0) {
                                Text("\(item.createTime ?? "")").frame(maxWidth: .infinity, alignment: .leading)
                                    .foregroundColor(.white)
                                Text("\(item.orderTypeName ?? "")").frame(maxWidth: .infinity, alignment: .center)
                                    .foregroundColor(.white)
                                Text("\((item.money ?? 0.0).afterDecimal2Digit)").frame(maxWidth: .infinity, alignment: .center)
                                    .foregroundColor(.white)
                                Text("\((item.afterMoney ?? 0.0).afterDecimal2Digit)").frame(maxWidth: .infinity, alignment: .center)
                                    .foregroundColor(.white)
                            }
                            .font(.roboto(size: 10))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 12)
                            .background(index % 2 == 0 ? Color(hex: "323232") : Color(hex: "282828"))
                            .onAppear {
                                if index == gameRoomVM.moneyChangeList.count - 1 {
                                    if gameRoomVM.recordMoneyListResponse?.datas?.count ?? 0 > gameRoomVM.moneyChangeList.count {
                                        loadMoreDataIfNeeded()
                                    }
                                }
                            }
                        }
                        if isLoadingMore {
                            ProgressView().padding()
                        }
                    }
                }
                .padding(.horizontal, 12)
                if gameRoomVM.moneyChangeList.isEmpty && isLoadingMore == false {
                    DataView(isEmpty: true, content: {})
                                        .padding(.bottom, UIScreen.screenHeight/4)
                }
            }
            .background(Color.sheetsBg)
        }
        .fullScreenCover(isPresented: $showCalendar) {
            CustomDateRangePicker(isPresent: $showCalendar,
                                  getStartDate: strStartDate + Utilize.prefixStartTime,
                                  getEndDate: strEndDate + Utilize.prefixEndTime) { start, end in
               
                if let sDate = start.components(separatedBy: " ").first {
                    self.strStartDate = sDate
                    print("start Date only: \(sDate)")
                }
                if let eDate = end.components(separatedBy: " ").first {
                    self.strEndDate = eDate
                    print("end Date only: \(eDate)")
                }
                self.getAccountRecords()
            }
        }
        .onAppear {
            strStartDate = Utilize.getDateStringWithFormate(date: Date())
            strEndDate = Utilize.getDateStringWithFormate(date: Date())
            self.getAccountRecords()
        }
    }
    func setStartEndDateForAccount(dateType: DateSelectedType) {
        switch dateType {
        case .today:
            let startDateStr = Utilize.getDateStringWithFormate(date: Date())
            self.strStartDate = startDateStr
            self.strEndDate = startDateStr
        case .yesterday:
            if let sDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) {
                self.strStartDate = Utilize.getDateStringWithFormate(date: sDate)
            }
            if let eDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) {
                self.strEndDate = Utilize.getDateStringWithFormate(date: eDate)
            }

        case .lastWeek:
            if let sDate = Calendar.current.date(byAdding: .day, value: -6, to: Date()) {
                self.strStartDate = (Utilize.getDateStringWithFormateUTC(date: sDate))
            }
            self.strEndDate = Utilize.getDateStringWithFormate(date: Date())
            
        case .last30Days:
            if let sDate = Calendar.current.date(byAdding: .day, value: -30, to: Date()) {
                self.strStartDate = (Utilize.getDateStringWithFormateUTC(date: sDate))
            }
            self.strEndDate = Utilize.getDateStringWithFormate(date: Date())

        case .customDate:
            print("Nothing to do")
        }
    }
    
    private func getAccountRecords() {
        // Reset when view visible
        currentPage = 0 // set 0 because below function do + 1
        gameRoomVM.moneyChangeList.removeAll()
        loadMoreDataIfNeeded()
    }
    
    private func loadMoreDataIfNeeded() {
        guard !isLoadingMore else { return }
        isLoadingMore = true
        currentPage += 1
        print("02 \(Date()) AccountChangeRecordView currentPage: \(currentPage)")
        gameRoomVM.getChangeMoneyList(pageSize: Constants.pageSize,
                                      currentPage: currentPage,
                                      startDate: strStartDate + Utilize.prefixStartTime,
                                      endDate: strEndDate + Utilize.prefixEndTime) { isSuccess in
            isLoadingMore = false
            print("AccountChangeRecordView Loaded more: \(isSuccess) \(gameRoomVM.moneyChangeList.count)")
        }
    }
}

enum ButtonType: Identifiable {
    case button(title: String)
    case menu(title: String, items: [String])
        var id: UUID { UUID() }
}
