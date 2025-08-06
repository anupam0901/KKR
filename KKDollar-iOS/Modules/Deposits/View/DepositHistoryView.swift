//
//  DepositHistoryView.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 6/9/23.
//

import SwiftUI

struct DepositHistoryView: View {
    @StateObject var viewModel = DepositViewModel()
    let queryStatus = [mobileAll, mobilePending, mobileSuccessfully, mobileDeclined]
    let queryDate = [mobileAll, mobileToday, mobileYesterday, mobilePreviousThreeDays, mobileThisWeek, mobileLastWeek, mobileThisMonth, mobileLastMonth]
    let tableColumn = [mobileTime, mobileAmount, mobileStatus]
    @State var queryStatusIndex: Int = 0
    @State var queryDateIndex: Int = 0
    @State var showActionSheet: Bool = false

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
                
                HStack(alignment: .center, spacing: 0) {
                    ForEach(0..<queryStatus.count, id: \.self) { i in
                        CustomButton(
                            title: queryStatus[i].localizable,
                            textColor: viewModel.queryStatusIndex == i ? .white : .gray,
                            lineLimit: 1,
                            height: 46,
                            radius: 30,
                            bgColor: viewModel.queryStatusIndex == i ? .main : .clear
                        ) {
                            viewModel.isLoadingHistory = true
                            viewModel.queryStatusIndex = i
                            viewModel.depositHistoryList = []
                            pageNum = 1
                            viewModel.getDepositHistory(pageNum: pageNum) {
                                viewModel.isLoadingHistory = false
                            }
                        }
                    }
                }
                
                if viewModel.isLoadingHistory {
                    TableViewShimmer(tableColumn: tableColumn)
                } else {
                    HStack {
                        ForEach(0..<tableColumn.count, id: \.self) { i in
                            CustomText(tableColumn[i].localizable, align: .center)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 45)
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
                                if !viewModel.depositHistoryList.isEmpty {
                                    LazyVStack(spacing: 0) {
                                        ForEach(0..<viewModel.depositHistoryList.count, id: \.self) { i in
                                            let amount = Utilize.formatToCurrency(Double(viewModel.depositHistoryList[i].amount ?? 0))
                                            HStack {
                                                CustomText(viewModel.depositHistoryList[i].createdTime ?? "-", align: .center)
                                                    .frame(maxWidth: .infinity).padding(.leading, 3)
                                                CustomText("\(amount)", align: .center)
                                                    .frame(maxWidth: .infinity)
                                                CustomText(viewModel.depositHistoryList[i].orderStatus ?? "-", align: .center)
                                                    .frame(maxWidth: .infinity).padding(.trailing, 3)
                                            }
                                            .frame(height: 45)
                                            .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                            .onAppear {
                                                if pageNum*Constants.pageSize < viewModel.depositHistoryCount {
                                                    if !viewModel.depositHistoryList.isEmpty {
                                                        if viewModel.depositHistoryList[i].id == viewModel.depositHistoryList.last?.id, !isPaginating {
                                                            isPaginating = true
                                                            pageNum += 1
                                                            DispatchQueue.main.async {
                                                                viewModel.getDepositHistory(pageNum: pageNum) {
                                                                    isPaginating = false
                                                                    withAnimation {
                                                                        proxy.scrollTo(viewModel.depositHistoryList.last?.id, anchor: .bottom)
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
                                            } else if pageNum*Constants.pageSize >= viewModel.depositHistoryCount {
                                                HStack(spacing: 15) {
                                                    Spacer()
                                                    CustomText(mobileNoMoreData.localizable, font: .interRegular(size: 14))
                                                    Spacer()
                                                }
                                                .padding(Dimens.mediumPadding)
                                            }
                                        }
                                        .background(viewModel.depositHistoryCount % 2 == 0 ? Color.zebra2 : Color.zebra1)
                                    }
                                }
                            }
                            .overlay(
                                RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                    .stroke(Color.textFieldBorder, lineWidth: 1)
                            )
                            .cornerRadius(Dimens.cornerRadius)
                            .padding(.bottom, 16)
                            
                            if viewModel.depositHistoryList.isEmpty {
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
                            viewModel.isLoadingHistory = true
                            viewModel.depositHistoryList = []
                            pageNum = 1
                            viewModel.getDepositHistory(pageNum: pageNum) {
                                viewModel.isLoadingHistory = false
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
        .titleNav(title: mobileDepositHistory.localizable)
        .overlay(
            SearchDropDown(showActionSheet: $showActionSheet, queryDateIndex: $queryDateIndex, queryList: queryDate) {
                viewModel.isLoadingHistory = true
                viewModel.getDates(index: queryDateIndex)
                viewModel.depositHistoryList = []
                pageNum = 1
                viewModel.getDepositHistory(pageNum: pageNum) {
                    viewModel.isLoadingHistory = false
                }
            }
        )
        .onAppear {
            viewModel.isLoadingHistory = true
            viewModel.getDepositHistory(pageNum: 1) {
                viewModel.isLoadingHistory = false
            }
            
        }
    }
}
