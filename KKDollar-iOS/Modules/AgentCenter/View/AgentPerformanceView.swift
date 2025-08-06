//
//  AgentPerformanceView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 20/09/23.
//

import SwiftUI

struct AgentPerformanceView: View {
    @EnvironmentObject var viewModel: AgentCenterViewModel
    @Environment(\.presentationMode) var presentationMode
    let tableColumn = [mobileAccount, mobileDirectRechargeAmount, mobileDirectTotalContribution, mobileDirectTotalPerformance, mobileAuxiliaryTotalContribution]
    @State var queryStatusIndex: Int = 0
    @State var queryDateIndex: Int = 0
    @State var showActionSheet: Bool = false
    @State var isAscending: Bool = true
    @State var shortType: AgentShortType?
    @FocusState private var keyboardFocused: Bool
//    @State var searchText: String = ""
    
    @State private var isPaginating: Bool = false
    @State private var pageNum: Int = 1
    @State private var gotoTop: Bool = false
    @State private var scrollOffset: CGFloat = 0
    
    @State private var showCalendar: Bool = false
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea(.keyboard)
            VStack {
                searchBarView
                if viewModel.performanceApiLoading {
                    TableViewShimmer(tableColumn: tableColumn)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(0..<tableColumn.count, id: \.self) { i in
                                CustomText(tableColumn[i].localizable, align: .center)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .frame( height: 45)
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
                                    if !viewModel.performanceData.isEmpty {
                                        LazyVStack(spacing: 0) {
                                            ForEach(0..<viewModel.performanceData.count, id: \.self) { i in
                                                let directProfitAmount = Utilize.formatToCurrency(Double(viewModel.performanceData[i].directProfitAmount ?? "0.00") ?? 0.00)
                                                let otherProfitAmount = Utilize.formatToCurrency(Double(viewModel.performanceData[i].otherProfitAmount ?? "0.00") ?? 0.00)
                                                let directBetAmount = Utilize.formatToCurrency(Double(viewModel.performanceData[i].directBetAmount ?? "0.00") ?? 0.00)
                                                let directRechargeAmount = Utilize.formatToCurrency(Double(viewModel.performanceData[i].rechargeAmount ?? "0.00") ?? 0.00)
                                                HStack {
                                                    CustomText("\(viewModel.performanceData[i].account ?? "-")", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                    CustomText("\(directRechargeAmount)", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                    CustomText("\(directBetAmount)", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                    CustomText("\(directProfitAmount)", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                    CustomText("\(otherProfitAmount)", align: .center)
                                                        .frame(maxWidth: .infinity)
                                                }
                                                .frame(height: 45)
                                                .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                                .onAppear {
                                                    if pageNum*Constants.pageSize < viewModel.performanceDataCount {
                                                        if !viewModel.performanceData.isEmpty {
                                                            if viewModel.performanceData[i].userId == viewModel.performanceData.last?.userId, !isPaginating {
                                                                isPaginating = true
                                                                pageNum += 1
                                                                DispatchQueue.main.async {
                                                                    viewModel.getPerformanceData(pageNum: pageNum) {
                                                                        isPaginating = false
                                                                        withAnimation {
                                                                            proxy.scrollTo(viewModel.performanceData.last?.userId, anchor: .bottom)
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
                                                } else if pageNum*Constants.pageSize >= viewModel.performanceDataCount {
                                                    HStack(spacing: 15) {
                                                        Spacer()
                                                        CustomText(mobileNoMoreData.localizable, font: .interRegular(size: 14))
                                                        Spacer()
                                                    }
                                                    .padding(Dimens.mediumPadding)
                                                }
                                            }
                                            .background(viewModel.performanceDataCount % 2 == 1 ? Color.zebra1 : Color.zebra2)
                                        }
                                    }
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                        .stroke(Color.textFieldBorder, lineWidth: 1)
                                )
                                .cornerRadius(Dimens.cornerRadius)
                                
                                if viewModel.performanceData.isEmpty {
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
                                viewModel.performanceApiLoading = true
                                viewModel.performanceData = []
                                pageNum = 1
                                viewModel.getPerformanceData(pageNum: pageNum) {
                                    viewModel.performanceApiLoading = false
                                }
                            }
                        }
                    }
                    
                }
            }
            .padding([.horizontal, .top], Dimens.largePadding)      
            .onTapGesture {
                Utilize.hideKeyboard()
            }
            
            CircleButton(action: {
                gotoTop = true
            }, isShow: scrollOffset < -200)
        }
        .titleNav(title: mobilePerformance.localizable)
        .onAppear {
            viewModel.startTime = Date().startOfDay().formattedDateString()
            viewModel.endTime = Date().endOfDay().formattedDateString()
            viewModel.performanceApiLoading = true
            viewModel.performanceData = []
            viewModel.searchValue = ""
            pageNum = 1
            viewModel.getPerformanceData(pageNum: pageNum) {
                viewModel.performanceApiLoading = false
            }
        }
    }
    
    var searchBarView: some View {
        VStack {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.textfieldBG)
                        .frame(height: 45)
                    HStack {
                        Image(systemName: "magnifyingglass")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 18, height: 18)
                                .padding(.leading, 19)
                        TextField(mobileSearch.localizable, text: $viewModel.searchValue)
                            .onChange(of: viewModel.searchValue) { _ in
//                                viewModel.globalSearch(value: value)
                                viewModel.performanceApiLoading = true
                                viewModel.performanceData = []
                                pageNum = 1
                                viewModel.getPerformanceData(pageNum: pageNum) {
                                    viewModel.performanceApiLoading = false
                                }
                            }
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                            .frame(height: 45)
                            .textFieldStyle(.plain)
                            .focused($keyboardFocused)
                            .padding(.leading, 10)
                        
                        if !viewModel.searchValue.isEmpty {
                            Button {
                                self.viewModel.searchValue = ""
                            } label: {
                                Image(systemName: "xmark")
                                    .resizable()
                                    .foregroundStyle(Color.commonText)
                                    .frame(width: 14, height: 14)
                                    .padding(.trailing, 15)
                            }
                        }
                    }
                }
                
                Button {
                    Utilize.hideKeyboard()
                    showCalendar = true
                } label: {
                    Image(.calendarIc)
                        .resizable()
                        .frame(width: 45, height: 45)
                }
                .fullScreenCover(isPresented: $showCalendar) {
                    CustomDateRangePicker(isPresent: $showCalendar, getStartDate: viewModel.startTime, getEndDate: viewModel.endTime) { start, end in
                        viewModel.startTime = start
                        viewModel.endTime = end
                        viewModel.performanceApiLoading = true
                        viewModel.performanceData = []
                        pageNum = 1
                        viewModel.getPerformanceData(pageNum: pageNum) {
                            viewModel.performanceApiLoading = false
                        }
                    }
                }
            }
        }
        .frame(width: UIScreen.screenWidth - 32)
    }
}

struct AgentPerformanceShimmer: View {
    let tableColumn = [mobileAccount, mobileTurnover, mobileDirectContribution, mobileTotalContribution]

    var body: some View {
        GeometryReader { proxy in
            VStack {
                HStack {
                    ForEach(0..<tableColumn.count, id: \.self) { i in
                        CustomText(tableColumn[i].localizable, font: .interBold(size: 12), align: .center)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.leading, 16)
                .padding(.trailing, 16)
                .frame( height: 41)
                .background(Color.zebra1)
                .overlay(
                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                        .frame(height: 44)
                )
                .padding(.top, 2)
                .padding(.bottom, 2)

                VStack(spacing: 0) {
                    VStack(spacing: 0) {
                        ForEach(0..<20) { i in
                            HStack(spacing: 30) {
                                ShimmerView()
                                    .frame(height: 15)
                                ShimmerView()
                                    .frame(height: 15)
                                ShimmerView()
                                    .frame(height: 15)
                                ShimmerView()
                                    .frame(height: 15)
                            }
                            .frame(height: 45)
                            .padding(.horizontal, Dimens.mediumPadding)
                            .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                        }
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
                .cornerRadius(Dimens.cornerRadius)
            }
//            .padding(Dimens.largePadding)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
    }
}
