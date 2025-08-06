//
//  RecordsFilterScreen.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 09/07/25.
//

import SwiftUI

enum FilterType {
    case today, game, table, status, currency
}
// swiftlint:disable type_body_length
struct RecordsFilterScreen: View {
    @EnvironmentObject var gameRoomVM: GameRoomViewModel
    @Environment(\.presentationMode) var presentationMode
    
    let secondCurrency: String
    @State var lastSelectedFilter: [FilterType: GameFilterListInfo]
    @State var selectedDayFromMenu: DateSelectedType
    @State var selectedIndex = 0
    var onTapConfirm: (([FilterType: GameFilterListInfo], DateSelectedType) -> Void)?
    
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var selectedToday = false
    @State var strStartDate = ""
    @State var strEndDate = ""
    @State var dateButtonTitle = ""
    
    // Dropdown selections
    let titleAllGame = "All Games".localizable
    let titleAllTable = "All Tables".localizable
    let titleAllStatus = "All Status".localizable
    
    @State private var selectedGame = "All Games".localizable
    @State private var selectedTable = "All Tables".localizable
    @State private var selectedStatus = "All Status".localizable
    @State private var selectedCurrency = ""
    
    @State var filterType: FilterType = .today
    @State var filterData: [GameFilterListInfo] = []
    
    @State private var menuItem = ["Today".localizable,
                                   "Yesterday".localizable,
                                   "Last 7 days".localizable,
                                   "Last 30 days".localizable]
    @State private var lastMenuIndex: Int = 0
    @State private var showingPickerFor: PickerType?
    @State private var showCalendar: Bool = false
    @State var showSheet: Bool = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                // Header
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }, label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                    })
                    Spacer()
                    CustomText("Filter".localizable, textColor: .gameRoomGold, font: .interBold(size: 18))
                    
                    Spacer()
                    Button(action: {
                        // Reset all
                        setButtonDefaultTitle()
                    }, label: {
                        CustomText("Reset".localizable, textColor: .white, font: .interRegular(size: 18))
                    })
                    .foregroundColor(.white)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 8)
                .overlay(Rectangle().frame(height: 1).foregroundColor(Color.gameRoomGold), alignment: .bottom)
                VStack(alignment: .leading, spacing: 12) {
                    CustomText("Date".localizable,
                               textColor: Color.gameRoomGold,
                               font: .interBold(size: 18))
                    .padding(.horizontal, 12)
                    CommonActionView(
                        selectedDayFromMenu: selectedDayFromMenu,
                        buttons: [
                            .button(title: strStartDate),
                            .button(title: strEndDate),
                            .menu(title: dateButtonTitle, items: menuItem)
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
                            dateButtonTitle = value
                            switch idx {
                            case 0:
                                selectedDayFromMenu = .today
                            case 1:
                                selectedDayFromMenu = .yesterday
                            case 2:
                                selectedDayFromMenu = .lastWeek
                            case 3:
                                selectedDayFromMenu = .last30Days
                            default:
                                print("not in range")
                            }
                            setStartEndDateForAccount(dateType: selectedDayFromMenu)
                        }
                    )
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
                }
                VStack(alignment: .leading, spacing: 16) {
                    
                    CustomText("Game Table".localizable,
                               textColor: Color.gameRoomGold,
                               font: .interMedium(size: 20))
                    
                    // Dropdown Buttons
                    VStack(spacing: 12) {
                        
                        HStack(spacing: 12) {
                            sheetButtonView(title: selectedGame) {
                                getGameNameForFilter()
                            }
                            sheetButtonView(title: selectedTable) {
                                getTableNoForFilter()
                            }
                            sheetButtonView(title: selectedStatus) {
                                var arr: [GameFilterListInfo] = []
                                arr.append(.init(id: "-1", name: titleAllStatus))
                                arr.append(.init(id: "0", name: "Unsettled".localizable))
                                arr.append(.init(id: "1", name: "WIN".localizable))
                                arr.append(.init(id: "2", name: "Loss".localizable))
                                arr.append(.init(id: "3", name: "DRAW".localizable))
                                self.openBottomSheet(type: .status, list: arr, selected: selectedStatus)
                            }
                        }
                        .frame(height: 44)
                        
                        HStack(spacing: 12) {
                            sheetButtonView(title: selectedCurrency) {
                                getCurrencyForFilter()
                            }.frame(maxWidth: .infinity)
                            Color.clear.frame(maxWidth: .infinity) // Fills 2nd column
                            Color.clear.frame(maxWidth: .infinity) // Fills 3rd column
                        }
                        .frame(height: 44)
                    }
                }
                .padding()
                
                Spacer()
                
                Button(action: {
                    print("Confirmed")
//                    lastSelectedFilter[.today] = GameFilterListInfo(id: "-1", name: "Custom".localizable, sDate: strStartDate, eDate: strEndDate, index: 4)
                    onTapConfirm?(lastSelectedFilter, selectedDayFromMenu)
                    presentationMode.wrappedValue.dismiss()
                }, label: {
                    CustomText("Confirm".localizable,
                               textColor: Color.black,
                               font: .interBold(size: 14))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gameRoomGold)
                        .cornerRadius(10)
                })
                .padding()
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
                    dateButtonTitle = "Custom".localizable
                    lastSelectedFilter[.today] = GameFilterListInfo(id: "-1", name: "Custom".localizable, sDate: strStartDate, eDate: strEndDate, index: 4)
                }
            }
            .background(Color.sheetsBg)
            .onAppear {
                print("02 lastSelectedFilter : \(lastSelectedFilter.count)")
                
                for (type, value) in lastSelectedFilter {
                    switch type {
                    case .today:
                        print("date Id value.id", value.id)
                        if value.sDate.count > 0 {
                            strStartDate = value.sDate
                        }
                        if value.eDate.count > 0 {
                            strEndDate = value.eDate
                        }
                    case .game:
                        selectedGame = value.name
                        
                    case .table:
                        selectedTable = value.name
                        
                    case .status:
                        selectedStatus = value.name

                    case .currency:
                        selectedCurrency = value.name
                    }
                }
            }
        }
    }
    
    func setButtonDefaultTitle() {
        dateButtonTitle = menuItem[selectedIndex]
        strStartDate = Utilize.getDateStringWithFormate(date: Date())
        strEndDate = Utilize.getDateStringWithFormate(date: Date())
        selectedGame = titleAllGame
        selectedTable = titleAllTable
        selectedStatus = titleAllStatus
        
        lastSelectedFilter[.today] = .init(id: "", name: "", sDate: strStartDate, eDate: strEndDate)
        lastSelectedFilter[.game] = .init(id: "-1", name: titleAllGame)
        lastSelectedFilter[.table] = .init(id: "-1", name: titleAllTable)
        lastSelectedFilter[.status] = .init(id: "-1", name: titleAllStatus, index: 0)
        if let currency = lastSelectedFilter[.currency]?.name {
            selectedCurrency = currency
            print("02 lastSelectedFilter tblCurrency: \(currency)")
        } else {
            selectedCurrency = secondCurrency.isEmpty ? UserPreference.shared.getUserCurrencyCode() : secondCurrency
            lastSelectedFilter[.currency] = .init(id: "0", name: selectedCurrency, index: 0)
        }
    }
    // MARK: - Components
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
        print("xxxxx----- strStartDate: \(strStartDate) strEndDate: \(strEndDate)")
    }
    func sheetButtonView(title: String, onTapAction: @escaping () -> Void) -> some View {
        Button(action: {
            onTapAction()
        }, label: {
            ZStack {
                HStack {
                    Spacer()
                    CustomText(title,
                               textColor: .white,
                               font: .interMedium(size: 12),
                               align: .center)
                    .padding(.trailing, 10)
                    Spacer()
                }
                
                HStack {
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 5)
            .frame(height: 44)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.gameRoomGold, lineWidth: 1)
            )
        })
        .sheet(isPresented: $showSheet) {
            if #available(iOS 16.0, *) {
                GameSelectionSheet(filterType: filterType, options: $filterData, selectedIndex: $selectedIndex, onConfirmTap: { type, data in
                    self.updateFilterData(type: type, data: data)
                })
                .presentationDetents([.medium])
                .background(Color.black)
            } else {
                // Fallback on earlier versions
                GameSelectionSheet(filterType: filterType, options: $filterData, selectedIndex: $selectedIndex, onConfirmTap: { type, data in
                    self.updateFilterData(type: type, data: data)
                })
                .background(Color.black)
            }
        }
    }
    
    func updateFilterData(type: FilterType, data: GameFilterListInfo) {
        print("01 Dfdsfsdfsd type:\(type) :\(data)")
        lastSelectedFilter[filterType] = data
        
        let item = data.name
        switch filterType {
        case .today:
            
            //            todayButton.setTitle(item, for: .normal)
            //            let index: Int = Int(data.id) ?? 0
            //            setStartEndDate(index: index)
            //            filerSelectionData[.today]?.index = index
            print("Today")
        case .game:
            self.selectedGame = item
            // reset table
            self.selectedTable = titleAllTable
            lastSelectedFilter.removeValue(forKey: .table)
        case .table:
            self.selectedTable = item
        case .status:
            self.selectedStatus = item
        case .currency:
            self.selectedCurrency = item
        }
        print("01 Dfdsfsdfsd lastSelectedFilter:\(lastSelectedFilter)")
    }
    func getGameNameForFilter() {
        var tempList: [GameFilterListInfo] = []
        gameRoomVM.getGameNameListFromAPI { isFinish, list in
            print("getGameNameListFromAPI isFinish: \(isFinish) list: \(list)")
            if isFinish, !list.isEmpty {
                tempList = [.init(id: "-1", name: titleAllGame)]
                tempList.append(contentsOf: list)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: {
                    self.openBottomSheet(type: .game, list: tempList, selected: selectedGame)
                })
            } else {
                print("No data received — not opening sheet")
            }
        }
    }
    func getTableNoForFilter() {
        var tempList: [GameFilterListInfo] = []
        var gameId: String  = ""
        if lastSelectedFilter[.game]?.id != "-1" { // -1 means all so no need to pass id
            gameId = lastSelectedFilter[.game]?.id ?? ""
        }
        gameRoomVM.getTableNumberFromAPI(gameId: gameId, completion: { isFinish, list in
            print("getTableNumberFromAPI isFinish: \(isFinish) list: \(list)")
            if isFinish, !list.isEmpty {
                tempList = [.init(id: "-1", name: titleAllTable)]
                tempList.append(contentsOf: list)
                DispatchQueue.main.async {
                    self.openBottomSheet(type: .table, list: tempList, selected: selectedTable)
                }
            } else {
                print("No data received — not opening sheet")
            }
        })
    }
    func getCurrencyForFilter() {
        gameRoomVM.getCurrencyFromAPI(completion: { isFinish, list in
            print("getCurrencyFromAPI isFinish: \(isFinish) list: \(list)")
            if isFinish, !list.isEmpty {
                DispatchQueue.main.async {
                    self.openBottomSheet(type: .currency, list: list, selected: selectedCurrency)
                }
            } else {
                print("No data received — not opening sheet")
            }
        })
    }
    func openBottomSheet(type: FilterType, list: [GameFilterListInfo], selected: String) {
        self.filterType = type
        self.filterData = list
        self.selectedIndex = list.firstIndex(where: {$0.name == selected}) ?? 0
        self.showSheet = true
    }
    
    func datePickerField(_ label: String, selection: Binding<Date>) -> some View {
        DatePicker("", selection: selection, displayedComponents: .date)
            .labelsHidden()
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.gameRoomGold, lineWidth: 1)
            )
    }
}
struct GameSelectionSheet: View {
    let filterType: FilterType
    @Environment(\.dismiss) var dismiss
    @Binding var options: [GameFilterListInfo]
    @Binding var selectedIndex: Int
    
    var onConfirmTap: (_ filterType: FilterType, _ data: GameFilterListInfo) -> Void?
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: {
                    dismiss()
                }, label: {
                    Image(systemName: "xmark.circle.fill")
                        .resizable()
                        .foregroundColor(Color.gameRoomGold)
                        .frame(width: 30, height: 30)
                        .padding()
                })
                Spacer()
                CustomText(getTitle(), textColor: .gameRoomGold, font: .interBold(size: 18))
                
                Spacer()
                Button(action: {
                    onConfirmTap(filterType, options[selectedIndex])
                    dismiss()
                }, label: {
                    CustomText("Done".localizable,
                               textColor: .gameRoomGold,
                               font: .interRegular(size: 18))
                    .padding()
                })
            }
            .padding(.horizontal, 8)
            Divider().background(Color.gameRoomGold)
            
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                        Button(action: {
                            selectedIndex = index
                        }, label: {
                            VStack(spacing: 0) {
                                CustomText(option.name,
                                           textColor: index == selectedIndex ? .black: .white,
                                           font: index == selectedIndex ? .interBold(size: 18) : .interRegular(size: 18))
                                .frame(height: 40)
                                .frame(maxWidth: .infinity)
                            }
                            .background {
                                Group {
                                    if index == selectedIndex {
                                        LinearGradient(
                                            gradient: Gradient(stops: [
                                                .init(color: Color.black, location: 0.0),
                                                .init(color: Color.gameRoomGold, location: 0.5),
                                                .init(color: Color.black, location: 1.0)
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    } else {
                                        Color.clear
                                    }
                                }
                            }
                        })
                        .buttonStyle(PlainButtonStyle())
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 12)
            Spacer()
        }
        .background(Color(hex: "212120"))
    }
    
    private func getTitle() -> String {
        switch filterType {
        case .today:
            return "Time".localizable
        case .game:
            return "Game".localizable
        case .table:
            return "Table No.".localizable
        case .status:
            return "Status".localizable
        case .currency:
            return "Currency".localizable
        }
    }
}
