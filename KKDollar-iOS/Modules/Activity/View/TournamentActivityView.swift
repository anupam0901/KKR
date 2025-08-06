//
//  TournamentMainView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 16/09/24.
//

import SwiftUI

struct TournamentMainView: View {
    var activityId: Int
    @State private var showLoginScreen = false
    @State private var showDepositScreen = false
    @StateObject var viewModel = ActivityViewModel()
    let vipLevelColumn = [mobileSerielNumber.localizable,
                          mobileApplicationFee.localizable,
                          mobileLimitedPrincipal.localizable,
                          mobileBonusCodeMultiple.localizable]
    let gameVenueColumn = [mobileCategory.localizable,
                           mobileGameVenue.localizable]
    @EnvironmentObject var alertManager: GlobalAlertManager
    @State private var scrollOffset: CGFloat = 0
    @AppStorage("isBlur") private var isBlur = false
    @State private var selectedAmount: Int = 0
    @State private var alertMessageAmountDeduction: String = ""
    @State private var showingSheet = false
    @State private var showingDepositAlert = false
    @State private var showingAmountDeductionAlert = false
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
                    TournamentActivityShimmer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading) {
                            if let data = viewModel.activityDetails {
                                let vipLevel = data.activeTemplateRule?.vipLevel ?? 0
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
                                
                                if UserDataManager.shared.isUserLoggedIn() == false {
                                    CustomButton(
                                        title: mobileJoinNow.localizable,
                                        isOutline: false,
                                        font: .interSemiBold(size: 16),
                                        height: 46,
                                        isDisabled: viewModel.isActivityCompleted || viewModel.isActivityStarted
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
                                            isDisabled: data.joinFlag || viewModel.isActivityCompleted || viewModel.isActivityStarted
                                        ) {
                                            if UserDataManager.shared.isUserLoggedIn() == true {
                                            if vipLevel <= UserDataManager.shared.getUserData()?.level ?? 0 {
                                                showingSheet.toggle()
                                            } else {
//                                                self.showAlert = true
                                                alertManager.showAlert(
                                                    type: .none, title: mobileOops.localizable,
                                                    subTitle: mobileVipLevelNotEnough.localizable, confirmButtonTitle: "",
                                                    onConfirm: {
                                                      
                                                    },
                                                    onCancel: { }
                                                )
                                            }
                                            } else {
                                                isShowRedEnvelopIc = false
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                    showLoginScreen = true
                                                }
                                            }
                                        }
                                        .padding([.top, .bottom], 10)
                                        if data.joinFlag,
                                            let incentives = viewModel.activityDetails?.activeTemplateRule?.incentives {
                                            
                                           let selectedActivity = incentives.filter({ $0.amount == data.level }).first
                                            TournamentJoinView(isBlur: $isBlur, activityId: activityId, viewModel: viewModel, data: data, selectedActivity: selectedActivity) {
                                                getActivityDetails()
                                            }
                                            .padding(16)
                                            .background(Color.agentCardBG)
                                            .cornerRadius(Dimens.cornerRadius, corners: .allCorners)
                                        }
                                    }
                                }
                                
                                CustomText(mobileActivityContent.localizable, font: .interBold(size: 16))
                                    .padding(.top, 8)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 0) {
                                        ForEach(0..<vipLevelColumn.count, id: \.self) { i in
                                            CustomText(vipLevelColumn[i].localizable,
                                                       textColor: .white,
                                                       font: .interBold(size: 12),
                                                       align: .center)
                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                            .padding(5)
                                            .border(Color.mainBorder, width: 0.5)
                                        }
                                    }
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
                                                        
                                                        let entryFee = Utilize.formatToCurrency(Double(incentives[i].entryFee ?? 0))
                                                        CustomText(entryFee, textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                        
                                                        let amount = Utilize.formatToCurrency(Double(incentives[i].amount ?? 0))
                                                        CustomText(amount, textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                        
                                                        let magnification: Double = incentives[i].magnification ?? 0.0
                                                        CustomText("\(magnification)", textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                    }
                                                    .frame(minHeight: 45)
                                                    .frame(width: UIScreen.screenWidth - 32)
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
                                    .padding(.top, 8)
                                if let activeVenues = data.activeTemplateRule?.activeVenues {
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
                                                
                                                ForEach(0..<activeVenues.count, id: \.self) { i in
                                                    HStack(spacing: 0) {
                                                        CustomText("\(activeVenues[i].categoryName ?? "-")", textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: 120, maxHeight: .infinity)
                                                            .border(Color.mainBorder, width: 0.5)
                                                        CustomText("\(activeVenues[i].gameVenueName ?? "-")", textColor: .main, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                            .padding(5)
                                                            .border(Color.mainBorder, width: 0.5)
                                                    }
                                                    .frame(minHeight: 45)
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
                    .refreshable {
                        getActivityDetails()
                    }
                }
            }
            .padding(.horizontal, Dimens.largePadding)
        }
        .titleNav(title: viewModel.activityDetails?.activityName ?? mobileTournament.localizable)
        .onAppear {
            getActivityDetails()
        }
      
//        .fullScreenCover(isPresented: $showingDepositAlert) {
//            CustomAlertView(isShowView: $showingDepositAlert, isWebView: false,
//                            title: .constant(mobileDeposit.localizable),
//                            subTitle: .constant(mobileDontHaveEnoughBalanceRechargeFirst.localizable), content: EmptyView(), onClickConfirm: {
//                // Open depost screen
//                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
//                    self.showDepositScreen = true
//                })
//            }, onClickCancel: {
//                debugPrint("Cancel clicked")
//            })
//        }
//        .fullScreenCover(isPresented: $showingAmountDeductionAlert) {
//            CustomAlertView(isShowView: $showingAmountDeductionAlert, isWebView: false,
//                            title: .constant(mobileDeposit.localizable),
//                            subTitle: $alertMessageAmountDeduction,
//                            content: EmptyView(), onClickConfirm: {
//                self.joinActivity()
//            },
//                            onClickCancel: {
//                debugPrint("Cancel clicked")
//            })
//        }
        .fullScreenCover(isPresented: $showingSheet) {
            TournamentSelectionView(isShowView: $showingSheet,
                                    isBlur: $isBlur, intenciveMethod: viewModel.activityDetails?.activeTemplateRule?.incentiveMethods ?? -1,
                                    incentives: viewModel.activityDetails?.activeTemplateRule?.incentives ?? [],
                                    onClickConfirm: { item in
                self.selectedAmount = item.amount ?? 0
                let str = mobileAmountDeductFromWallet.localizable.replacingOccurrences(of: "%", with: Utilize.formatToCurrency(Double(item.entryFee ?? 0)))
                self.alertMessageAmountDeduction = str
                self.checkUserBalanceAndJoinActivity(amount: item.entryFee ?? 0)
            })
        }
//        .fullScreenCover(isPresented: $showAlert) {
//            CustomAlertView(isShowView: $showAlert, isWebView: false,
//                            title: .constant("Oopss!!"),
//                            subTitle: .constant(mobileVipLevelNotEnough.localizable),
//                            confirmButtonTitle: "",
//                            content: EmptyView(), onClickConfirm: {
//            },
//                            onClickCancel: {
//            })
//        }
        .background(NavigationLink("", destination: LoginView(), isActive: $showLoginScreen).hidden())
        .background(NavigationLink("", destination: DepositsView(isFromTabView: false), isActive: $showDepositScreen).hidden())
    }
    
    func joinActivity() {
        let dict = [
            "activityId": activityId,
            "amount": self.selectedAmount
        ]
        viewModel.joinActivity(dict: dict) { isSucess in
            if isSucess {
                withAnimation {
                    showingSheet = false
                    getActivityDetails()
                    // MARK: removed because of bug 6196
//                    self.isBlur = true
                }
            } else {
//                showingSheet = false
                AlertMessage.shared.showAlertTopOnView(message: viewModel.failMsg)
            }
        }
    }
    
    func checkUserBalanceAndJoinActivity(amount: Int) {
        // get balance from API
        viewModel.getUserMoneyData { data in
            if let data = data, let money = data.money {
                let tournamentAmount: Double = Double(amount)
                let balanceAmount: Double = Double(money) ?? 0.0
                if balanceAmount >= tournamentAmount {
                    withAnimation {
                        showingSheet = false
//                        showingAmountDeductionAlert = true
                        alertManager.showAlert(
                            type: .none, title: mobileDeposit.localizable,
                            subTitle: alertMessageAmountDeduction,
                            onConfirm: {
                                self.joinActivity()
                            },
                            onCancel: { }
                        )
                    }
                } else {
                    withAnimation {
                        showingSheet = false
//                        showingDepositAlert = true
                        alertManager.showAlert(
                            type: .none, title: mobileDeposit.localizable,
                            subTitle: mobileDontHaveEnoughBalanceRechargeFirst.localizable,
                            onConfirm: {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
                                    self.showDepositScreen = true
                                })
                            },
                            onCancel: { }
                        )
                    }
                }
            }
        }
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

struct TournamentJoinView: View {
    @Binding var isBlur: Bool
    @State var activityId: Int
    @State var viewModel: ActivityViewModel
    @State var data: ActivityJoinInfoModel
    @State var selectedActivity: Incentives?
    var onCallSuccessAPi: () -> Void
    @State private var alertMessage: String = ""

    @State private var isShowClaimAlert: Bool = false
    @State private var isShowSheet: Bool = false
    let joinActivityColumn = [mobileStatus.localizable,
                              mobileBonusReward.localizable,
                              mobileYourRanking.localizable,
                              mobileGiftBonus.localizable,
                              mobileRollingMultiple.localizable]
    var body: some View {
        VStack(spacing: 16) {
            if viewModel.activityDetails?.activityStatusEnum == .notStarted ||
                viewModel.activityDetails?.activityStatusEnum == .running { // "In Progress"
                HStack {
                    CustomText(mobileStatus.localizable, font: .interRegular(size: 12))
                    Spacer()
                    if viewModel.activityDetails?.activityStatusEnum == .notStarted {
                        CustomText(mobileNotStarted.localizable, font: .interBold(size: 18))
                    } else {
                        CustomText(mobileInProgress.localizable, textColor: .green, font: .interBold(size: 18))
                    }
                }
                .padding([.leading, .trailing], 8)
                .frame(height: 44)
                .overlay(
                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
                
                HStack {
                    CustomText(mobileTurnoverTarget.localizable,
                               font: .interRegular(size: 12))
                    Spacer()
                    CustomText("\(Utilize.formatToCurrency(Double(selectedActivity?.amount ?? 0)))",
                               font: .interBold(size: 18))
                }
                .padding([.leading, .trailing], 8)
                .frame(height: 44)
                .overlay(
                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
            } else if viewModel.activityDetails?.activityStatusEnum == .ended { // "Complated"
                ForEach(0..<joinActivityColumn.count, id: \.self) { i in
                    HStack {
                        CustomText("\(joinActivityColumn[i])",
                                   font: .interRegular(size: 12))
                        Spacer()
                        if i == 0 {
                            CustomText(mobileCompleted.localizable, textColor: .red, font: .interBold(size: 18))
                        } else if i == 1 {
                            CustomText("\(Utilize.formatToCurrency(Double(selectedActivity?.amount ?? 0 )))",
                                       font: .interBold(size: 18))
                        } else if i == 2 {
                            CustomText("\((data.rank ?? 0) > 0 ? "\(data.rank ?? 0)" : "-")",
                                       font: .interBold(size: 18))
                        } else if i == 3 {
                            CustomText("\(Utilize.formatToCurrency(Double(data.awardAmount ?? 0.0)))",
                                       font: .interBold(size: 18))
                        } else if i == 4 {
                            CustomText("\(selectedActivity?.magnification ?? 0.0)",
                                       font: .interBold(size: 18))
                        }
                    }
                    .padding([.leading, .trailing], 8)
                    .frame(height: 44)
                    .overlay(
                        RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                            .stroke(Color.textFieldBorder, lineWidth: 1)
                    )
                }
//                let isYouWin: Bool = data.status == 1 ? true : false // 1 = you win. 0 = you are not win
//                let isClamedAmount: Bool = (data.awardAmount ?? 0) > 0 ? true : false
//                let isButtonDisable: Bool = isYouWin && isClamedAmount ? true : false
                CustomButton(
                    title: data.status == 2 ? mobileClaimed.localizable : mobileClaim.localizable,
                    isOutline: false,
                    font: .interSemiBold(size: 16),
                    height: 46,
                    isDisabled: !(data.status == 1 && data.awardAmount ?? 0 > 0) // Enable button baased on status
                ) {
                    var dict: [String: Any] = [:]
                    dict = [
                        "activityId": self.activityId
                    ]
                    viewModel.claimTournamentReward(dict: dict) { isSucess in
                        alertMessage = "\(mobileClaimedReward.localizable) : \(data.level ?? 0)"
                        if isSucess {
                           
                            viewModel.getActivityDetails(activityId: self.activityId, completion: {
                                
                            })
                            
                            if UserDataManager.shared.isUserLoggedIn() {
                                viewModel.getActivityJoinInfo(activityId: self.activityId) {
                                }
                            }
                            isShowClaimAlert = true
                        }
                    }
                }
            }
            
            CustomButton(title: mobileViewRanking.localizable, isOutline: true, font: .interSemiBold(size: 16), height: 46, bgColor: .agentCardBG) {
                isShowSheet = true
            }
            .padding(.bottom, 4)
        }
        .fullScreenCover(isPresented: $isShowClaimAlert) {
            CustomAlertView(isShowView: $isShowClaimAlert, isWebView: false,
                            title: .constant(mobileTournamentClaim.localizable),
                            subTitle: $alertMessage, confirmButtonTitle: "", content: EmptyView(), onClickConfirm: {
                self.onCallSuccessAPi()
            }, onClickCancel: {
                debugPrint("Cancel clicked")
            })
        }
        .background(NavigationLink("", destination: TournamentsRankingView(isShowView: $isShowSheet,
                                                                           activityId: activityId,
                                                                           activityAmount: selectedActivity?.amount ?? 0), isActive: $isShowSheet).hidden())
    }
}

struct TournamentSelectionView: View {
    @Binding var isShowView: Bool
    @Binding var isBlur: Bool
    var intenciveMethod: Int
    @State var incentives: [Incentives]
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
                    isBlur = false
                }
            VStack(alignment: .leading, spacing: 0) {
                CustomText(mobileSelectActivity.localizable, textColor: .main, font: .interBold(size: 18))
                    .padding(.bottom, 32)
                ScrollView(.vertical, showsIndicators: false) {
                    ForEach(Array(incentives.enumerated()), id: \.element.id) { index, item in
                        HStack(spacing: 0) {
                            VStack(alignment: .leading) {
                                CustomText(mobileApplicationFee.localizable, font: .interRegular(size: 14))
                                CustomText(mobileLimitedPrincipal.localizable, font: .interRegular(size: 14))
                                CustomText(intenciveMethod == 0 ? mobileCodingMultiple.localizable : mobileRollingMultiplier.localizable, font: .interRegular(size: 14))
                                if intenciveMethod == 0 {
                                    CustomText(mobileGiftBonus.localizable, font: .interRegular(size: 14))
                                }
                            }
                            
                            VStack(alignment: .leading) {
                                CustomText("\(Utilize.formatToCurrency(Double(item.entryFee ?? 0)))", textColor: .commonGray, font: .interRegular(size: 14))
                                CustomText("\(Utilize.formatToCurrency(Double(item.amount ?? 0)))", textColor: .commonGray, font: .interRegular(size: 14))
                                CustomText("\(item.magnification ?? 0.0)X", textColor: .commonGray, font: .interRegular(size: 14))
                                if intenciveMethod == 0 {
                                    CustomText("\((Double( item.amount ?? 0) * Double(item.entryFee ?? 0))/100)", textColor: .commonGray, font: .interRegular(size: 14))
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
                        isBlur = false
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
            self.isBlur = true
        }
    }
}

struct TournamentActivityShimmer: View {
    var body: some View {
        GeometryReader { proxy in
            VStack(alignment: .leading) {
                let size = ((UIScreen.screenWidth-(Dimens.largePadding*2) - (11*3))/4)
                ShimmerView()
                    .cornerRadius(Dimens.cornerRadius)
                    .frame(height: (UIScreen.screenWidth-32)/3)
                    .padding(.bottom, 10)
                
                ShimmerView()
                    .frame(width: 190, height: 19)
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 19)
                
                ShimmerView()
                    .frame(width: 60, height: 19)
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth/2 - 32, height: 18)
                    .padding(.top, 10)
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 18)
                ShimmerView()
                    .frame(width: 110, height: 18)
                    .padding(.bottom, 16)
                
                HStack(spacing: 10) {
                    ShimmerView()
                    ShimmerView()
                }
                .frame(width: UIScreen.screenWidth - 32, height: 70)
                ShimmerView()
                    .frame(width: 190, height: 19)
                    .padding(.bottom, 16)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 11), count: 4), spacing: 11) {
                    ForEach(0..<30, id: \.self) { _ in
                        ShimmerView()
                            .frame(width: size, height: 110)
                    }
                }
            }
            .padding(.top, Dimens.largePadding)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
    }
}
