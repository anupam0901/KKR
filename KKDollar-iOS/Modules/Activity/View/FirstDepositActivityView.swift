//
//  FirstDepositActivityView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 19/09/24.
//

import SwiftUI

struct FirstDepositActivityView: View {
    var activityId: Int
    @StateObject var viewModel = ActivityViewModel()
    let tableHeader1 = [mobileSerielNumber.localizable,
                          mobileFirstDepositAmount.localizable,
                          mobileGiftBonus.localizable,
                          mobileCodingMultiple.localizable]
    let tableHeader2 = [mobileSerielNumber.localizable,
                          mobileFirstDepositAmount.localizable,
                          mobileGiftRatio.localizable,
                          mobileCodingMultiple.localizable]
    let gameVenueColumn = [mobileCategory.localizable,
                           mobileGameVenue.localizable]
    let joinActivityColumn = [mobileFirstDepositAmount.localizable,
                              mobileGiftRatio.localizable,
                              mobileCodingMultiple.localizable, 
                              mobileGiftBonus.localizable]
    @EnvironmentObject var alertManager: GlobalAlertManager
    @State private var showLoginScreen = false
    @State private var scrollOffset: CGFloat = 0
    @State private var showingSheet = false
    @State private var showAlert = false
    @State private var selectedOption = 0
    @State private var isConfirmAlertPresented = false
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    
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
                                let vipLevel = data.activeTemplateRule?.vipLevel ?? 0
                                let incentiveMethods = data.activeTemplateRule?.incentiveMethods ?? 0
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
                                
                                if let vipLevel = data.activeTemplateRule?.vipLevel {
                                    CustomText("\(mobileVipLevelRequirement.localizable) ：VIP\(vipLevel) \(mobileAboveCanParticipate.localizable)", font: .interRegular(size: 12))
                                }
                                
                                if UserDataManager.shared.isUserLoggedIn() == false {
                                    CustomButton(
                                        title: mobileJoinNow.localizable,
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
                                    if let data = viewModel.activityJoinInfo {
                                        CustomButton(
                                            title: data.joinFlag ? mobileAlreadyParticipated.localizable : mobileJoinNow.localizable,
                                            isOutline: false,
                                            font: .interSemiBold(size: 16),
                                            height: 46,
                                            isDisabled: data.joinFlag || !viewModel.isActivityStarted || viewModel.isActivityCompleted
                                        ) {
                                            if vipLevel > UserDataManager.shared.getUserData()?.level ?? 0 {
//                                                self.showAlert = true
                                                alertManager.showAlert(
                                                    type: .none, title: mobileOops.localizable,
                                                    subTitle: mobileVipLevelNotEnough.localizable, confirmButtonTitle: "",
                                                    onConfirm: {
                                                      
                                                    },
                                                    onCancel: { }
                                                )
                                            } else {
                                                showingSheet.toggle()
                                            }
                                        }
                                        .padding([.top, .bottom], 10)
                                        
                                        if data.joinFlag,
                                           let incentives = viewModel.activityDetails?.activeTemplateRule?.incentives,
                                           let selectedActivity = incentives.filter({ $0.amount == data.level }).first {
                                            
                                            VStack(spacing: 16) {
//                                                ForEach(0..<joinActivityColumn.count, id: \.self) { i in
                                                HStack {
                                                    CustomText(mobileFirstDepositAmount.localizable,
                                                               font: .interRegular(size: 12))
                                                    Spacer()
                                                    //                                                        if i == 0 {
                                                    CustomText(Utilize.formatToCurrency(Double(selectedActivity.amount ?? 0)),
                                                               font: .interBold(size: 12))
                                                }  .padding([.leading, .trailing], 8)
                                                    .frame(height: 44)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                                            .stroke(Color.textFieldBorder, lineWidth: 1)
                                                    )
//                                                        } else if i == 1 {
                                                HStack {
                                                    CustomText(incentiveMethods == 0 ? mobileGiftRatio.localizable : mobileGiftBonus.localizable,
                                                               font: .interRegular(size: 12))
                                                    Spacer()
                                                    let bonus: String = incentiveMethods == 0
                                                    ? "\(selectedActivity.ratio ?? 0.0)%"
                                                    : Utilize.formatToCurrency(Double(selectedActivity.ratio ?? 0))
                                                    CustomText(bonus,
                                                               font: .interBold(size: 12))
                                                    
                                                } .padding([.leading, .trailing], 8)
                                                    .frame(height: 44)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                                            .stroke(Color.textFieldBorder, lineWidth: 1)
                                                    )
//                                                        } else if i == 2 {
                                                HStack {
                                                    CustomText(mobileCodingMultiple.localizable,
                                                               font: .interRegular(size: 12))
                                                    Spacer()
                                                    CustomText("\(selectedActivity.magnification ?? 0.0) X",
                                                               font: .interBold(size: 12))
                                                } .padding([.leading, .trailing], 8)
                                                    .frame(height: 44)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                                            .stroke(Color.textFieldBorder, lineWidth: 1)
                                                    )
//                                                        } else if i == 3 {
                                                HStack {
                                                    CustomText(mobileEligibleWithdrawalAmount.localizable,
                                                               font: .interRegular(size: 12))
                                                    Spacer()
                                                    CustomText(Utilize.formatToCurrency(data.awardAmount ?? 0.00),
                                                               font: .interBold(size: 12))
                                                } .padding([.leading, .trailing], 8)
                                                    .frame(height: 44)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                                            .stroke(Color.textFieldBorder, lineWidth: 1)
                                                    )
//                                                        }
//                                                    }
                                                  
//                                                }
                                                CustomButton(
                                                    title: data.status == 2 ? mobileReceived.localizable : mobileReceive.localizable,
                                                    isOutline: false,
                                                    font: .interSemiBold(size: 16),
                                                    height: 46,
                                                    isDisabled: data.status == 1 ? false : true // Enble button baased on condition
                                                ) {
                                                    print("Receive clicked")
                                                    var dict: [String: Any] = [:]
                                                    dict = [
                                                        "activityId": self.activityId
                                                    ]
                                                    viewModel.claimActivityReward(dict: dict) { isSucess in
                                                        if isSucess {
                                                            self.getActivityDetails()
                                                        }
                                                    }
                                                }
                                            }
                                            .padding(16)
                                            .background(Color.agentCardBG)
                                            .cornerRadius(Dimens.cornerRadius, corners: .allCorners)
                                        }
                                    }
                                }
                                
                                CustomText(mobileActivityContent.localizable, font: .interBold(size: 16))
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 0) {
                                        let tableHeader = (data.activeTemplateRule?.incentiveMethods ?? 0) == 1 ? tableHeader1 : tableHeader2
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
                                        if let incentives = data.activeTemplateRule?.incentives {
                                            LazyVStack(spacing: 0) {
                                                
                                                ForEach(0..<incentives.count, id: \.self) { i in
                                                    HStack(spacing: 0) {
                                                        CustomText("\(i+1)", textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                        
                                                        let amount = Utilize.formatToCurrency(Double(incentives[i].amount ?? 0))
                                                        CustomText(amount, textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                        
                                                        let bonus: String = (data.activeTemplateRule?.incentiveMethods ?? 0) == 0
                                                        ? "\(incentives[i].ratio ?? 0.0)%"
                                                        : Utilize.formatToCurrency(Double(incentives[i].ratio ?? 0))
                                                        CustomText(bonus, textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                        
                                                        let magnification: Double = incentives[i].magnification ?? 0.0
                                                        CustomText(magnification == 0.0 ? "-" : "\(magnification) X", textColor: .main, font: .interRegular(size: 12))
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
                                if let activeVenues = data.activeTemplateRule?.activeVenues {
                                    let groupedVenues = Dictionary(grouping: activeVenues, by: { $0.categoryName ?? "-" })
                                    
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
                                            LazyVStack(spacing: 0) {
                                                // Loop through the grouped dictionary without sorting the keys
                                                ForEach(groupedVenues.keys.sorted(), id: \.self) { category in
                                                    if let venues = groupedVenues[category] {
                                                        HStack(spacing: 0) {
                                                            CustomText(category, textColor: .main, font: .interRegular(size: 12))
                                                                .frame(maxWidth: 120, maxHeight: .infinity)
                                                                .border(Color.mainBorder, width: 0.5)
                                                            
                                                            CustomText(venues.map { $0.gameVenueName ?? "-" }.joined(separator: "、"),
                                                                       textColor: .main,
                                                                       font: .interRegular(size: 12))
                                                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                                .padding(5)
                                                                .border(Color.mainBorder, width: 0.5)
                                                        }
                                                        .frame(minHeight: 45)
                                                    }
                                                }
                                            }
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
        .fullScreenCover(isPresented: $showingSheet) {
            FirstDepositSelectionView(isShowView: $showingSheet,
                                      incentives: viewModel.activityDetails?.activeTemplateRule?.incentives ?? [],
                                      incentiveMethod: viewModel.activityDetails?.activeTemplateRule?.incentiveMethods ?? -1) { item in
                let dict = [
                    "activityId": activityId,
                    "amount": item.amount as Any
                ]
                viewModel.joinActivity(dict: dict) { isSucess in
                    if isSucess {
                        showingSheet = false
                        getActivityDetails()
                    } else {
//                        showingSheet = false
//                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.09, execute: {
                            AlertMessage.shared.showAlertTopOnView(message: viewModel.failMsg)
//                        Toast.showNegativeMessage(message: viewModel.failMsg)
//                        })
                       
                    }
                }
            }
        }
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
        .background(NavigationLink("", destination: LoginView(), isActive: $showLoginScreen).hidden())
    }
    
    func getActivityDetails() {
        viewModel.getActivityDetails(activityId: self.activityId, completion: {
            
        })
        
        if UserDataManager.shared.isUserLoggedIn() {
            viewModel.getActivityJoinInfo(activityId: self.activityId) {
            }
        }
    }
}

struct FirstDepositSelectionView: View {
    @Binding var isShowView: Bool
    @State var incentives: [Incentives]
    var incentiveMethod: Int
    var onClickConfirm: (Incentives) -> Void

    @AppStorage("isDarkMode") private var isDarkMode = false
    @State private var isDarkModeTemp: Bool = false
    @State var selectedIndex: Int = 0
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    isShowView = false
                }
            VStack(alignment: .leading, spacing: 0) {
                CustomText(mobileSelectActivity.localizable, textColor: .main, font: .interBold(size: 18))
                    .padding(.bottom, 32)
                ScrollView(.vertical, showsIndicators: false) {
                    ForEach(Array(incentives.enumerated()), id: \.element.id) { index, item in
                        HStack(spacing: 0) {
                            VStack(alignment: .leading, spacing: 2) {
                                CustomText(mobileFirstDepositAmount.localizable, font: .interRegular(size: 14))
                                CustomText(incentiveMethod == 0 ? mobileGiftRatio.localizable : mobileGiftBonus.localizable, font: .interRegular(size: 14))
                                CustomText(incentiveMethod == 0 ? mobileCodingMultiple.localizable : mobileRollingMultiplier.localizable, font: .interRegular(size: 14))
                                if incentiveMethod == 0 {
                                    CustomText(mobileGiftBonus.localizable, font: .interRegular(size: 14))
                                }
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                let amount: Double = Double(item.amount ?? 0)
                                CustomText(Utilize.formatToCurrency(amount), textColor: .commonGray, font: .interRegular(size: 14))
                               
                                let bonus: String = incentiveMethod == 0
                                ? "\(item.ratio ?? 0.0)%"
                                : Utilize.formatToCurrency(Double(item.ratio ?? 0))
                                CustomText(bonus, textColor: .commonGray, font: .interRegular(size: 14))
                                
                                let magnification: Double = item.magnification ?? 0.0
                                CustomText("\(magnification) X", textColor: .commonGray, font: .interRegular(size: 14))
                                let lastRow = (amount * Double(item.ratio ?? 0))/100
                                if incentiveMethod == 0 {
                                    CustomText("\(lastRow)", textColor: .commonGray, font: .interRegular(size: 14))
                                }
                            }
                            .padding(.leading, 8)
                            Spacer()
                            HStack {
                                Image(selectedIndex == index ? "CircleSelected" : "CircleUnselected")
                                    .resizable()
                                    .frame(width: 24, height: 24)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .background(Color.cardBg)
                        .onTapGesture {
                            selectedIndex = index
                        }
                        Color.panelDivider
                            .frame(height: 1)
                            .padding([.top, .bottom], 5)
                    }
                }
                .frame(maxHeight: incentives.count > 3 ? UIScreen.screenHeight/3 : CGFloat(incentives.count) * 70)
                HStack {
                    CustomButton(title: mobileCancel.localizable, isOutline: true, font: .interBold(size: 16), bgColor: .white) {
                        isShowView = false
                    }
                    Spacer()
                    CustomButton(title: mobileConfirm.localizable, font: .interBold(size: 16)) {
                        onClickConfirm(incentives[selectedIndex])
                    }
                }
                .padding(.top, 10)
            }
            .padding(16)
            .background(Color.cardBg)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.3), radius: 5)
            .padding(30)
        }
        .background(TransparentView())
        .onAppear {
            self.isDarkModeTemp = isDarkMode
        }
    }
}
