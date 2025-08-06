//
//  MemberView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 7/8/23.
//

import SwiftUI

struct MemberView: View {
    @EnvironmentObject var mainViewModel: MainViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    @EnvironmentObject var memberVM: MemberViewModel
    @EnvironmentObject var userDataManager: UserDataManager
    @EnvironmentObject var alertManager: GlobalAlertManager
    @State private var openAddBankCardView: Bool = false
    @SceneStorage("isRedDotVIP") var isRedDotVIP: Bool = false
    @AppStorage("isShowBalance") var isShowBalance: Bool = true
    @State private var isBalanceLoading: Bool = false
    @State private var isNavToWithdrawal: Bool = false
    var openAlertForBankCard: () -> Void
    var body: some View {
        ZStack(alignment: .top) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
            Image(.memberHeaderBgImg)
                .resizable()
                .ignoresSafeArea()
                .frame(width: UIScreen.screenWidth, height: 170)
            VStack(spacing: 0) {
                VStack(spacing: Dimens.largePadding) {
                    if memberVM.isLoading {
                        MemberShimmer()
                    } else {
                        HStack(spacing: Dimens.largePadding) {
                            ZStack(alignment: .bottomTrailing) {
                                Image(.profileDummyImg)
                                    .resizable()
                                    .frame(width: 75, height: 75)
                                    .clipShape(.circle)
                                ZStack(alignment: .trailing) {
                                    Image(.vipFrame)
                                    Text("VIP \(userDataManager.getUserData()?.level ?? 0)")
                                        .font(.system(size: 10, weight: .bold))
                                        .italic()
                                        .foregroundColor(.black)
                                        .padding(.trailing, 3)
                                }
                                .padding([.bottom], 3)
                            }
                            VStack(alignment: .leading) {
                                HStack(spacing: Dimens.largePadding) {
                                    // MARK: Username or name
                                    CustomText(
                                        userDataManager.getUserData()?.name ?? "",
                                        textColor: .white,
                                        font: .interBold(size: userDataManager.getUserData()?.name?.count ?? 0 > 10 ? 19 : 24)
                                    )
                                    
                                    // MARK: Eye Toggle
                                    Button {
                                        isShowBalance.toggle()
                                    } label: {
                                        Image(isShowBalance ? .eyeOpenIc : .eyeCloseIc)
                                    }
                                    
                                    // MARK: Refresh Button Icon
                                    Button {
                                        isBalanceLoading = true
                                        memberVM.getUserMoneyData { data in              
                                            isBalanceLoading = false
                                            memberVM.balanceAmount = 0
                                            increaseNumber(to: Double(userDataManager.getUserMoney()?.money ?? "") ?? 0)
                                            if let chipMoneyStr = Float(data?.washCode ?? "0.00") {
                                                if chipMoneyStr > 0 {
                                                    mainViewModel.isRedDotRolling = true
                                                } else {
                                                    mainViewModel.isRedDotRolling = false
                                                }
                                            }
                                        }
                                    } label: {
                                        Image(.refreshIc)
                                            .rotationEffect(.degrees(isBalanceLoading ? 360 : 0))
                                    }
                                }
                                .frame(height: 16)
                                .padding(.top, 3)
                                
                                // MARK: Balance Amount or money
                                Group {
                                    if isShowBalance {
                                        if isBalanceLoading {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            HStack(alignment: .top, spacing: 0) {
                                                CustomText(UserPreference.shared.getUserCurrencty(), textColor: .white, font: .interBold(size: 20))
                                                CustomText(memberVM.balanceAmount.formatedAmount, textColor: .white, font: .interExtraBold(size: 32))
                                            }
                                        }
                                    } else {
                                        Color.white.opacity(0.5)
                                            .frame(width: 100, height: 35)
                                            .cornerRadius(10)
                                    }
                                }
                                .frame(height: 35)
                                
                                HStack {
                                    CustomText("\(mobileUnfinishedRolling.localizable):", textColor: .white.opacity(0.5), font: .interRegular(size: 16))
                                    if isShowBalance {
                                        CustomText("\(UserPreference.shared.getUserCurrencty())\((Double(userDataManager.getUserMoney()?.unfinshTurnover ?? "") ?? 0.0).formatedAmount)",
                                                   textColor: .white, font: .interSemiBold(size: 16))
                                    } else {
                                        Color.white.opacity(0.5)
                                            .frame(width: 50, height: 16)
                                            .cornerRadius(5)
                                    }
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, Dimens.largePadding)
                    }
                    self.threeButtonView
                }
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(mobileWalletAndTransaction.localizable)
                            .font(.robotoBold(size: 16))
                            .foregroundColor(Color.memberSectionTitle)
                        VStack(spacing: 0) {
                            SettingCell(icon: .myWalletIc, title: mobileMyWallet.localizable, destination: MyWalletView())
                            SettingCell(icon: .commissionIc, title: mobileRolling.localizable, 
                                        isRedDot: mainViewModel.isRedDotRolling, destination: RollingView().environmentObject(mainViewModel))
                            SettingCell(icon: .bankCardIc, title: mobileBankCardsAndDigitalWallets.localizable, destination: AddBankCardView())
                            SettingCell(icon: .depositHistoryIc, title: mobileDepositHistory.localizable, destination: DepositHistoryView())
                            SettingCell(icon: .balanceSummaryIc, title: mobileBalanceSummary.localizable, destination: BalanceSummaryView())
                            SettingCell(icon: .turnOverHistoryIc, title: mobileTurnoverHistory.localizable, destination: TurnOverHistoryView())
                            SettingCell(icon: .withdrawHistoryIc, title: mobileWithdrawalHistory.localizable, destination: WithdrawalHistoryView())
                            SettingCell(icon: .prizeClaimIc, title: mobilePrizeClaim.localizable, isLast: true, destination: PrizeClaimView())
                        }
                        .padding(.horizontal, 16)
                        .background(Color.cardBg)
                        .cornerRadius(16)
                        
                        Text(mobileSecurityAndSupport.localizable)
                            .font(.robotoBold(size: 16))
                            .foregroundColor(Color.memberSectionTitle)
                        VStack(spacing: 0) {
                            if Configuration.authSettings?.everyoneSwitch ?? false {
                                SettingCell(icon: .agentCenterIc, title: mobileAgentCenter.localizable, destination: AgentCenterView())
                            }
                            SettingCell(icon: .securityCenterIc, title: mobileSecurityCenter.localizable,
                                        destination: SecurityCenterView(isFromSettings: .constant(false)).environmentObject(userDataManager))
                            SettingCell(icon: .vipIc, title: mobileVip.localizable.uppercased(),
                                        isRedDot: isRedDotVIP, destination: VIPView().environmentObject(mainViewModel))
                            SettingCell(icon: .infoCenterIc, title: mobileSystemAnnouncement.localizable, isLast: true,
                                          destination: InformationCenterView(annouceumentList: $homeViewModel.announcement))
                        }
                        .padding(.horizontal, 16)
                        .background(Color.cardBg)
                        .cornerRadius(16)
                        
                        Text(mobileAppSetting.localizable)
                            .font(.robotoBold(size: 16))
                            .foregroundColor(Color.memberSectionTitle)
                        VStack(spacing: 0) {
                            SettingCell(icon: .settingIc, title: mobileSetting.localizable, destination: SettingView()
                                .environmentObject(mainViewModel)
                                .environmentObject(userDataManager)
                            )
                            SettingCell(icon: .appDownload, title: mobileAppDownload.localizable, isLast: true, destination: AppDownloadView())
                        }
                        .padding(.horizontal, 16)
                        .background(Color.cardBg)
                        .cornerRadius(16)
                               
                        HStack {
                            Spacer()
                            CustomText("\(mobileVersion.localizable) \(appVersion ?? "") \(Constants.name)", textColor: .commonGray, font: .roboto(size: 12))
                            Spacer()
                        }
                    }
                    .padding(16)
                }
            }
        }
        .titleNav(title: "", isSubView: false)
        
        .onAppear {
            if UserDataManager.shared.isUserLoggedIn() == true {
                    memberVM.isLoading = true
                    let group = DispatchGroup()
                    
                    group.enter()
                    memberVM.getUserData {
                        group.leave()
                    }
                    
                    group.enter()
                    memberVM.getUserMoneyData { data in
                        memberVM.balanceAmount = Double(userDataManager.getUserMoney()?.money ?? "") ?? 0
                        if let chipMoneyStr = Float(data?.washCode ?? "0.00") {
                            if chipMoneyStr > 0 {
                                mainViewModel.isRedDotRolling = true
                            } else {
                                mainViewModel.isRedDotRolling = false
                            }
                        }
                        group.leave()
                    }
                    
                    group.notify(queue: .main) {
                        DispatchQueue.main.asyncAfter(deadline: .now()+0.5) {
                            memberVM.isLoading = false
                            
                            if Configuration.isAutoLogout {
                                mainViewModel.selectedTab = 0
                            }
                          
                        }
                    }
            } else {
                if Configuration.isAutoLogout {
                    mainViewModel.selectedTab = 0
                }
            }
        }
        .background(
            NavigationLink("", destination: AddBankCardView(), isActive: $openAddBankCardView).hidden()
        )
    }

    @ViewBuilder
    private var threeButtonView: some View {
        HStack {
            VerticalIconButton(icon: .memberRestoreIc, title: mobileRestore.localizable, isHidden: false) {
//                CustomLoader.show(autoHide: true)
                memberVM.requestOneKeyRestore { _ in
                    memberVM.getUserMoneyData { data in
                        CustomLoader.hide()
                        isBalanceLoading = false
                        memberVM.balanceAmount = 0
                        increaseNumber(to: Double(userDataManager.getUserMoney()?.money ?? "") ?? 0)
                        if let chipMoneyStr = Float(data?.washCode ?? "0.00") {
                            if chipMoneyStr > 0 {
                                mainViewModel.isRedDotRolling = true
                            } else {
                                mainViewModel.isRedDotRolling = false
                            }
                        }
                    }
                }
            }
            VerticalIconButton(
                icon: .memberDepositIc,
                title: mobileDeposit.localizable,
                isHidden: !Configuration.isRechargeConfigOnlineActive &&
                !Configuration.isRechargeConfigOfflineActive &&
                !Configuration.isRechargeConfigVirtualCoinActive) {
                    mainViewModel.selectedTab = 2
                    
                }
            VerticalIconButton(
                icon: .memberWithdrawIc,
                title: mobileWithdraw.localizable,
                isHidden: !Configuration.isDepositConfigBankcardActive &&
                !Configuration.isDepositConfigVirtualCoinActive) {
                    isNavToWithdrawal = true
                }
            .background(
                NavigationLink("", isActive: $isNavToWithdrawal) {
                    WithdrawView()
                        .environmentObject(memberVM)
                        .environmentObject(homeViewModel)
                        .environmentObject(alertManager)
                }
            )
        }
        .padding(.vertical, 16)
        .background(Color.cardBg)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 5)
        .padding(.horizontal, 16)
    }
    
    private func increaseNumber(to amount: Double) {
        let incrementAmount = amount - memberVM.balanceAmount
        let incrementSteps = 20 // Control the smoothness of the animation
        
        // Reset and start animating
        var currentStep = 0
        Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { timer in
            if currentStep >= incrementSteps {
                timer.invalidate() // Stop the timer once the animation is complete
            } else {
                memberVM.balanceAmount += incrementAmount / Double(incrementSteps)
                currentStep += 1
            }
        }
    }
}
