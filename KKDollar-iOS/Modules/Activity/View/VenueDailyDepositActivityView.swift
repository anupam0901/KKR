//
//  VenueDailyDepositActivityView.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 30/5/25.
//

import SwiftUI

// Venue Daily Deposit Activity
// Activity Type = 13
struct VenueDailyDepositActivityView: View {
    var activityId: Int
    @StateObject private var viewModel = ActivityViewModel()
    private let tableHeader1 = [mobileSerielNumber.localizable,
                          mobileFirstDepositAmount.localizable,
                          mobileGiftBonus.localizable,
                          mobileCodingMultiple.localizable]
    private let tableHeader2 = [mobileSerielNumber.localizable,
                          mobileDepositAmount.localizable,
                          mobileGiftRatio.localizable,
                          mobileCodingMultiple.localizable]
    private let gameVenueColumn = [mobileCategory.localizable,
                           mobileGameVenue.localizable]
    private let joinActivityColumn = [mobileFirstDepositAmount.localizable,
                              mobileGiftRatio.localizable,
                              mobileCodingMultiple.localizable,
                              mobileGiftBonus.localizable]
    @EnvironmentObject private var alertManager: GlobalAlertManager
    @State private var showLoginScreen = false
    @State private var showAlert = false
    @State private var selectedOption = 0
    @State private var isConfirmAlertPresented = false
    @AppStorage("isShowRedEnvelopIc") private var isShowRedEnvelopIc: Bool = false
    @Environment(\.presentationMode) private var presentationMode
    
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
                                let vipLevel = data.specialVenueDailyRechargeRule?.vipLevel ?? 0
                                CustomImageView(
                                    imageUrl: data.appListPic ?? "",
                                    placeHolder: .bannerPlaceHolder,
                                    imageSize: CGSize(width: (UIScreen.screenWidth-32), height: (UIScreen.screenWidth-32)/3),
                                    cornerRadius: Dimens.cornerRadius)
                                .frame(height: (UIScreen.screenWidth-32)/3)
                                .padding(.bottom, 10)
                                
                                CustomText(data.activityName ?? "", font: .interBold(size: 16))
                                CustomText(data.activityMainTitle ?? "", font: .interRegular(size: 16))

                                let openConditionType =  data.periodType ?? -1
                                let strActivity = openConditionType == 1 ? "\(mobileShortTermEffective.localizable)" : "\(mobileLongTermEffective.localizable)"
                                CustomText("\(mobileActivityTime.localizable): \(strActivity)", font: .interRegular(size: 12))
                             
                                CustomText("\(mobileWhoCanParticipate.localizable) \(data.target == 0 ? mobileAllSiteMember.localizable : mobileSpecificMember.localizable)")
                                if let sTime = data.activityTimeStart, let eTime = data.activityTimeEnd {
                                    CustomText("\(mobileEventPeriod.localizable): \(sTime) (GMT+8) \(mobileTo.localizable) \(eTime) (GMT+8)", font: .interRegular(size: 12))
                                } else if let sTime = data.activityTimeStart {
                                    CustomText("\(mobileEventPeriod.localizable): \(sTime) (GMT+8)", font:
                                            .interRegular(size: 12))
                                }
                                
                                if let vipLevel = data.specialVenueDailyRechargeRule?.vipLevel {
                                    CustomText("\(mobileVipLevelRequirement.localizable) ：VIP\(vipLevel) \(mobileAboveCanParticipate.localizable)", font: .interRegular(size: 12))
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
                                    .padding([.top, .bottom], 10)
                                } else {
                                    CustomButton(
                                        title: data.specialVenueDailyRechargeRule?.numberOfDay ?? 0 == viewModel.rechargeJoinInfo?.todayJoinTimes ?? 0
                                        ? mobileAlreadyParticipated.localizable : mobileRechargeToJoin.localizable,
                                        isOutline: false,
                                        font: .interSemiBold(size: 16),
                                        height: 46,
                                        isDisabled: data.specialVenueDailyRechargeRule?.numberOfDay ?? 0 == viewModel.rechargeJoinInfo?.todayJoinTimes ?? 0 ? true : false
                                    ) {
                                        if vipLevel > UserDataManager.shared.getUserData()?.level ?? 0 {
                                            alertManager.showAlert(
                                                type: .none, title: mobileOops.localizable,
                                                subTitle: mobileVipLevelNotEnough.localizable, confirmButtonTitle: "",
                                                onConfirm: { },
                                                onCancel: { }
                                            )
                                        } else {
                                            if UserDataManager.shared.isUserLoggedIn() == true {
                                                self.presentationMode.wrappedValue.dismiss()
                                                Configuration.openDepostiView = true
                                                if let dailyRecharge = data.specialVenueDailyRechargeRule?.ruleDetail, !dailyRecharge.isEmpty {
                                                    let filter = dailyRecharge.compactMap { $0.rechargeAmount }.min() ?? 0.0
                                                    Configuration.dailyRechargeActivityAmountModel = .init(id: self.activityId, minAmount: filter)
                                                }
                                            }
                                        }
                                    }
                                    .padding([.top, .bottom], 10)
                                }
                                
                                CustomText(mobileActivityContent.localizable, font: .interBold(size: 16))
                                
                                let numberOfDay = data.specialVenueDailyRechargeRule?.numberOfDay ?? 0
                                let joinTime = viewModel.rechargeJoinInfo?.todayJoinTimes ?? 0
                                ActivityContentRow(title: mobileDailyParticipationLimit.localizable, value: "\(joinTime)/\(numberOfDay)")
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .stroke(Color.main, lineWidth: 1)
                                    )
                                    .cornerRadius(Dimens.cornerRadius)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 0) {
                                        let tableHeader = (data.specialVenueDailyRechargeRule?.incentiveMethods ?? 0) == 1 ? tableHeader1 : tableHeader2
                                        ForEach(0..<tableHeader.count, id: \.self) { i in
                                            CustomText(tableHeader[i].localizable,
                                                       textColor: .white,
                                                       font: .interBold(size: 12),
                                                       align: .center)
                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                            .padding(5)
                                            .border(Color.mainBorder, width: 0.5)
                                        }
                                    }
                                    .frame(height: 43)
                                    .frame(width: UIScreen.screenWidth - 32, height: 43)
                                    .background(Color.main)
                                    VStack(spacing: 0) {
                                        if let ruleDetail = data.specialVenueDailyRechargeRule?.ruleDetail {
                                            LazyVStack(spacing: 0) {
                                                
                                                ForEach(0..<ruleDetail.count, id: \.self) { i in
                                                    HStack(spacing: 0) {
                                                        CustomText("\(i+1)", textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                        
                                                        let amount = Utilize.formatToCurrency(ruleDetail[i].rechargeAmount ?? 0)
                                                        CustomText(amount, textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                        
                                                        let bonus: String = (data.specialVenueDailyRechargeRule?.incentiveMethods ?? 0) == 0
                                                        ? "\(ruleDetail[i].ratioOrBonus ?? 0.0)%"
                                                        : Utilize.formatToCurrency(Double(ruleDetail[i].ratioOrBonus ?? 0))
                                                        CustomText(bonus, textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                        
                                                        let magnification: Double = ruleDetail[i].multiplier ?? 0.0
                                                        CustomText(magnification == 0.0 ? "0.0 X" : "\(magnification) X", textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                    }
                                                    .frame(width: UIScreen.screenWidth - 32, height: 43)
                                                }
                                            }
                                        }
                                    }
                                    .padding(.top, -8)
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                        .stroke(Color.main, lineWidth: 1)
                                )
                                .cornerRadius(Dimens.cornerRadius)
                                
                                CustomText(mobileGameVenue.localizable, font: .interBold(size: 16))
                                if let activeVenues = data.specialVenueDailyRechargeRule?.activeVenue {
//                                    let groupedVenues = Dictionary(grouping: activeVenues, by: { $0.categoryName ?? "-" })
                                    
                                    VStack {
                                        HStack(spacing: 0) {
                                            ForEach(0..<gameVenueColumn.count, id: \.self) { i in
                                                CustomText(gameVenueColumn[i].localizable,
                                                           textColor: .white,
                                                           font: .interBold(size: 12),
                                                           align: .center)
                                                .frame(maxWidth: i == 0 ? 120 : .infinity, maxHeight: .infinity)
                                                .border(Color.mainBorder, width: 0.5)
                                            }
                                        }
                                        .frame(width: UIScreen.screenWidth - 32, height: 43)
                                        .background(Color.main)
                                        
                                        VStack(spacing: 0) {
                                            HStack(spacing: 0) {
                                                CustomText(activeVenues.categoryName ?? "", textColor: .main, font: .interRegular(size: 12))
                                                    .frame(maxWidth: 120, maxHeight: .infinity)
                                                    .border(Color.mainBorder, width: 0.5)
                                                
                                                CustomText(activeVenues.gameVenueName ?? "",
                                                           textColor: .main,
                                                           font: .interRegular(size: 12))
                                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                .padding(5)
                                                .border(Color.mainBorder, width: 0.5)
                                            }
                                            .frame(minHeight: 45)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.top, -8)
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .stroke(Color.main, lineWidth: 1)
                                    )
                                    .cornerRadius(Dimens.cornerRadius)
                                }
                                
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
                                    CustomText("\(mobileActivityDetailsZone.localizable):", font: .interBold(size: 16))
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
                    .refreshable {
                        getActivityDetails()
                    }
                }
            }
            .padding(.horizontal, Dimens.largePadding)
        }
        .titleNav(title: viewModel.activityDetails?.activityName ?? mobileFirstDeposit.localizable)
        .onAppear {
            getActivityDetails()
        }
        .background(NavigationLink("", destination: LoginView(), isActive: $showLoginScreen).hidden())
    }
    
    func getActivityDetails() {
        if Configuration.openDepostiView {
            Configuration.openDepostiView = false
        }
        viewModel.getActivityDetails(activityId: self.activityId, completion: {
            
        })
        
        if UserDataManager.shared.isUserLoggedIn() {
            viewModel.getRechargeJoinInfo(activityId: self.activityId)
        }
    }
}
