//
//  TurnoverActivityView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 16/9/24.
//

import SwiftUI
struct TurnoverActivityView: View {
    let title: String
    let activityId: Int
    @StateObject var viewModel = ActivityViewModel()
    @State private var activityContent: AttributedString?
    @State private var isLoading: Bool = false
    @State private var showLoginScreen = false
    @State private var showAlert = false
    @EnvironmentObject var alertManager: GlobalAlertManager
    private let tableHeader1 = [mobileDepositAmount, mobileBonus, mobileRollingMultiplier, mobileAction]
    private let tableHeader2 = [mobileTurnoverAmount, mobileBonusRatio, mobileRollingMultiplier, mobileAction]
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    @AppStorage("isDarkMode") private var isDarkMode = false
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea()
            if isLoading {
                TurnoverActivityShimmer()
            } else {
                ScrollView(showsIndicators: false) {
                    if let data = viewModel.activityDetails {
                        let vipLevel = data.activeTemplateRule?.vipLevel ?? 0
                        VStack(alignment: .leading, spacing: Dimens.largePadding) {
                            CustomImageView(
                                imageUrl: data.appListPic ?? "",
                                placeHolder: .bannerPlaceHolder,
                                imageSize: CGSize(width: (UIScreen.screenWidth-32), height: (UIScreen.screenWidth-32)/3),
                                cornerRadius: Dimens.cornerRadius)
                            .frame(height: (UIScreen.screenWidth-32)/3)
                            VStack(alignment: .leading) {
                                CustomText(data.activityName ?? "", font: .interBold(size: 16))
                                CustomText(data.activityMainTitle ?? "", font: .interRegular(size: 16))
                            }
                            CustomText("\(mobileWhoCanParticipate.localizable) \(data.target == 0 ? mobileAllSiteMember.localizable : mobileSpecificMember.localizable)")
                            if let vipLevel = data.activeTemplateRule?.vipLevel {
                                CustomText("\(mobileVipLevelRequirement.localizable) ：VIP\(vipLevel) \(mobileAboveCanParticipate.localizable)", font: .interRegular(size: 12))
                            }
                            let openConditionType =  data.periodType ?? -1
                            let strActivity = openConditionType == 1 ? "\(mobileShortTermEffective.localizable)" : "\(mobileLongTermEffective.localizable)"
                            CustomText("\(mobileActivityTime.localizable): \(strActivity)", font: .interRegular(size: 12))
                            let time = Utilize.formatActivityTime(start: data.activityTimeStart ?? "", end: data.activityTimeEnd ?? "")
                            CustomText("\(mobileActivityTimeSpin.localizable): \(time)")
                            let flag = viewModel.activityJoinInfo?.joinFlag ?? false || !viewModel.isActivityStarted || viewModel.isActivityCompleted
                           
                            CustomButton(
                                title: viewModel.activityJoinInfo?.joinFlag ?? false ? mobileAlreadyParticipated.localizable : mobileJoinNow.localizable,
                                isDisabled: flag
                            ) {
                                if UserDataManager.shared.isUserLoggedIn() == true {
                                    if vipLevel > UserDataManager.shared.getUserData()?.level ?? 0 {
                                        alertManager.showAlert(
                                            type: .none, title: mobileOops.localizable,
                                            subTitle: mobileVipLevelNotEnough.localizable, confirmButtonTitle: "",
                                            onConfirm: {
                                              
                                            },
                                            onCancel: { }
                                        )
                                      
                                    } else {
                                        let dict = [
                                            "activityId": activityId
                                        ]
                                        viewModel.joinActivity(dict: dict) { success in
                                            if success {
                                                viewModel.getActivityJoinInfo(activityId: self.activityId) {
                                                }
                                            }
                                        }
                                    }
                                   
                                } else {
                                    isShowRedEnvelopIc = false
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        showLoginScreen = true
                                    }
                                }
                            }
                            
                            // MARK: Activity Content
                            if let incentives = data.activeTemplateRule?.incentives {
                                if flag {
                                    let progress = min(CGFloat(viewModel.runningWaterModel?.effectBet ?? 0) / CGFloat(incentives.last?.amount ?? 0), 1)
                                  
                                    CounterView(
                                        progress: progress,
                                        total: "\(incentives.last?.amount ?? 0)",
                                        finishedNumbers: Double(viewModel.runningWaterModel?.effectBet ?? 0),
                                        text: mobileTodayTurnover.localizable
                                    )
                                }
                                
                                VStack(alignment: .leading) {
                                    CustomText(mobileActivityContent.localizable, font: .interBold(size: 16))
                                    VStack(spacing: 0) {
                                        HStack(spacing: 0) {
                                            let tableHeader = (data.activeTemplateRule?.incentiveMethods ?? 0) == 1 ? tableHeader1 : tableHeader2
                                            ForEach(0..<tableHeader.count, id: \.self) { i in
                                                HStack(spacing: 0) {
                                                    CustomText(tableHeader[i].localizable, textColor: .white)
                                                        .frame(maxWidth: .infinity)
                                                    if i < tableHeader.count-1 {
                                                        Color.mainBorder
                                                            .frame(width: 0.5)
                                                    }
                                                }
                                            }
                                        }
                                        .frame(height: 45)
                                        .background(Color.main)
                                        
                                        VStack(spacing: 0) {
                                            ForEach(0..<incentives.count, id: \.self) { i in
                                                VStack(spacing: 0) {
                                                    HStack(spacing: 0) {
                                                        let amount = Utilize.formatToCurrency(Double(incentives[i].amount ?? 0), withFractionZero: false)
//                                                        let bonus: String = (data.activeTemplateRule?.incentiveMethods ?? 0) == 0
//                                                        ? "\(incentives[i].ratio ?? 0.0)" : "\(incentives[i].bonusRatio ?? "-")"
                                                        let magnification = incentives[i].magnification ?? 0
                                                        CustomText(amount, textColor: .main)
                                                            .frame(maxWidth: .infinity)
                                                        Color.mainBorder
                                                            .frame(width: 0.5)
                                                        if let bonus = incentives[i].ratio {
                                                            CustomText("\(bonus)", textColor: .main)
                                                                .frame(maxWidth: .infinity)
                                                        } else {
                                                            CustomText("-", textColor: .main)
                                                        }
                                                       
                                                        Color.mainBorder
                                                            .frame(width: 0.5)
                                                        CustomText("\(magnification)X", textColor: .main)
                                                            .frame(maxWidth: .infinity)
                                                        Color.mainBorder
                                                            .frame(width: 0.5)
                                                        Group {
                                                            let claimedLevel = viewModel.runningWaterModel?.claimedLevel ?? []
                                                            let incentiveAmount = incentives[i].amount ?? 0
                                                            let effectBet = viewModel.runningWaterModel?.effectBet ?? 0.0
//
                                                            let isClaimed = claimedLevel.contains(incentiveAmount)
                                                            let canClaim = effectBet >= Double(incentiveAmount)
//
                                                            if isClaimed {
                                                                CustomButton(
                                                                    title: "Claimed",
                                                                    height: 26,
                                                                    radius: 20,
                                                                    isDisabled: true) {}
                                                            } else if canClaim {
                                                                CustomButton(
                                                                    title: mobileClaim.localizable,
                                                                    height: 26,
                                                                    radius: 20,
                                                                    isDisabled: false) {
                                                                        let dict = [
                                                                            "activityId": activityId,
                                                                            "level": incentives[i].amount ?? 0
                                                                        ]
                                                                        viewModel.claimRunningWaterActivity(dict: dict) { success in
                                                                            if success {
                                                                                Toast.showPositiveMessage(message: "Claimed Successfully")
                                                                                self.refreshPageAfterClaim()
                                                                            }
                                                                        }
                                                                    }
                                                            } else {
                                                                CustomButton(
                                                                    title: mobileClaim.localizable,
                                                                    height: 26,
                                                                    radius: 20,
                                                                    isDisabled: true) {}
                                                            }
                                                        }
                                                        .frame(maxWidth: .infinity)
                                                        .padding(7)

                                                    }
                                                    if i < incentives.count-1 {
                                                        Color.mainBorder
                                                            .frame(height: 0.5)
                                                    }
                                                }
                                                .frame(height: 40)
                                            }
                                        }
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .inset(by: 0.5)
                                            .stroke(Color.mainBorder, lineWidth: 0.5)
                                    )
                                    .background(Color.cardBg)
                                    .cornerRadius(Dimens.cornerRadius)
                                }
                            }
                            
                            // MARK: Game Venue
                            if let activeVenues = data.activeTemplateRule?.activeVenues {
                                VStack(alignment: .leading) {
                                    CustomText(mobileGameVenue.localizable, font: .interBold(size: 16))
                                    VStack(spacing: 0) {
                                        HStack(spacing: 0) {
                                            CustomText(mobileCategory.localizable, textColor: .white, align: .center)
                                                .frame(maxWidth: 150)
                                            Color.mainBorder
                                                .frame(width: 0.5)
                                            CustomText(mobileGameVenue.localizable, textColor: .white, align: .center)
                                                .frame(maxWidth: .infinity)
                                        }
                                        .frame(height: 45)
                                        .background(Color.main)
                                        
                                        VStack(spacing: 0) {
                                            ForEach(0..<activeVenues.count, id: \.self) { i in
                                                VStack(spacing: 0) {
                                                    HStack(spacing: 0) {
                                                        CustomText(activeVenues[i].categoryName ?? "", textColor: .main)
                                                            .frame(maxWidth: 150)
                                                        Color.mainBorder
                                                            .frame(width: 0.5)
                                                        CustomText(activeVenues[i].gameVenueName ?? "", textColor: .main)
                                                            .frame(maxWidth: .infinity)
                                                    }
                                                    if i < activeVenues.count-1 {
                                                        Color.mainBorder
                                                            .frame(height: 0.5)
                                                    }
                                                }
                                                .frame(height: 40)
                                            }
                                        }
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .inset(by: 0.5)
                                            .stroke(Color.mainBorder, lineWidth: 0.5)
                                    )
                                    .background(Color.cardBg)
                                    .cornerRadius(Dimens.cornerRadius)
                                }
                            }
                            
                            // MARK: Activity Rule
                            if let content = activityContent {
                                VStack(alignment: .leading) {
                                    CustomText(mobileActivityRules.localizable, font: .interBold(size: 16))
                                    Text(content)
                                }
                            }
                        }
                        .padding(Dimens.largePadding)
                    } else {
                        DataView(isEmpty: true, content: {})
                    }
                }
                .refreshable {
                    isLoading = true
                    viewModel.getActivityDetails(activityId: self.activityId) {
                        if let content = viewModel.activityDetails?.activeDetail?.htmlToAttributedString(isDarkMode: isDarkMode) {
                            let mutableAttributedString = NSMutableAttributedString(attributedString: content)
                            mutableAttributedString.addAttribute(.foregroundColor, value: UIColor.commonText, range: NSRange(location: 0, length: mutableAttributedString.length))
                            self.activityContent = AttributedString(mutableAttributedString)
                        }
                        isLoading = false
                    }
                }
            }
        }
        .titleNav(title: title)
        .background(NavigationLink("", destination: LoginView(), isActive: $showLoginScreen).hidden())
//        .fullScreenCover(isPresented: $showAlert) {
//            CustomAlertView(isShowView: $showAlert, isWebView: false,
//                            title: .constant("Oopss!!"),
//                            subTitle: .constant(mobileVipLevelNotEnough.localizable),
//                            confirmButtonTitle: "", content: EmptyView(),
//                            onClickConfirm: {
//            },
//                            onClickCancel: {
//            })
//        }
        .onAppear {
            isLoading = true
            
            let group = DispatchGroup()
            group.enter()
            viewModel.getActivityDetails(activityId: self.activityId) {
                if let content = viewModel.activityDetails?.activeDetail?.htmlToAttributedString(isDarkMode: isDarkMode) {
                    let mutableAttributedString = NSMutableAttributedString(attributedString: content)
                    mutableAttributedString.addAttribute(.foregroundColor, value: UIColor.commonText, range: NSRange(location: 0, length: mutableAttributedString.length))
                    self.activityContent = AttributedString(mutableAttributedString)
                }
                group.leave()
            }
            
            if UserDataManager.shared.isUserLoggedIn() == true {
                group.enter()
                viewModel.getActivityJoinInfo(activityId: self.activityId) {
                    group.leave()
                    if viewModel.activityJoinInfo?.joinFlag ?? false {
                        group.enter()
                        viewModel.runningWater(activityId: self.activityId) {
                            group.leave()
                        }
                    }
                }
            }
            
            group.notify(queue: .main) {
                isLoading = false
            }
        }
    }
    
    func refreshPageAfterClaim() {
        isLoading = true
        
        let group = DispatchGroup()
        group.enter()
        viewModel.getActivityDetails(activityId: self.activityId) {
            if let content = viewModel.activityDetails?.activeDetail?.htmlToAttributedString(isDarkMode: isDarkMode) {
                let mutableAttributedString = NSMutableAttributedString(attributedString: content)
                mutableAttributedString.addAttribute(.foregroundColor, value: UIColor.commonText, range: NSRange(location: 0, length: mutableAttributedString.length))
                self.activityContent = AttributedString(mutableAttributedString)
            }
            group.leave()
        }
        
            group.enter()
            viewModel.getActivityJoinInfo(activityId: self.activityId) {
                group.leave()
                if viewModel.activityJoinInfo?.joinFlag ?? false {
                    group.enter()
                    viewModel.runningWater(activityId: self.activityId) {
                        group.leave()
                    }
                }
            }
        
        group.notify(queue: .main) {
            isLoading = false
        }
    }
    
}

struct TurnoverActivityShimmer: View {
    var body: some View {
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: Dimens.largePadding) {
                // MARK: Banner
                ShimmerView()
                    .frame(height: (UIScreen.screenWidth-32)/3)
                VStack(alignment: .leading) {
                    ShimmerView()
                        .frame(width: 100, height: 20)
                    ShimmerView()
                        .frame(height: 16)
                }
                
                ShimmerView()
                    .frame(width: 200, height: 12)
                ShimmerView()
                    .frame(width: 200, height: 12)
                ShimmerView()
                    .frame(width: 200, height: 12)
                
                // MARK: Button
                ShimmerView()
                    .frame(height: 45)
                
                // MARK: Activity Content
                VStack(alignment: .leading) {
                    ShimmerView()
                        .frame(width: 100, height: 20)
                    ShimmerView()
                        .frame(height: 200)
                }
                
                // MARK: Game venue
                VStack(alignment: .leading) {
                    ShimmerView()
                        .frame(width: 100, height: 20)
                    ShimmerView()
                        .frame(height: 100)
                }
                
                VStack(alignment: .leading) {
                    ShimmerView()
                        .frame(width: 100, height: 20)
                    ShimmerView()
                        .frame(height: 12)
                    ShimmerView()
                        .frame(height: 12)
                    ShimmerView()
                        .frame(width: 200, height: 12)
                }
            }
            .padding(Dimens.largePadding)
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
    }
}
