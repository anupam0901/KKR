//
//  TurnOverHistoryView.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 18/9/23.
//

import SwiftUI

struct TurnOverHistoryView: View {
    @StateObject var viewModel = TurnOverViewModel()
    let queryDate = [mobileAll, mobileToday, mobileYesterday, mobilePreviousThreeDays, mobileThisWeek, mobileLastWeek, mobileThisMonth, mobileLastMonth]
    let tableColumn = [mobileTime, mobileStatus, mobileAmount, mobileRollingRequired, mobileCumulativeRolling]
    @State var queryDateIndex: Int = 0
    @State var showActionSheet: Bool = false
    @State var currentTime: String = ""

    @State private var isPaginating: Bool = false
    @State private var pageNum: Int = 1
    @State private var gotoTop: Bool = false
    @State private var scrollOffset: CGFloat = 0
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
            VStack {
                DropDownButton(showDropdown: $showActionSheet, selected: queryDate[queryDateIndex].localizable)
                
                if viewModel.isLoading {
                    TableViewShimmer(tableColumn: tableColumn)
                } else {
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(0..<tableColumn.count, id: \.self) { i in
                                CustomText(tableColumn[i].localizable, align: .center)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: 45)
                        .frame(width: tableColumn.count > 4 ? 5 * (80 + 16) : nil, alignment: .leading)
                        .background(Color.zebra1)
                        .overlay(
                            RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                .stroke(Color.textFieldBorder, lineWidth: 1)
                                .frame(height: 45)
                        )
                        .cornerRadius(Dimens.cornerRadius)
                        
                        ScrollViewReader { proxy in
                            ScrollView(showsIndicators: false) {
                                VStack(spacing: 0) {
                                    GeometryReader { geo in
                                        Color.clear
                                            .onChange(of: geo.frame(in: .global).minY) { offset in
                                                withAnimation {
                                                    scrollOffset = offset
                                                }
                                            }
                                    }
                                    .frame(height: 0)
                                    if !viewModel.turnOverRecords.isEmpty {
                                        LazyVStack(spacing: 0) {
                                            ForEach(0..<viewModel.turnOverRecords.count, id: \.self) { i in
                                                let amount = Utilize.formatToCurrency(Double(viewModel.turnOverRecords[i].orderMoney ?? 0.0))
                                                let rollingReq = Utilize.formatToCurrency(viewModel.turnOverRecords[i].codeNum ?? 0.00)
                                                let cumulitiveRolling = Utilize.formatToCurrency(viewModel.turnOverRecords[i].codeNums ?? 0.00)
                                                HStack {
                                                    CustomText(viewModel.turnOverRecords[i].date ?? "-", align: .center)
                                                        .frame(maxWidth: .infinity).padding(.leading, 3)
                                                  
                                                    CustomText(viewModel.turnOverRecords[i].remitType ?? "-", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                    CustomText("\(amount)", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                    CustomText("\(rollingReq)", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                    CustomText("\(cumulitiveRolling)", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                }
                                                .frame(height: 45)
                                                .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                                .onAppear {
                                                    if pageNum*Constants.pageSize < viewModel.turnOverCount {
                                                        if !viewModel.turnOverRecords.isEmpty {
                                                            if viewModel.turnOverRecords[i].id == viewModel.turnOverRecords.last?.id, !isPaginating {
                                                                isPaginating = true
                                                                pageNum += 1
                                                                DispatchQueue.main.async {
                                                                    viewModel.getTurnOverHistory(pageNum: pageNum) {
                                                                        isPaginating = false
                                                                        withAnimation {
                                                                            proxy.scrollTo(viewModel.turnOverRecords.last?.id, anchor: .bottom)
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                            
                                            Group {
                                                if isPaginating {
                                                    HStack(spacing: 15) {
                                                        Spacer()
                                                        ProgressView()
                                                        CustomText("\(mobileLoading.localizable)...", font: .interRegular(size: 14))
                                                        Spacer()
                                                    }
                                                    .padding(Dimens.mediumPadding)
                                                } else if pageNum*Constants.pageSize >= viewModel.turnOverCount {
                                                    HStack(spacing: 15) {
                                                        Spacer()
                                                        CustomText(mobileNoMoreData.localizable, font: .interRegular(size: 14))
                                                        Spacer()
                                                    }
                                                    .padding(Dimens.mediumPadding)
                                                }
                                            }
                                            .background(viewModel.turnOverCount % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                        }
                                    }
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                        .stroke(Color.textFieldBorder, lineWidth: 1)
                                )
                                .cornerRadius(Dimens.cornerRadius)
                                
                                if viewModel.turnOverRecords.isEmpty {
                                    DataView(isEmpty: true, content: {})
                                        .padding(.top, UIScreen.screenHeight/5)
                                }
                            }
                            .onChange(of: gotoTop) { _ in
                                withAnimation {
                                    proxy.scrollTo(0, anchor: .top)
                                    gotoTop = false
                                }
                            }
                            .refreshable {
                                viewModel.isLoading = true
                                viewModel.turnOverRecords = []
                                pageNum = 1
                                viewModel.getTurnOverHistory(pageNum: pageNum) {
                                    viewModel.isLoading = false
                                }
                            }
                        }
                    }
                }
            }
            .padding([.horizontal, .top], Dimens.largePadding)
            
            CircleButton(action: {
                gotoTop = true
            }, isShow: scrollOffset < -200)
        }
        .onAppear {
            viewModel.isLoading = true
            viewModel.getTurnOverHistory(pageNum: pageNum) {
                viewModel.isLoading = false
            }
        }
        .overlay(
            SearchDropDown(showActionSheet: $showActionSheet, queryDateIndex: $queryDateIndex, queryList: queryDate, onClick: {
                viewModel.isLoading = true
                viewModel.turnOverRecords = []
                pageNum = 1
                viewModel.getDates(index: queryDateIndex)
                viewModel.getTurnOverHistory(pageNum: pageNum) {
                    viewModel.isLoading = false
                }
            })
        )
        .titleNav(title: mobileTurnoverHistory.localizable)
    }
}
