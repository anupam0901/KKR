//
//  BalanceSummaryView.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 19/9/23.
//
import SwiftUI

struct BalanceSummaryView: View {
    @StateObject var viewModel = BalanceSummaryViewModel()
    let queryDate = [mobileAll, mobileToday, mobileYesterday, mobilePreviousThreeDays, mobileThisWeek, mobileLastWeek, mobileThisMonth, mobileLastMonth]
    let tableColumn = [mobileTime, mobileStatus, mobileAmount, mobileAmountAfterChange]
    @State var queryDateIndex: Int = 0
    @State var showActionSheet: Bool = false
    
    @State private var isPaginating: Bool = false
    @State private var pageNum: Int = 1
    @State private var gotoTop: Bool = false
    @State private var scrollOffset: CGFloat = 0
    
    @Environment(\.presentationMode) var presentationMode
    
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
                    HStack {
                        ForEach(0..<tableColumn.count, id: \.self) { i in
                            CustomText(tableColumn[i].localizable, align: .center)
                                .frame(maxWidth: i == 1 ? .infinity : UIScreen.screenWidth / 5)
                                .padding(.trailing, tableColumn.count == i ? 5 : 0)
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
                                if !viewModel.balanceSummaryRecords.isEmpty {
                                    LazyVStack(spacing: 0) {
                                        ForEach(0..<viewModel.balanceSummaryRecords.count, id: \.self) { i in
                                            let amount = Utilize.formatToCurrency(Double(viewModel.balanceSummaryRecords[i].amount ?? 0))
                                            let amountAfter = Utilize.formatToCurrency(Double(viewModel.balanceSummaryRecords[i].amountAfter ?? 0))
                                            
                                            HStack {
                                                CustomText(viewModel.balanceSummaryRecords[i].datetime ?? "-", align: .center)
                                                    .frame(maxWidth: UIScreen.screenWidth / 5).padding(.leading, 3)
                                                CustomText(viewModel.balanceSummaryRecords[i].typeStr ?? "-", lineLimit: 3, align: .center)
                                                    .frame(maxWidth: .infinity).padding(.trailing, 3)
                                                CustomText("\(amount)", align: .center)
                                                    .frame(maxWidth: UIScreen.screenWidth / 5)
                                                CustomText("\(amountAfter)", align: .center)
                                                    .frame(maxWidth: UIScreen.screenWidth / 5)
                                            }
                                            .frame(height: 45)
                                            .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                            .onAppear {
                                                if pageNum*Constants.pageSize < viewModel.balanceSummryCount {
                                                    if !viewModel.balanceSummaryRecords.isEmpty {
                                                        if viewModel.balanceSummaryRecords[i].id == viewModel.balanceSummaryRecords.last?.id, !isPaginating {
                                                            isPaginating = true
                                                            pageNum += 1
                                                            DispatchQueue.main.async {
                                                                viewModel.getBalanceSummaryHistory(pageNum: pageNum) {
                                                                    isPaginating = false
                                                                    withAnimation {
                                                                        proxy.scrollTo(viewModel.balanceSummaryRecords.last?.id, anchor: .bottom)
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
                                            } else if pageNum*Constants.pageSize >= viewModel.balanceSummryCount {
                                                HStack(spacing: 15) {
                                                    Spacer()
                                                    CustomText(mobileNoMoreData.localizable, font: .interRegular(size: 14))
                                                    Spacer()
                                                }
                                                .padding(Dimens.mediumPadding)
                                            }
                                        }
                                        .background(viewModel.balanceSummryCount % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .stroke(Color.textFieldBorder, lineWidth: 1)
                                    )
                                    .cornerRadius(Dimens.cornerRadius)
                                }
                                
                                if viewModel.balanceSummaryRecords.isEmpty {
                                    DataView(isEmpty: true, content: {})
                                        .padding(.top, UIScreen.screenHeight/5)
                                }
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
                            viewModel.balanceSummaryRecords = []
                            pageNum = 1
                            viewModel.getBalanceSummaryHistory(pageNum: pageNum) {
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
            viewModel.getBalanceSummaryHistory(pageNum: pageNum) {
                viewModel.isLoading = false
            }
        }
        .overlay(
            SearchDropDown(showActionSheet: $showActionSheet, queryDateIndex: $queryDateIndex, queryList: queryDate) {
                viewModel.balanceSummaryRecords = []
                pageNum = 1
                viewModel.getDates(index: queryDateIndex)
                viewModel.isLoading = true
                viewModel.getBalanceSummaryHistory(pageNum: pageNum) {
                    viewModel.isLoading = false
                }
            }
        )
        .titleNav(title: mobileBalanceSummary.localizable)
    }
}
