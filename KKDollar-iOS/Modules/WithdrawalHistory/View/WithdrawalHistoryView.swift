//
//  WithdrawalHistoryView.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 19/9/23.
//
import SwiftUI

struct WithdrawalHistoryView: View {
    @StateObject var viewModel = WithdrawalHistoryViewModel()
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
                            viewModel.queryStatusIndex = i
                            viewModel.withdrawalHistory = []
                            viewModel.isLoading = true
                            pageNum = 1
                            viewModel.getWithdrawalHistory(pageNum: pageNum) {
                                viewModel.isLoading = false
                            }
                        }
                    }
                }
                
                if viewModel.isLoading {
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
                                    if !viewModel.withdrawalHistory.isEmpty {
                                        LazyVStack(spacing: 0) {
                                            ForEach(0..<viewModel.withdrawalHistory.count, id: \.self) { i in
                                                let amount = Utilize.formatToCurrency(viewModel.withdrawalHistory[i].amount ?? 0.0)
                                                HStack {
                                                    CustomText(viewModel.withdrawalHistory[i].createdTime ?? "-", align: .center)
                                                        .frame(maxWidth: .infinity).padding(.leading, 3)
                                                    CustomText("\(amount)", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                    CustomText(viewModel.withdrawalHistory[i].orderStatus ?? "-", align: .center)
                                                        .frame(maxWidth: .infinity).padding(.trailing, 3)
                                                }
                                                .frame(height: 45)
                                                .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                                .onAppear {
                                                    if pageNum*Constants.pageSize < viewModel.withdrawalHistoryCount {
                                                        if !viewModel.withdrawalHistory.isEmpty {
                                                            if viewModel.withdrawalHistory[i].id == viewModel.withdrawalHistory.last?.id, !isPaginating {
                                                                isPaginating = true
                                                                pageNum += 1
                                                                DispatchQueue.main.async {
                                                                    viewModel.getWithdrawalHistory(pageNum: pageNum) {
                                                                        isPaginating = false
                                                                        withAnimation {
                                                                            proxy.scrollTo(viewModel.withdrawalHistory.last?.id, anchor: .bottom)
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
                                                } else if pageNum*Constants.pageSize >= viewModel.withdrawalHistoryCount {
                                                    HStack(spacing: 15) {
                                                        Spacer()
                                                        CustomText(mobileNoMoreData.localizable, font: .interRegular(size: 14))
                                                        Spacer()
                                                    }
                                                    .padding(Dimens.mediumPadding)
                                                }
                                            }
                                            .background(viewModel.withdrawalHistoryCount % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                        }
                                    }
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                        .stroke(Color.textFieldBorder, lineWidth: 1)
                                )
                                .cornerRadius(Dimens.cornerRadius)
                                
                                if viewModel.withdrawalHistory.isEmpty {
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
                                pageNum = 1
                                viewModel.withdrawalHistory = []
                                viewModel.getWithdrawalHistory(pageNum: pageNum) {
                                    viewModel.isLoading = false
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
            viewModel.getWithdrawalHistory(pageNum: pageNum) {
                viewModel.isLoading = false
            }
        }
        .overlay(
            SearchDropDown(showActionSheet: $showActionSheet, queryDateIndex: $queryDateIndex, queryList: queryDate) {
                viewModel.isLoading = true
                pageNum = 1
                viewModel.withdrawalHistory = []
                viewModel.getDates(index: queryDateIndex)
                viewModel.getWithdrawalHistory(pageNum: pageNum) {
                    viewModel.isLoading = false
                }
            }
        )
        .titleNav(title: mobileWithdrawalHistory.localizable)
    }
}
