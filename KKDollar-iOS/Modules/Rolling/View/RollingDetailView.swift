//
//  RollingDetail.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/9/23.
//

import SwiftUI

struct RollingDetailView: View {
    @EnvironmentObject var rollingVM: RollingViewModel
    let queryDate = [mobileAll, mobileToday, mobileYesterday, mobilePreviousThreeDays, mobileThisWeek, mobileLastWeek, mobileThisMonth, mobileLastMonth]
    let tableColumn = [mobileTime, mobileGameType, mobileValidVets, mobileRebateRatio, mobileRebateAmount]
    @State private var queryDateIndex: Int = 0
    @State private var showActionSheet: Bool = false
    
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
                if rollingVM.isLoading {
                    TableViewShimmer(tableColumn: tableColumn)
                } else {
                    ScrollView(.horizontal) {
                        VStack {
                            HStack {
                                ForEach(0..<tableColumn.count, id: \.self) { i in
                                    CustomText(tableColumn[i].localizable, font: .interRegular(size: 12), align: .center)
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
                                        if !rollingVM.rollingDetailList.isEmpty {
                                            LazyVStack(spacing: 0) {
                                                ForEach(0..<rollingVM.rollingDetailList.count, id: \.self) { i in
                                                    let amount = Utilize.formatToCurrency(rollingVM.rollingDetailList[i].amount ?? 0.00)
                                                    let velidBets = Utilize.formatToCurrency(Double(rollingVM.rollingDetailList[i].validbet ?? "0.00") ?? 0.00)
                                                    HStack {
                                                        CustomText(rollingVM.rollingDetailList[i].dateTime ?? "", font: .interRegular(size: 12), align: .center)
                                                            .frame(maxWidth: .infinity)
                                                        CustomText(rollingVM.rollingDetailList[i].gameName ?? "", font: .interBold(size: 12), align: .center)
                                                            .frame(maxWidth: .infinity)
                                                        CustomText(velidBets,
                                                                   font: .interRegular(size: 12), align: .center)
                                                            .frame(maxWidth: .infinity)
                                                        CustomText(rollingVM.rollingDetailList[i].rate ?? "", font: .interRegular(size: 12), align: .center)
                                                            .frame(maxWidth: .infinity)
                                                        CustomText(amount, font: .interRegular(size: 12), align: .center)
                                                            .frame(maxWidth: .infinity)
                                                    }
                                                    .frame(height: 45)
                                                    .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                                    .onAppear {
                                                        if pageNum*Constants.pageSize < rollingVM.rollingDetailCount {
                                                            if !rollingVM.rollingDetailList.isEmpty {
                                                                if rollingVM.rollingDetailList[i].gameID == rollingVM.rollingDetailList.last?.gameID, !isPaginating {
                                                                    isPaginating = true
                                                                    pageNum += 1
                                                                    DispatchQueue.main.async {
                                                                        rollingVM.getRollingDetails(pageNum: pageNum) {
                                                                            isPaginating = false
                                                                            withAnimation {
                                                                                proxy.scrollTo(rollingVM.rollingDetailList.last?.gameID, anchor: .bottom)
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
                                                    } else if pageNum*Constants.pageSize >= rollingVM.rollingDetailCount {
                                                        HStack(spacing: 15) {
                                                            Spacer()
                                                            CustomText(mobileNoMoreData.localizable, font: .interRegular(size: 14))
                                                            Spacer()
                                                        }
                                                        .padding(Dimens.mediumPadding)
                                                    }
                                                }
                                                .background(rollingVM.rollingDetailCount % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                            }
                                        }
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .stroke(Color.textFieldBorder, lineWidth: 1)
                                    )
                                    .cornerRadius(Dimens.cornerRadius)
                                    
                                    if rollingVM.rollingDetailList.isEmpty {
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
                                    rollingVM.isLoading = true
                                    rollingVM.rollingDetailList = []
                                    pageNum = 1
                                    rollingVM.getRollingDetails(pageNum: 1) {
                                        rollingVM.isLoading = false
                                    }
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
        .titleNav(title: mobileDetail.localizable)
        .overlay(
            SearchDropDown(showActionSheet: $showActionSheet, queryDateIndex: $queryDateIndex, queryList: queryDate, onClick: {
                rollingVM.isLoading = true
                rollingVM.rollingDetailList = []
                pageNum = 1
                rollingVM.getDates(index: queryDateIndex)
                rollingVM.getRollingDetails(pageNum: 1) {
                    rollingVM.isLoading = false
                }
            })
        )
        .onAppear {
            rollingVM.isLoading = true
            rollingVM.rollingDetailList = []
            pageNum = 1
            rollingVM.getDates(index: queryDateIndex)
            rollingVM.getRollingDetails(pageNum: 1) {
                rollingVM.isLoading = false
            }
        }
    }
}

struct DropDownButton: View {
    @Binding var showDropdown: Bool
    var selected: String
    
    var body: some View {
        Button {
            withAnimation {
                showDropdown = true
            }
        } label: {
            HStack {
                CustomText(selected, font: .interMedium(size: 14))
                Spacer()
                Image(.arrowDown)
            }
            .padding(.leading, 16)
            .padding(.trailing, 16)
            .frame(maxWidth: .infinity)
            .frame(height: 45)
            .background(Color.textfieldBG)
            .overlay(
                RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                    .stroke(Color.textFieldBorder, lineWidth: 1)
            )
            .cornerRadius(Dimens.cornerRadius)
        }
    }
}
