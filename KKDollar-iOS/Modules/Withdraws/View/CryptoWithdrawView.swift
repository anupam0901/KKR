//
//  CryptoWithdrawView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 26/9/24.
//

import SwiftUI

extension WithdrawView {
    @ViewBuilder
    var cryptoWithdrawView: some View {
        if Configuration.isDepositConfigVirtualCoinActive {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.isLoadingCrypto {
                    VStack(alignment: .leading, spacing: Dimens.largePadding) {
                        ShimmerView()
                            .frame(height: 45)
                        ShimmerView()
                            .frame(height: 45)
                        ShimmerView()
                            .frame(height: 45)
                        ShimmerView()
                            .frame(height: 45)
                        ShimmerView()
                            .frame(height: 45)
                        ShimmerView()
                            .frame(height: 60)
                        Spacer()
                        ShimmerView()
                            .frame(height: 45)
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: Dimens.largePadding) {
                            if let list = viewModel.userVirtualCoinList {
                                if list.isEmpty {
                                    Button {
                                        showAddAddress = true
                                    } label: {
                                        VStack(spacing: 5) {
                                            Image(.walletAddress)
                                            CustomText(mobileWalletsAddress.localizable, textColor: .main, font: .interBold(size: 16))
                                            CustomText(mobilePleaseAddAddressBeforeSelectCurrency.localizable, textColor: .commonGray, align: .center)
                                        }
                                        .padding(20)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 200)
                                        .background(Color.commonBg)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Dimens.largeCornerRadius)
                                                .stroke(Color.main, style: StrokeStyle(lineWidth: 1, dash: [5]))
                                        )
                                    }
                                } else {
                                    CustomTextField1(
                                        text: $viewModel.eligibleWithdrawAmount,
                                        placeHolder: mobileEligibleWithdrawalAmount.localizable,
                                        leadingIcon: .withdrawDollar,
                                        trailingView: CustomText(UserPreference.shared.getUserCurrencyCode(), textColor: .commonText,
                                                                 font: .interRegular(size: 14)).padding(.trailing, 16),
                                        isValidate: .constant(false),
                                        validateText: "",
                                        isDisable: true,
                                        isReadOnly: true
                                    )
                                    CustomTextField1(
                                        text: $viewModel.unfinishedTurnover,
                                        placeHolder: mobileIncompleteTurnover.localizable,
                                        leadingIcon: .unfinishTurnover,
                                        trailingView: CustomText(UserPreference.shared.getUserCurrencyCode(), textColor: .commonText,
                                                                 font: .interRegular(size: 14)).padding(.trailing, 16),
                                        isValidate: .constant(false),
                                        validateText: "",
                                        isDisable: true,
                                        isReadOnly: true
                                    )
                                    CustomTextField1(
                                        text: $viewModel.currencyUserTf,
                                        placeHolder: mobileSelectCurrency.localizable,
                                        leadingIcon: .dollarCircleTFIc,
                                        trailingView: Image(.arrowDown).resizable().scaledToFit().frame(width: 16, height: 16).padding(.trailing, 22),
                                        isValidate: .constant(false),
                                        validateText: "",
                                        isDisable: true,
                                        onTap: {
                                            Utilize.hideKeyboard()
                                            viewModel.showCurrencyDropDown = true
                                        })
                                    ZStack(alignment: .trailing) {
                                        CustomTextField1(
                                            text: $viewModel.addressUserTf,
                                            placeHolder: mobileSelectAddress.localizable,
                                            isStarMark: true,
                                            leadingIcon: .addressTFIc,
                                            trailingView: Rectangle().fill(.clear).frame(width: 84),
                                            isValidate: .constant(false),
                                            validateText: "",
                                            isDisable: true,
                                            onTap: {
                                                if viewModel.currencyUserTf.isEmpty {
                                                    AlertMessage.shared.showAlertTopOnView(title: mobileAlert.localizable, message: mobileFirstNeedToChooseCurrency.localizable)
                                                } else {
                                                    Utilize.hideKeyboard()
                                                    viewModel.showProtocolDropDown = true
                                                }
                                            })
                                        
                                        HStack {
                                            Image(.arrowDown)
                                                .resizable()
                                                .frame(width: 16, height: 10)
                                            if viewModel.userVirtualCoinList?.count ?? 0 < Configuration.authSettings?.maxSupportedBankCard ?? 0 {
                                                CustomButton(title: mobileAdd.localizable, width: 60, height: 35) {
                                                    showAddAddress = true
                                                }
                                            }
                                        }
                                        .background(.textfieldBG)
                                        .padding(.trailing, viewModel.userVirtualCoinList?.count ?? 0 < Configuration.authSettings?.maxSupportedBankCard ?? 0 ? 8 : 22)
                                    }
                                    
                                    CustomTextField1(
                                        text: $viewModel.withdrawAmount,
                                        placeHolder: viewModel.showPlaceHolderWithdraw(),
                                        charLimit: 15,
                                        keyboardType: UIKeyboardType.decimalPad,
                                        leadingIcon: .withdrawDollar,
                                        trailingView: CustomText(
                                            UserPreference.shared.getUserCurrencyCode(),
                                            textColor: .commonText,
                                            font: .interRegular(size: 14)).padding(.trailing, 16),
                                        isValidate: $viewModel.withdrawAmountValidate,
                                        validateText: viewModel.withdrawAmountErrorText.localizable,
                                        onTextChange: { _ in
                                            viewModel.validateWithdrawAmount()
                                        })
                                    CustomTextField1(
                                        text: $viewModel.withdrawPassword,
                                        placeHolder: mobileWithdrawalAssword.localizable,
                                        charLimit: 6,
                                        fieldType: .password,
                                        leadingIcon: .lock,
                                        trailingView: EmptyView(),
                                        isValidate: $viewModel.withdrawPasswordValidate,
                                        validateText: viewModel.withdrawPasswordErrorText.localizable,
                                        onTextChange: { _ in
                                            viewModel.validatePasswords()
                                        })
                                    //                            CustomText("Minimum withdrawal is 30. Your withdrawal will have 24.00 subtracted from your " +
                                    //                                       "remaining balance to cover the fee required to process the transaction.".localizable,
                                    //                              textColor: .gray, font: .interRegular(size: 12))
                                    ReminderView(text: mobileCheckThePayeeInformationToEnsureSmoothTransaction.localizable)
                                    Spacer()
                                }
                            } else {
                                VStack {
                                    Image(.sthWentWrongImg)
                                    CustomText("Oops!", font: .interRegular(size: 24))
                                    CustomText(mobileSomethingWentWrong.localizable, font: .interRegular(size: 20))
                                }
                            }
                        }
                        .padding(.top, 5)
                    }
                    .refreshable {
                        viewModel.resetCryptoWithdrawField()
                        getCryptoCoinList()
                    }
                    if let list = viewModel.userVirtualCoinList, !list.isEmpty {
                        CustomButton(title: mobileSubmit.localizable, bgColor: .main, isDisabled: viewModel.disableButtonCryptoWithdraw(), action: {
                            Utilize.hideKeyboard()
                            viewModel.onSubmitCryptoWithdraw { isSuccess in
                                if isSuccess {
                                    viewModel.resetCryptoWithdrawField()
                                    memberViewModel.getUserMoneyData { data in
                                        viewModel.eligibleWithdrawAmount = data?.drawMoney ?? "0.00"
                                    }
                                }
                            }
                        })
                    }
                }
            }
            
            .background(NavigationLink("", destination: AddAddressCryptoView(onSuccess: {
                viewModel.getUserVirtualCoinlist {
                    showAddAddress = false
                }
            })
            .environmentObject(addressVM), isActive: $showAddAddress).hidden())
            .overlay {
                currencyDropDownView
            }
            .overlay {
                addressDropDownView
            }
            .onAppear {
                viewModel.resetCryptoWithdrawField()
                if viewModel.userVirtualCoinList == nil {
                    getCryptoCoinList()
                }
            }
        }
    }
    
    @ViewBuilder
    var currencyDropDownView: some View {
        if viewModel.showCurrencyDropDown {
            if !viewModel.userCurrrencyList.isEmpty {
                VStack {
                    let height = CGFloat(45 * viewModel.userCurrrencyList.count)
                    Color.clear
                        .frame(height: 170)
                    HStack {
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(viewModel.userCurrrencyList, id: \.self) { item in
                                    Button {
                                        if viewModel.currencyUserTf != item {
                                            viewModel.currencyUserTf = item
                                            viewModel.addressUserTf = ""
                                            viewModel.selectedUserVirtualCoin = nil
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now()+0.02) {
                                            viewModel.showCurrencyDropDown = false
                                        }
                                    } label: {
                                        HStack {
                                            CustomText(item,
                                                       font: .interRegular(size: 14),
                                                       lineLimit: 1)
                                                .padding(.horizontal, Dimens.largePadding)
                                            Spacer()
                                        }
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 45)
                                        .contentShape(Rectangle())
                                    }
                                }
                            }
                        }
                        .introspect(.scrollView, on: .iOS(.v13, .v14, .v15, .v16, .v17, .v18)) { scrollView in
                            scrollView.bounces = false
                        }
                    }
                    .frame( height: height > 300 ? 300 : height)
                    .background(Color.cardBg)
                    .cornerRadius(Dimens.cornerRadius)
                    .shadow(color: Color.black.opacity(0.3), radius: 5)
                    Spacer()
                }
                .background(Color.black.opacity(0.01))
                .onTapGesture {
                    viewModel.showCurrencyDropDown = false
                }
            }
        }
    }
    
    @ViewBuilder
    var addressDropDownView: some View {
        if viewModel.showProtocolDropDown {
            VStack {
                let height = CGFloat(45 * (viewModel.userVirtualCoinList?.filter({$0.coinName == viewModel.currencyUserTf}).count ?? 0))
                Color.clear
                    .frame(height: 230)
                HStack {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            if let list = viewModel.userVirtualCoinList?.filter({$0.coinName == viewModel.currencyUserTf}) {
                                ForEach(list, id: \.self) { item in
                                    Button {
                                        viewModel.selectedUserVirtualCoin = item
                                        viewModel.addressUserTf = item.virtualCoinAddress ?? "-"
                                        DispatchQueue.main.asyncAfter(deadline: .now()+0.02) {
                                            viewModel.showProtocolDropDown = false
                                        }
                                    } label: {
                                        HStack {
                                            CustomText(item.virtualCoinAddress ?? "-",
                                                       font: .interRegular(size: 14),
                                                       lineLimit: 1)
                                                .padding(.horizontal, Dimens.largePadding)
                                            Spacer()
                                        }
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 45)
                                        .contentShape(Rectangle())
                                    }
                                }
                            }
                        }
                    }
                    .introspect(.scrollView, on: .iOS(.v13, .v14, .v15, .v16, .v17, .v18)) { scrollView in
                        scrollView.bounces = false
                    }
                }
                .frame( height: height > 300 ? 300 : height)
                .background(Color.cardBg)
                .cornerRadius(Dimens.cornerRadius)
                .shadow(color: Color.black.opacity(0.3), radius: 5)
                Spacer()
            }
            .background(Color.black.opacity(0.01))
            .onTapGesture {
                viewModel.showProtocolDropDown = false
            }
        }
    }
    
    func getCryptoCoinList() {
        let group = DispatchGroup()
        viewModel.isLoadingCrypto = true
        group.enter()
        addressVM.getVirtualCoinlist {
            group.leave()
        }
        group.enter()
        viewModel.getUserVirtualCoinlist {
            group.leave()
        }
        
        group.notify(queue: .main) {
            viewModel.isLoadingCrypto = false
        }
    }
}
