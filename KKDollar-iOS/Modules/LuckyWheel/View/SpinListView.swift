//
//  SpinListView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 21/9/24.
//

import SwiftUI

struct SpinListView: View {
    @Binding var isShowSpinList: Bool
    var activityId: Int
    @EnvironmentObject var viewModel: LuckyWheelViewModel
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    
    @State private var indexTab: Int = 0
    @State private var isLoading: Bool = false
    @State private var isPaginating: Bool = false
    @State private var showLoginScreen: Bool = false
    @State private var pageNum: Int = 1
    
    var body: some View {
        if isShowSpinList {
            ZStack {
                Color.commonText.opacity(0.01).ignoresSafeArea()
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            isShowSpinList = false
                        } label: {
                            Image(.closeCard)
                        }
                    }
                    .frame(height: 45)
                    .overlay {
                        HStack {
                            Image(.titleSymbolLeftIc)
                            StrokeText(text: mobileSpinList.localizable, width: 1, color: Color(hex: "E87A6B"))
                            Image(.titleSymbolRightIc)
                        }
                    }
                    VStack {
                        FixedSegmentView(index: $indexTab, items: [mobileListOfWinner.localizable, mobileListOfAwards.localizable], unselectBg: .clear) { i in
                            if UserDataManager.shared.isUserLoggedIn() == true {
                                if !viewModel.isuserAwardListFetch {
                                    if i == 1 {
                                        isLoading = true
                                        viewModel.getUserAwardList(activityId: activityId, pageNum: 1) {
                                            isLoading = false
                                            viewModel.isuserAwardListFetch = true
                                        }
                                    }
                                }
                            }
                        }
                        if isLoading {
                            GeometryReader { geo in
                                VStack {
                                    ForEach(0..<20, id: \.self) { _ in
                                        ShimmerView()
                                            .frame(height: 45)
                                    }
                                }
                                .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                            }
                        } else {
//                            TabView(selection: $indexTab) {
                                if indexTab == 0 {
                                    GeometryReader { geo in
                                        ScrollView(showsIndicators: false) {
                                            VStack(spacing: 0) {
                                                if let awards = viewModel.anonymousAwardList, !awards.isEmpty {
                                                    ForEach(0..<awards.count, id: \.self) { i in
                                                        VStack(spacing: 0) {
                                                            HStack {
                                                                VStack(alignment: .leading, spacing: 5) {
                                                                    CustomText(awards[i].memberName ?? "", textColor: Color.white, font: .interRegular(size: 14))
                                                                    CustomText(awards[i].date ?? "", textColor: Color.white)
                                                                }
                                                                Spacer()
                                                                Group {
                                                                    if awards[i].awardType == 1 {
                                                                        Text(Utilize.formatToCurrency(awards[i].awardAmount ?? 0))
                                                                    } else {
                                                                        Text("\(mobileVipTurnover.localizable) \(awards[i].awardAmount ?? 0)")
                                                                    }
                                                                }
                                                                .foregroundStyle(Color.goldLinearGradient)
                                                                .font(.interBold(size: 14))
                                                            }
                                                            .padding(.horizontal, 22)
                                                            .frame(height: 50)
                                                            if i < awards.count-1 {
                                                                Image(.spinListDivider)
                                                            }
                                                        }
                                                    }
                                                } else {
                                                    DataView(isEmpty: true, textColor: .white, content: {})
                                                        .padding(.top, UIScreen.screenHeight/5)
                                                }
                                            }
                                        }
                                        .frame(width: geo.size.width)
                                        .refreshable {
                                            isLoading = true
                                            viewModel.getAnonymousAwardList(activityId: activityId) {
                                                isLoading = false
                                            }
                                        }
                                    }
                                   
                                } else {
                                    if UserDataManager.shared.isUserLoggedIn() == true {
                                        ScrollViewReader { proxy in
                                            ScrollView(showsIndicators: false) {
                                                LazyVStack(spacing: 0) {
                                                    if !viewModel.userAwardList.isEmpty {
                                                        let awards = viewModel.userAwardList
                                                        ForEach(0..<awards.count, id: \.self) { i in
                                                            VStack(spacing: 0) {
                                                                HStack {
                                                                    VStack(alignment: .leading, spacing: 5) {
                                                                        CustomText(awards[i].memberName ?? "", textColor: Color.white, font: .interRegular(size: 14))
                                                                        CustomText(awards[i].date ?? "", textColor: Color.white)
                                                                    }
                                                                    Spacer()
                                                                    Group {
                                                                        if awards[i].awardType == 1 {
                                                                            Text(Utilize.formatToCurrency(awards[i].awardAmount ?? 0))
                                                                        } else {
                                                                            Text("\(mobileVipTurnover.localizable) \(Int(awards[i].awardAmount ?? 0))")
                                                                        }
                                                                    }
                                                                    .foregroundStyle(Color.goldLinearGradient)
                                                                    .font(.interBold(size: 14))
                                                                }
                                                                .frame(height: 50)
                                                                if i < awards.count-1 {
                                                                    Image(.spinListDivider)
                                                                }
                                                            }
                                                            .onAppear {
                                                                if pageNum*Constants.pageSize < viewModel.userAwardListCount {
                                                                    if !viewModel.userAwardList.isEmpty {
                                                                        if viewModel.userAwardList[i].recordID == viewModel.userAwardList.last?.recordID, !isPaginating {
                                                                            isPaginating = true
                                                                            pageNum += 1
                                                                            DispatchQueue.main.async {
                                                                                viewModel.getUserAwardList(activityId: activityId, pageNum: pageNum) {
                                                                                    isPaginating = false
                                                                                    withAnimation {
                                                                                        proxy.scrollTo(viewModel.userAwardList.last?.recordID, anchor: .bottom)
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
                                                                    CustomText("\(mobileLoading.localizable)...", textColor: .white, font: .interRegular(size: 14))
                                                                    Spacer()
                                                                }
                                                                .padding(Dimens.mediumPadding)
                                                            } else if pageNum*Constants.pageSize >= viewModel.userAwardListCount {
                                                                HStack(spacing: 15) {
                                                                    Spacer()
                                                                    CustomText(mobileNoMoreData.localizable, textColor: .white, font: .interRegular(size: 14))
                                                                    Spacer()
                                                                }
                                                                .padding(Dimens.mediumPadding)
                                                            }
                                                        }
                                                    } else {
                                                        DataView(isEmpty: true, textColor: .white, content: {})
                                                            .padding(.top, UIScreen.screenHeight/5)
                                                    }
                                                }
                                            }
//                                            .frame(width: UIScreen
                                            .refreshable {
                                                isLoading = true
                                                viewModel.userAwardList = []
                                                viewModel.getUserAwardList(activityId: activityId, pageNum: 1) {
                                                    isLoading = false
                                                    viewModel.isuserAwardListFetch = true
                                                    viewModel.isanonymousAwardListFetched = false
                                                }
                                            }
                                        }
                                    } else {
                                        VStack(spacing: 4) {
                                            CustomText(mobileToViewTheWinningInformation.localizable, textColor: .white, font: .interSemiBold(size: 14), lineLimit: 1)
                                            CustomButton(title: mobileLogin.localizable, font: .interBold(size: 16), textColor: .white, width: 60, height: 35) {
                                                showLoginScreen = true
                                            }
                                        }
                                        Spacer()
                                    }
                                }
                               
//                            }
//                            .tabViewStyle(.page(indexDisplayMode: .never))
//                            .background(Color.clear)
                        }
                    }
                    .padding(Dimens.mediumPadding)
                    .background(Color.spinListLinearGradient)
                    .cornerRadius(Dimens.cornerRadius)
                    .padding(.bottom, Dimens.largePadding)
                }
                .padding(Dimens.mediumPadding)
             
                .background(
                    Image(.spinListBgImg)
                        .resizable()
                )
                .padding(Dimens.extraLargePadding)
//                .frame(width: UIScreen.screenWidth - 32)
            }
            .onAppear {
                if UserDataManager.shared.isUserLoggedIn() == true {
                    if !viewModel.isanonymousAwardListFetched {
                        isLoading = true
                        viewModel.getAnonymousAwardList(activityId: activityId) {
                            isLoading = false
                            viewModel.isanonymousAwardListFetched = true
                        }
                    }
                }
            }
            .background(NavigationLink("", destination: LoginView(), isActive: $showLoginScreen).hidden())
        }
    }
}
