//
//  RechargeBonusActivityView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 16/09/24.
//

import SwiftUI

struct RechargeBonusActivityView: View {
    @State var finishedNumbers: Int = 0
    var activityId: Int
    var title: String
    @State var openLogin: Bool = false
    @State var openAddBankCardView: Bool = false
    @State var showBindCardAlert: Bool = false
    @StateObject var viewModel = ActivityViewModel()
    @Environment(\.presentationMode) private var presentationMode
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    @StateObject var memberViewModel = MemberViewModel()
    @StateObject var mainViewModel = MainViewModel()
    @StateObject var homeViewModel = HomeViewModel()
    @EnvironmentObject var alertManager: GlobalAlertManager
    var body: some View {
        ZStack {
            Color.commonBg.ignoresSafeArea()
            Image(.newHomeBackground)
                .resizable()
            VStack {
                if viewModel.isRegisterActivityLoading {
                    RegisterActivityShimmer()
                } else {
                    ScrollView(showsIndicators: false) {
                        if let data = viewModel.activityDetails {
                            
                            VStack(alignment: .leading) {
                                CustomImageView(
                                    imageUrl: data.appListPic ?? "",
                                    placeHolder: .bannerPlaceHolder,
                                    imageSize: CGSize(width: (UIScreen.screenWidth-32), height: (UIScreen.screenWidth-32)/3),
                                    cornerRadius: Dimens.cornerRadius)
                                .frame(height: (UIScreen.screenWidth-32)/3)
                                .padding(.bottom, 10)
                                
                                VStack(alignment: .leading, spacing: 0) {
                                    CustomText(data.activityName ?? "", textColor: .commonText, font: .interBold(size: 16))
                                    CustomText(data.activityMainTitle ?? "", textColor: .commonText, font: .interRegular(size: 16))
                                }
                                
                                .padding(.bottom, 3)
                                VStack(alignment: .leading, spacing: 0) {
                                    // MARK: keep it because requirement of this is not clear
                                    let openConditionType =  data.periodType ?? -1
                                    let strActivity = openConditionType == 1 ? "\(mobileShortTermEffective.localizable)" : "\(mobileLongTermEffective.localizable)"
                                    CustomText("\(mobileActivityTime.localizable): \(strActivity)", font: .interRegular(size: 12))
                                        .padding(.bottom, 2)
                                    let activityTime = "\(Utilize.formatActivityTime(start: data.activityTimeStart ?? "", end: data.activityTimeEnd ?? ""))"
                                    CustomText(
                                        "\(mobileEventPeriod.localizable): \(activityTime)",
                                        textColor: .commonText,
                                        font: .interRegular(size: 12)
                                    )
                                }.padding(.bottom, 5)
                                CustomText("\(mobileWhoCanParticipate.localizable) \(data.target == 0 ? mobileAllSiteMember.localizable : mobileSpecificMember.localizable)")
//                                .padding(.top, 5)
                                if viewModel.isActivityStarted || viewModel.isActivityCompleted {
                                    if (viewModel.registerActivityCustomerInfo?.participationFlag ?? false) {
                                        HStack(spacing: 10) {
                                            CounterView(
                                                progress: viewModel.leftProgress,
                                                total: "\(data.rechargeAndRegisterRule?.getAwardDaySumRechargeAmount ?? 0)",
                                                finishedNumbers: viewModel.isActivityStarted ? viewModel.registerActivityCustomerInfo?.cumulativeEffectiveFlow ?? 0.00 : 0,
                                                text: mobileTodayTurnover.localizable
                                            )
                                            
                                            CounterView(
                                                progress: viewModel.rightProgress,
                                                total: "\(data.rechargeAndRegisterRule?.getAwardSingleRechargeAmount ?? 0)",
                                                finishedNumbers: viewModel.isActivityStarted ? viewModel.registerActivityCustomerInfo?.maxSingleRecharge ?? 0.00 : 0,
                                                text: mobileTodayDeposit.localizable
                                            )
                                            
                                        }
                                        HStack {
                                            CustomText(mobileTipsMeetAnyOfTheConditionsTo.localizable, textColor: .commonText, font: .interRegular(size: 12))
                                            Spacer()
                                        }
                                        .padding(.top, 6)
                                        .padding(.bottom, 10)
                                        
                                        let size = ((UIScreen.screenWidth-(Dimens.largePadding*2) - (11*3))/4)
                                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 11), count: 4), spacing: 11) {
                                            
                                            ForEach(0..<viewModel.arrAwardProgram .count, id: \.self) { i in
                                                ZStack {
                                                    Image(.dayBGImg)
                                                        .resizable()
                                                        .frame(width: size, height: 110)
                                                    VStack(spacing: 0) {
                                                        CustomText(
                                                            "\(mobileDay.localizable) \(viewModel.arrAwardProgram [i].day ?? "0")",
                                                            textColor: .activityDayCardText,
                                                            font: .interRegular(size: 12),
                                                            align: .center
                                                        )
                                                        .frame(height: 22 )
                                                        ZStack(alignment: .center) {
                                                            Image(.dayBGCenterImg)
                                                                .resizable()
                                                                .frame(width: 29, height: 29, alignment: .center)
                                                                .padding(
                                                                    .top,
                                                                    ((viewModel.isActivityStarted || viewModel.isActivityCompleted) &&
                                                                     viewModel.arrAwardProgram[i].status == .inProgress) ||
                                                                    viewModel.arrAwardProgram[i].status == .recieved ? 8 : 18
                                                                )
                                                            
                                                            Image(viewModel.showImgBaseOnStatus(awardProgram: viewModel.arrAwardProgram[i]))
                                                                .resizable()
                                                                .scaledToFit()
                                                                .frame(width: 11, height: 11, alignment: .center)
                                                                .padding(.top, ((viewModel.isActivityStarted || viewModel.isActivityCompleted)  &&
                                                                                viewModel.arrAwardProgram[i].status == .inProgress) ||
                                                                         viewModel.arrAwardProgram[i].status == .recieved ? 8 : 18)
                                                        }
                                                        
                                                        CustomText(
                                                            "\(UserPreference.shared.getUserCurrencty())\(viewModel.arrAwardProgram [i].amount ?? 0)",
                                                            textColor: .commonText,
                                                            font: .interBold(size: 13),
                                                            align: .center
                                                        )
                                                        .frame(height: 22 )
                                                        if viewModel.isActivityStarted || viewModel.isActivityCompleted {
                                                            if viewModel.arrAwardProgram[i].isToday ?? false && (
                                                                viewModel.arrAwardProgram[i].status == .inProgress || viewModel.arrAwardProgram[i].status == .recieved
                                                            ) {
                                                                CustomButton(
                                                                    title: mobileRecieve.localizable,
                                                                    font: .interRegular(size: 12),
                                                                    width: 70,
                                                                    height: 20,
                                                                    isDisabled: !viewModel.isRecieveEnabled,
                                                                    action: {
                                                                        viewModel.getRegchargeRewardReceive(activityId: self.activityId)
                                                                    }
                                                                )
                                                                .padding(.horizontal, 4)
                                                            }
                                                        }
                                                        Spacer()
                                                    }.padding(.horizontal, 6)
                                                }
                                            }
                                        }
                                    } else {
                                        selectAmountView
                                    }
                                } else {
                                    selectAmountView
                                }
                                CustomText("\(mobileEventRules.localizable) :", textColor: .commonText, font: .interBold(size: 16))
                                    .padding(.bottom, 6)
                                var contentText: AttributedString {
                                    let combinedNSAttributedString = NSMutableAttributedString()
                                    
                                    for nsAttrString in viewModel.description {
                                        combinedNSAttributedString.append(nsAttrString)
                                    }
                                    
                                    let result = AttributedString(combinedNSAttributedString)
                                    //                                    result.foregroundColor = .commonText
                                    return result
                                }
                                
                                Text(contentText)
                                    .multilineTextAlignment(.leading)
                                    .padding(.bottom, 7)
                            }
                            .padding(.top, 16)
                        } else if (viewModel.activityDetails == nil && viewModel.registerActivityCustomerInfo == nil) || viewModel.activityDetails == nil {
                            DataView(isEmpty: true, content: {})
                                .padding(.top, UIScreen.screenHeight/5)
                        }
                    }
                    .refreshable {
                        viewModel.getCustomerBaseInfo(activityId: self.activityId){ _ in }
                    }
                }
                
            }
            .padding(.horizontal, Dimens.largePadding)
            
        }
        .titleNav(title: title)
        .onAppear {
            //            viewModel.getAllDayActivity(activityId: self.activityId)
            
            self.bonusApi()
        }
//        .fullScreenCover(isPresented: $showBindCardAlert) {
//            CustomAlertView(isShowView: $showBindCardAlert, isWebView: false,
//                            title: .constant(mobileTip.localizable),
//                            subTitle: .constant(mobileYouHaveNotBindBankCardYet.localizable), content: EmptyView(),
//                            onClickConfirm: {
//                showBindCardAlert = false
//                openAddBankCardView = true
//            },
//                            onClickCancel: {})
//        }
        .background(NavigationLink("", destination: LoginView(), isActive: $openLogin).hidden())
        .background(
            NavigationLink("", destination: AddBankCardView {
                if UserDataManager.shared.getUserData()?.bindCardNumber ?? 0 == 0 {
                    memberViewModel.getUserData {
                        if memberViewModel.userData?.bindCardNumber ?? 0 == 1 {
                            mainViewModel.getMerchantInfoByDomainName {
                                if Configuration.isTelegramRechargeActive {
                                    homeViewModel.getTelegramList {
                                    }
                                }
                            } failure: {}

                        }
                        
                    }
                 }
            }, isActive: $openAddBankCardView).hidden()
        )
    }
    func bonusApi() {
        
        viewModel.isRegisterActivityLoading = true
        
        if UserDataManager.shared.isUserLoggedIn() == true {
            
            viewModel.getCustomerBaseInfo(activityId: self.activityId) { success in
                if success {
                    viewModel.getActivityDetails(activityId: activityId) {
                        viewModel.isRegisterActivityLoading = false
                    }
                } else {
                    viewModel.isRegisterActivityLoading = false
                }
            }
        } else {
            viewModel.getActivityDetails(activityId: activityId) {
                viewModel.isRegisterActivityLoading = false
            }
        }
    }
    var selectAmountView: some View {
        VStack {
            HStack {
                Spacer()
                Image(.treasureImg)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 160, height: 200)
                Spacer()
            }
            .padding(.bottom, 10)
            .padding(.top, 10)
            
            CustomButton(title: mobileRechargeToJoin.localizable, isDisabled: !viewModel.isActivityStarted || viewModel.isActivityCompleted) {
                if UserDataManager.shared.isUserLoggedIn() == true {
                        self.presentationMode.wrappedValue.dismiss()
                        Configuration.openDepostiView = true
                    Configuration.dailyRechargeActivityAmountModel = .init(id: self.activityId, minAmount: Double(viewModel.activityDetails?.rechargeAndRegisterRule?.rechargeAmount ?? 0))
                } else {
                    isShowRedEnvelopIc = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        openLogin = true
                    }
                }
            }
            .padding(.bottom, 5)
            HStack {
                Spacer()
                let amount = viewModel.activityDetails?.rechargeAndRegisterRule?.rechargeAmount ?? 0
                let str = mobileMakeDepositToParticipate.localizable.replacingOccurrences(of: "%", with: "\(amount)")
                CustomText(str)
                Spacer()
            }
            .padding(.bottom, 8)
            
        }
    }
}
