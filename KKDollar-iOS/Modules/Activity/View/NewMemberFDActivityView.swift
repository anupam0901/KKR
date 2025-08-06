//
//  NewMemberFDActivityView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 22/04/25.
//

import SwiftUI

struct NewMemberFDActivityView: View {
    var activityId: Int
    @State private var showLoginScreen = false
    @AppStorage("isShowRedEnvelopIc") private var isShowRedEnvelopIc: Bool = false
    @EnvironmentObject private var viewModel: ActivityViewModel
    @EnvironmentObject private var alertManager: GlobalAlertManager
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
                                let vipLevel = data.dailyFirstRecharge?.vipLevel ?? 0
                                CustomImageView(
                                    imageUrl: data.appListPic ?? "",
                                    placeHolder: .bannerPlaceHolder,
                                    imageSize: CGSize(width: (UIScreen.screenWidth-32), height: (UIScreen.screenWidth-32)/3),
                                    cornerRadius: Dimens.cornerRadius)
                                .frame(height: (UIScreen.screenWidth-32)/3)
                                .padding(.bottom, 10)
                                
                                CustomText(data.activityName ?? "", font: .interBold(size: 16))
                                CustomText(data.activityMainTitle ?? "", font: .interRegular(size: 16))
                                
                                if let sTime = data.activityTimeStart, let eTime = data.activityTimeEnd {
                                    CustomText("\(mobileEventPeriod.localizable): \(sTime) (GMT+8) \(mobileTo.localizable) \(eTime) (GMT+8)",
                                               font: .interRegular(size: 12)).padding(.vertical, 3)
                                } else if let sTime = data.activityTimeStart {
                                    CustomText("\(mobileEventPeriod.localizable): \(sTime) (GMT+8)", font:
                                            .interRegular(size: 12)).padding(.vertical, 3)
                                }
                                
                                CustomText("\(mobileWhoCanParticipate.localizable) \(data.target == 0 ? mobileAllSiteMember.localizable : mobileSpecificMember.localizable)")
                                    .padding(.bottom, 3)
                                
                                if let vipLevel = data.dailyFirstRecharge?.vipLevel {
                                    if viewModel.activityType != 12 {
                                        CustomText(
                                            "\(mobileVipLevelRequirement.localizable) ：VIP\(vipLevel) \(mobileAboveCanParticipate.localizable)",
                                            font: .interRegular(size: 12)
                                        )
                                        .padding(.bottom, 5)
                                    }
                                }
                                
                                // MARK: Activity Participated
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
                                    .padding([.top], 6)
                                } else {
                                    if viewModel.newMemberFDJoinInfoModel != nil {
                                        CustomButton(
                                            title: isEnableButton() ?
                                            mobileAlreadyParticipated.localizable : mobileRechargeToJoin.localizable,
                                            isOutline: false,
                                            font: .interSemiBold(size: 16),
                                            height: 46,
                                            isDisabled: isEnableButton() ? true : false
                                        ) {
                                            if data.dailyFirstRecharge != nil && UserDataManager.shared.isUserLoggedIn() == true {
                                                if vipLevel > UserDataManager.shared.getUserData()?.level ?? 0 {
                                                    alertManager.showAlert(
                                                        type: .none, title: mobileOops.localizable,
                                                        subTitle: mobileVipLevelNotEnough.localizable, confirmButtonTitle: "",
                                                        onConfirm: {
                                                            
                                                        },
                                                        onCancel: { }
                                                    )
                                                    return
                                                }
                                            }
                                            self.presentationMode.wrappedValue.dismiss()
                                            Configuration.openDepostiView = true
                                            if let dailyFirstRecharge = data.dailyFirstRecharge {
                                                Configuration.dailyRechargeActivityAmountModel = .init(id: self.activityId, minAmount: Double(dailyFirstRecharge.rechargeFloor ?? 0))
                                            } else if let newMember = data.newMemberFirstRecharge {
                                                Configuration.dailyRechargeActivityAmountModel = .init(id: self.activityId, minAmount: Double(newMember.rechargeFloor ?? 0))
                                            }
                                        }
                                        .padding([.top], 6)
                                        
                                    }
                                }
                                
                                // MARK: Activity Content
                                if let dailyFirstRecharge = data.dailyFirstRecharge {
                                    CustomText(mobileActivityContent.localizable, font: .interBold(size: 16))
                                        .padding(.top, 8)
                                    let participationLimit = UserDataManager.shared.isUserLoggedIn()
                                    ? "\(viewModel.newMemberFDJoinInfoModel?.rechargeTimes ?? 0)/\(dailyFirstRecharge.dailyTimes ?? 0)"
                                    : "\(dailyFirstRecharge.dailyTimes ?? 0)"
                                    VStack(spacing: 0) {
                                        ActivityContentRow(title: mobileMinRecharge, value: "\(dailyFirstRecharge.rechargeFloor ?? 0)")
                                        ActivityContentRow(title: mobileDailyParticipationLimit, value: participationLimit)
                                    }
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                            .stroke(Color.main, lineWidth: 1)
                                    )
                                    .cornerRadius(Dimens.cornerRadius)
                                } else if let newMember = data.newMemberFirstRecharge {
                                    CustomText(mobileActivityContent.localizable, font: .interBold(size: 16))
                                        .padding(.top, 8)
                                    VStack(spacing: 0) {
                                        ActivityContentRow(title: mobileMinRecharge, value: "\(newMember.rechargeFloor ?? 0)")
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
                        viewModel.getNewMemberFDJoinInfo(activityId: self.activityId)
                    }
                }
    }
    
    func isEnableButton() -> Bool {
        if let flag = viewModel.newMemberFDJoinInfoModel?.rechargeFlag {
            if flag {
                return true
            } else { return false }
        } else {
            if (viewModel.newMemberFDJoinInfoModel?.rechargeTimes ?? 0 > 0)
                && viewModel.activityDetails?.dailyFirstRecharge?.dailyTimes == viewModel.newMemberFDJoinInfoModel?.rechargeTimes {
                return true
            } else {
                return false
            }
        }
    }
}
