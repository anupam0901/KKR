//
//  TournamentsRankingView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 23/09/24.
//

import SwiftUI

struct TournamentsRankingView: View {
    @Binding var isShowView: Bool
    @State var activityId: Int
    @State var activityAmount: Int
    
    @StateObject var viewModel = ActivityViewModel()

    let tableColumn = [mobileRank.localizable,
                       mobileUserID.localizable,
                       mobileMemberName.localizable,
                       mobileTurnover.localizable]
    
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
                if viewModel.isLoadingTournamentRankingList {
                    TableViewShimmer(tableColumn: tableColumn)
                } else {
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
                                if !viewModel.activityRankList.isEmpty {
                                    LazyVStack(spacing: 0) {
                                        HStack {
                                            ForEach(0..<tableColumn.count, id: \.self) { i in
                                                CustomText(tableColumn[i].localizable, font: .interBold(size: 12), align: .center)
                                                    .frame(maxWidth: .infinity)
                                            }
                                        }
                                        .frame(height: 60)
                                        .background(Color.zebra2)
                                        
                                        ForEach(0..<viewModel.activityRankList.count, id: \.self) { i in
                                            HStack {
                                                CustomText("\(viewModel.activityRankList[i].rankNo ?? 0)", align: .center)
                                                    .frame(maxWidth: .infinity)
                                                CustomText(viewModel.activityRankList[i].memberId == nil ? "-" : "\(viewModel.activityRankList[i].memberId ?? 0)", align: .center)
                                                    .frame(maxWidth: .infinity)
                                                CustomText(viewModel.activityRankList[i].memberName ?? "-", align: .center)
                                                    .frame(maxWidth: .infinity)
                                                CustomText("\(viewModel.activityRankList[i].runningWater ?? 0.0)", align: .center)
                                                    .frame(maxWidth: .infinity)
                                                
                                            }
                                            .frame(height: 45)
                                            .background(i % 2 == 1 ? Color.zebra2 : Color.zebra1)
                                            .onAppear {
                                                if pageNum*Constants.pageSize < viewModel.activityRankList.count {
                                                    if !viewModel.activityRankList.isEmpty {
                                                        if viewModel.activityRankList[i].runningWater == viewModel.activityRankList.last?.runningWater, !isPaginating {
                                                            isPaginating = true
                                                            pageNum += 1
                                                            DispatchQueue.main.async {
                                                                viewModel.getTournamentRankingList(activityId: activityId, amount: activityAmount, pageNum: pageNum) { _ in
                                                                    isPaginating = false
                                                                    withAnimation {
                                                                        proxy.scrollTo(viewModel.activityRankList.last?.runningWater, anchor: .bottom)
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
                                            } else if pageNum*Constants.pageSize >= viewModel.activityRankList.count {
                                                HStack(spacing: 15) {
                                                    Spacer()
                                                    CustomText(mobileNoMoreData.localizable, font: .interRegular(size: 14))
                                                    Spacer()
                                                }
                                                .padding(Dimens.mediumPadding)
                                            }
                                        }
                                        .background(viewModel.activityRankList.count % 2 == 1 ? Color.zebra2 : Color.zebra1)
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .stroke(Color.textFieldBorder, lineWidth: 1)
                                    )
                                    .cornerRadius(Dimens.cornerRadius)
                                }
                                
                                if viewModel.activityRankList.isEmpty {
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
                            viewModel.isLoadingTournamentRankingList = true
                            viewModel.activityRankList = []
                            pageNum = 1
                            viewModel.getTournamentRankingList(activityId: activityId, amount: activityAmount, pageNum: pageNum) {_ in 
                                viewModel.isLoadingTournamentRankingList = false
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
            viewModel.isLoadingTournamentRankingList = true
            viewModel.getTournamentRankingList(activityId: activityId, amount: activityAmount, pageNum: 1) { isSucess in
                viewModel.isLoadingTournamentRankingList = false
                print("isSucess\(isSucess)")
            }
        }
        .titleNav(title: mobileTournament.localizable)
    }
}
