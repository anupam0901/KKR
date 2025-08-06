//
//  RechargeJoinActivityView.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 5/3/25.
//

import SwiftUI

// Rechare Join Info
// Activity Type = 10
struct RechargeJoinActivityView: View {
    var activityId: Int
    
    @State private var showLoginScreen = false
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    @StateObject var viewModel = ActivityViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.commonBg.ignoresSafeArea()
            Image(.newHomeBackground)
                .resizable()
            VStack {
                if viewModel.isActivityDetailsLoading {
                    RechargeJoinActivityShimmer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading) {
                            if let data = viewModel.activityDetails {
                                CustomImageView(
                                    imageUrl: data.appListPic ?? "",
                                    placeHolder: .bannerPlaceHolder,
                                    imageSize: CGSize(width: (UIScreen.screenWidth-32), height: (UIScreen.screenWidth-32)/3),
                                    cornerRadius: Dimens.cornerRadius)
                                .frame(height: (UIScreen.screenWidth-32)/3)
                                .padding(.bottom, 10)
                                
                                CustomText(data.activityName ?? "", font: .interBold(size: 16))
                                CustomText(data.activityMainTitle ?? "", font: .interRegular(size: 16))
                                
                                CustomText("\(mobileWhoCanParticipate.localizable) \(data.target == 0 ? mobileAllSiteMember.localizable : mobileSpecificMember.localizable)")
                                    .padding(.top, 5)
                                let openConditionType =  data.periodType ?? -1
                                let strActivity = openConditionType == 1 ? "\(mobileShortTermEffective.localizable)" : "\(mobileLongTermEffective.localizable)"
                                CustomText("\(mobileActivityTime.localizable): \(strActivity)", font: .interRegular(size: 12))
                                if let sTime = data.activityTimeStart, let eTime = data.activityTimeEnd {
                                    CustomText("\(mobileEventPeriod.localizable): \(sTime) (GMT+8) \(mobileTo.localizable) \(eTime) (GMT+8)", font: .interRegular(size: 12))
                                } else if let sTime = data.activityTimeStart {
                                    CustomText("\(mobileEventPeriod.localizable): \(sTime) (GMT+8)", font:
                                            .interRegular(size: 12))
                                }
                                
                                if let vipLevel = data.activeTemplateRule?.vipLevel {
                                    CustomText("\(mobileVipLevelRequirement.localizable) ：VIP\(vipLevel) \(mobileAboveCanParticipate.localizable)", font: .interRegular(size: 12))
                                        .padding(.bottom, 5)
                                }
                                
                                // MARK: Activity Participated
                                if let info = viewModel.rechargeJoinInfo, let specialVenue = data.specialVenuesRule, info.todayJoinTimes ?? 0 > 0 {
                                    VStack(spacing: 0) {
                                        ActivityContentRow(title: mobileRechargeAmount, value: "\(info.rechargeMoney ?? 0)")
                                        ActivityContentRow(title: mobileRewardAmount, value: "\(info.awardAmount ?? 0)")
                                        ActivityContentRow(title: mobileTodayParticipationTimes, value: "\(info.todayJoinTimes ?? 0)/\(specialVenue.numberOfDay ?? 0)")
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .stroke(Color.main, lineWidth: 1)
                                    )
                                    .cornerRadius(Dimens.cornerRadius)
                                }
                                
                                if UserDataManager.shared.isUserLoggedIn() == false {
                                    CustomButton(
                                        title: mobileRechargeToJoin.localizable,
                                        isOutline: false,
                                        font: .interSemiBold(size: 16),
                                        height: 46
                                    ) {
                                        isShowRedEnvelopIc = false
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                            showLoginScreen = true
                                        }
                                    }
                                    .padding([.top], 10)
                                } else {
                                    if let info = viewModel.rechargeJoinInfo, let specialVenue = data.specialVenuesRule {
                                        CustomButton(
                                            title: info.todayJoinTimes ?? 0 == specialVenue.numberOfDay ?? 0 ?
                                                mobileAlreadyParticipated.localizable : mobileRechargeToJoin.localizable,
                                            isOutline: false,
                                            font: .interSemiBold(size: 16),
                                            height: 46,
                                            isDisabled: info.todayJoinTimes ?? 0 == specialVenue.numberOfDay ?? 0 ? true : false
                                        ) {
                                            if UserDataManager.shared.isUserLoggedIn() == true {
                                                self.presentationMode.wrappedValue.dismiss()
                                                Configuration.openDepostiView = true
                                                if let specialVenue = data.specialVenuesRule {
                                                    if let min = specialVenue.rechargeFloor, let max = specialVenue.rechargeCeil {
                                                        Configuration.selectRechargeActivityRange = .init(id: self.activityId, minAmount: min, maxAmount: max)
                                                    }
                                                }
                                            }
                                        }
                                        .padding([.top], 10)
                                        
                                    }
                                }
                                
                                // MARK: Activity Content
                                if let specialVenue = data.specialVenuesRule {
                                    CustomText(mobileActivityContent.localizable, font: .interBold(size: 16))
                                        .padding(.top, 8)
                                    VStack(spacing: 0) {
                                        ActivityContentRow(title: mobileGameVenue, value: specialVenue.activeVenue?.gameVenueCode ?? "")
                                        if let min = specialVenue.rechargeFloor, let max = specialVenue.rechargeCeil {
                                            ActivityContentRow(title: mobileDailyRechargeRange, value: "\(min) - \(max)")
                                        }
                                        ActivityContentRow(title: mobileRewardType, value: getAwardType(specialVenue.awardMethod ?? 0))
                                        ActivityContentRow(title: mobileWithdrawMethod, value: getWithdrawMethod(specialVenue.withdrawMethod ?? 0))
                                        ActivityContentRow(title: mobileDailyParticipationTimes, value: "\(specialVenue.numberOfDay ?? 0)x")
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .stroke(Color.main, lineWidth: 1)
                                    )
                                    .cornerRadius(Dimens.cornerRadius)
                                }
                                
                                // MARK: Activity Rules
                                var contentText: AttributedString {
                                    let combinedNSAttributedString = NSMutableAttributedString()
                                    for nsAttrString in viewModel.description {
                                        combinedNSAttributedString.append(nsAttrString)
                                    }
                                    var result = AttributedString(combinedNSAttributedString)
                                    result.foregroundColor = .commonText
                                    return result
                                }
                                
                                if data.activeDetail != nil {
                                    CustomText("\(mobileActivityRules.localizable):", font: .interBold(size: 16))
                                        .padding(.top, 5)
                                    Text(contentText)
                                        .multilineTextAlignment(.leading)
                                }
                            } else {
                                DataView(isEmpty: true, content: {})
                                    .padding(.top, UIScreen.screenHeight / 5)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Dimens.largePadding)
        }
        .titleNav(title: viewModel.activityDetails?.activityName ?? mobileEvent.localizable)
        .background(NavigationLink("", destination: LoginView(), isActive: $showLoginScreen).hidden())
        .onAppear {
            if Configuration.openDepostiView {
                Configuration.openDepostiView = false
            }
            viewModel.getActivityDetails(activityId: self.activityId) {
                
            }
            if UserDataManager.shared.isUserLoggedIn() {
                viewModel.getRechargeJoinInfo(activityId: self.activityId)
            }
        }
    }
    
    func getAwardType(_ id: Int) -> String {
        if id == 1 {
            return mobileCash.localizable
        } else if id == 2 {
            return mobileGameCoins.localizable
        } else {
            return "-"
        }
    }
    
    func getWithdrawMethod(_ id: Int) -> String {
        if id == 1 {
            return mobileCodingVolume.localizable
        } else if id == 2 {
            return mobileEarnings.localizable
        } else {
            return "-"
        }
    }
}

struct ActivityContentRow: View {
    let title, value: String
    var body: some View {
        HStack(spacing: 0) {
            CustomText(title.localizable,
                       textColor: .white,
                       font: .interBold(size: 12),
                       align: .center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(5)
            .background(Color.main)
            .border(Color.mainBorder, width: 0.5)
            
            CustomText(value, textColor: .main, font: .interRegular(size: 12))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(5)
                .border(Color.mainBorder, width: 0.5)
        }
        .frame(height: 40)
    }
}

struct RechargeJoinActivityShimmer: View {
    var body: some View {
        GeometryReader { proxy in
            VStack(alignment: .leading) {
//                let size = ((UIScreen.screenWidth-(Dimens.largePadding*2) - (11*3))/4)
                ShimmerView()
                    .cornerRadius(Dimens.cornerRadius)
                    .frame(height: (UIScreen.screenWidth-32)/3)
                    .padding(.bottom, 10)
                
                ShimmerView()
                    .frame(width: 190, height: 16)
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 14)
                
                ShimmerView()
                    .frame(width: 60, height: 14)
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth/2 - 32, height: 14)
                    .padding(.top, 10)
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 14)
                ShimmerView()
                    .frame(width: 110, height: 14)
                    .padding(.bottom, 16)
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 45)
                ShimmerView()
                    .frame(width: 190, height: 19)
                    .padding(.bottom, 14)
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 250)
                    .padding(.bottom, 14)
                
                ShimmerView()
                    .frame(width: 190, height: 19)
                    .padding(.bottom, 14)
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 14)
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 14)
            }
            .padding(.top, Dimens.largePadding)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
    }
}
