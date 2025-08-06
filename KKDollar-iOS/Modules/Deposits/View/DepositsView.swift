//
//  DepositView.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 28/8/23.
//

import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct DepositsView: View {
    enum Field: Hashable {
           case depositAmount
           case remitterName
           case referenceId
       }
    @EnvironmentObject var mainViewModel: MainViewModel
    @StateObject var depositVM = DepositViewModel()
    @State var keyboardHeight: CGFloat = 0
    // Online Offline deposit Input range
    @State var isHasQRcode: Bool = false
    @State private var onLineMinInput: Int = 10
    @State private var onLineMaxInput: Int = 20000
    @State private var offLineMinInput: Int = 30
    @State private var offLineMaxInput: Int = 50000
    @FocusState var focusedField: Field?
    @State var currencyDropDownPosition: Double = 0
    @State var isFromTabView: Bool = true
    @State var asdad: Bool = true
    @AppStorage("isBlur") var isBlur: Bool = false
    @Namespace var bottomID
    @Namespace var accountName
    @State var tabBarList: [String] = []
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
            VStack(spacing: 0) {
                if isFromTabView {
                    CustomText(mobileDeposit.localizable, font: .interBold(size: 16))
                        .toolbarEvelation()
                }
                FixedSegmentView(
                    index: $depositVM.indexTabBar,
                    items: tabBarList,
                    action: { newIndex in
                        withAnimation {
                            depositVM.indexTabBar = newIndex
                        }
                    }
                )
                .padding(.vertical, Dimens.mediumPadding)
                TabView(selection: $depositVM.indexTabBar) {
                    ForEach(Array(tabBarList.enumerated()), id: \.element) { index, items in
                        if items == mobileOnlineDeposit.localizable {
                            onlineDepositView
                                .tag(index)
                        } else if items == mobileOfflineDeposit.localizable {
                            offlineDepositView
                                .tag(index)
                        } else if items == mobileCryptoDeposit.localizable {
                            cryptoDepositView
                                .tag(index)
                        }
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // Horizontal swipe with no dots
                .animation(.easeInOut, value: depositVM.indexTabBar) // Smooth animation
                .frame(maxHeight: .infinity)
                Spacer(minLength: 0)
            }
            // removed as it was conflicting to open the keyboard and textfield was no becoming first responder
//            .highPriorityGesture(
//                TapGesture()
//                    .onEnded {
//                        Utilize.hideKeyboard()
//                    }
//            )
        }
        .onAppear {
            getConfigDepositTab()
            if UserDataManager.shared.isUserLoggedIn() == false {
                if Configuration.isAutoLogout {
                    mainViewModel.selectedTab = 0
                }
            }
            if Configuration.openDepostiView {
                Configuration.openDepostiView = false
            }
        }
        .onDisappear {
            if Configuration.selectRechargeActivityRange != nil {
                Configuration.selectRechargeActivityRange = nil
            }
            if Configuration.dailyRechargeActivityAmountModel != nil {
                Configuration.dailyRechargeActivityAmountModel = nil
            }
        }
        .fullScreenCover(isPresented: $depositVM.isOnlineLinkGenerated) {
            if let url = URL(string: depositVM.onlineRechargePaymentLink) {
                SafariWebView(url: url)
                    .ignoresSafeArea()
            }
        }
        .fullScreenCover(isPresented: $depositVM.showActivityLimitPopup) {
            ActivityLimitPopUp(showPopUp: $depositVM.showActivityLimitPopup) {
                if depositVM.indexTabBar == 0 {
                    onlineDepositApi()
                } else if depositVM.indexTabBar == 1 {
                    offlineDepositApi()
                } else {
                    cryptoDepositApi()
                }
            }
        }
        .onChange(of: depositVM.indexTabBar) { _ in
            depositVM.clearTextFieldData()
            Utilize.hideKeyboard()
//            if depositVM.indexTabBar == 0 { // Online
//                _ = depositVM.showPlaceHolderOnlineAmount()
//            } else if depositVM.indexTabBar == 1 { // Offline
//                if depositVM.collectBankCardList == nil {
//                    depositVM.isLoadingOffline = true
//                    depositVM.getCollectBankCardList {
//                        if let bankcard = depositVM.selectedBankCard?.bankcardList, !bankcard.isEmpty {
//                            if let imageUrl = bankcard[0].bankQrScan, !imageUrl.isEmpty {
//                                isHasQRcode = true
//                            } else {
//                                isHasQRcode = false
//                            }
//                        }
//                        depositVM.isLoadingOffline = false
//                        if Configuration.isAutoLogout {
//                            mainViewModel.selectedTab = 0
//                        }
//                    }
//                }
//                _ = depositVM.showPlaceHolderOfflineAmount()
//            } else if depositVM.indexTabBar == 2 { // Crypto
//                depositVM.showCurrencyDropDown = false
//                if depositVM.coinCurrencyList == nil {
//                    depositVM.isLoadingCrypto = true
//                    depositVM.getCoinCurrency {
//                        depositVM.isLoadingCrypto = false
//                        if Configuration.isAutoLogout {
//                            mainViewModel.selectedTab = 0
//                        }
//                    }
//                }
//                _ = depositVM.showPlaceHolderCryptoAmount()
//            }
        }
        .navigationBarHidden(isFromTabView ? true : false)
        .titleNav(title: mobileDeposit.localizable)
    }
    
    var selectAmountView: some View {
        VStack(spacing: 0) {
            HStack {
                CustomText("\(UserPreference.shared.getUserCurrencty())\(depositVM.minRechargeAmount)", font: .interMedium(size: 10))
                Spacer()
                CustomText(mobileSelectAmount.localizable, font: .interRegular(size: 12))
                Spacer()
                CustomText("\(UserPreference.shared.getUserCurrencty())\(depositVM.maxRechargeAmount)", font: .interMedium(size: 10))
            }
            .padding(.top, 10)
            .padding(.horizontal, 16)
            HStack {
                SwiftUIWheelPicker($depositVM.selectedAmountIndex, items: $depositVM.selectAmounts, content: { value in
                    if !depositVM.selectAmounts.isEmpty {
                        let isSelect = depositVM.selectAmounts[depositVM.selectedAmountIndex] == value
                        GeometryReader { reader in
                            withAnimation {
                                CustomText(Int(value) != nil ? "\(UserPreference.shared.getUserCurrencty())\(value)" : value,
                                           textColor: isSelect ? .white : .commonText,
                                           font: isSelect ? .interBold(size: 14) : .interRegular(size: 14),
                                           lineLimit: 1
                                )
                                .minimumScaleFactor(0.5)
                                .frame(height: 22)
                                .padding(.horizontal, 10)
                                .background(isSelect ? Color.main : Color.clear)
                                .cornerRadius(15)
                                .padding(.horizontal, 5)
                                .frame(width: reader.size.width+30, height: 50, alignment: .center)
                            }
                        }
                    }
                }, onTap: { i in
                    if i == 0 {
                        depositVM.depositAmount = ""
                    }
                })
                .background(Color.pickerViewGradient)
                .padding(.bottom, 10)
                .overlay(
                    HStack {
                        Image(systemName: "arrowtriangle.down.fill")
                            .frame(width: 18, height: 18)
                            .foregroundColor(.main)
                    }
                    .padding(.top, -33)
                )
            }
            .frame(height: 60)
            .padding(.top, 10)
            .padding(.horizontal, 16)
        }
        .background(Color.commonBg)
        .overlay(
            RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                .stroke(Color.textFieldBorder, lineWidth: 1)
        )
        .onChange(of: depositVM.selectedAmountIndex) { index in
            depositVM.depositAmount = index == 0 ? depositVM.depositAmount : depositVM.selectAmounts[index]
        }
    }
    
    func onlineDepositApi() {
        depositVM.showActivityLimitPopup = false
        isBlur = false
            depositVM.submitOnlineToGetPaymentLink(totalAmount: Double(depositVM.depositAmount) ?? 0,
                                                   providerId: depositVM.selectedPaySwitch?.id ?? 0)
    }
    
    func offlineDepositApi() {
        depositVM.showActivityLimitPopup = false
        isBlur = false
        CustomLoader.show()
        let requestPay = RequestPayModel(
            isVoucherSwitch: Configuration.authSettings?.rechargedVoucherSwitch ?? false,
            isVoucherIdSwitch: Configuration.authSettings?.rechargedVoucherIdSwitch ?? false,
            chargeAmount: depositVM.depositAmount,
            remitterName: depositVM.remmitterName,
            bankcardId: "\(depositVM.selectedBankCard?.bankcardList?[depositVM.bankcardDetailTabIndex].id ?? 0)",
            voucher: depositVM.voucherLink,
            voucherTransactionID: depositVM.refferenceId)
        depositVM.offlineRechargeSubmit(requestPay: requestPay) { isSucess in
            CustomLoader.hide()
            if isSucess {
                // Clear data
                depositVM.clearTextFieldData()
                depositVM.offlineDepositAmountValidateText = ""
            }
        }
    }
    
    func cryptoDepositApi() {
        depositVM.showActivityLimitPopup = false
        isBlur = false
        CustomLoader.show()
        let requestPay = RequestPayModel(
            isVoucherSwitch: Configuration.authSettings?.rechargedVoucherSwitch ?? false,
            isVoucherIdSwitch: Configuration.authSettings?.rechargedVoucherIdSwitch ?? false,
            chargeAmount: depositVM.depositAmount,
            remitterName: depositVM.remmitterName,
            voucher: depositVM.voucherLink,
            voucherTransactionID: depositVM.refferenceId,
            walletAddress: depositVM.walletAddress,
            walletAddressID: depositVM.walletId)
        depositVM.onSubmitCryptoDeposit(requestPay: requestPay) { isSucess in
            CustomLoader.hide()
            if isSucess {
                // Clear data
                depositVM.clearTextFieldData()
            }
        }
    }
    func getConfigDepositTab() {
        var list: [String] = []
        if Configuration.isRechargeConfigOnlineActive {
            list.append(mobileOnlineDeposit.localizable)
        }
        if Configuration.isRechargeConfigOfflineActive {
            list.append(mobileOfflineDeposit.localizable)
        }
        if Configuration.isRechargeConfigVirtualCoinActive {
            list.append(mobileCryptoDeposit.localizable)
        }
        tabBarList = list
    }
}
