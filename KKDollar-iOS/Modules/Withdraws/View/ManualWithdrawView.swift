//
//  ManualWithdrawView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 26/9/24.
//

import SwiftUI

extension WithdrawView {
    @ViewBuilder
    var manuualWithdrawView: some View {
        if Configuration.isDepositConfigBankcardActive {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.isLoadingWithdraw {
                    VStack(alignment: .leading, spacing: 16) {
                        ShimmerView()
                            .frame(height: 45)
                        ShimmerView()
                            .frame(height: 45)
                        ShimmerView()
                            .frame(height: 45)
                        ShimmerView()
                            .frame(height: 45)
                        ShimmerView()
                            .frame(height: 15)
                        ShimmerView()
                            .frame(height: 60)
                        Spacer()
                        ShimmerView()
                            .frame(height: 45)
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 16) {
                            if let list = viewModel.userBankList {
                                if list.isEmpty {
                                    Button {
                                        showAddBankCard = true
                                    } label: {
                                        VStack(spacing: 5) {
                                            Image(.addBankCardBlackIc)
                                            CustomText(mobileAddYourCard.localizable, textColor: .main, font: .interBold(size: 16))
                                            CustomText(mobilePleaseAddYourCard.localizable, textColor: .commonGray)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 200)
                                        .background(Color.commonBg)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Dimens.largeCornerRadius)
                                                .stroke(Color.main, style: StrokeStyle(lineWidth: 1, dash: [5]))
                                        )
                                    }
                                    .background(NavigationLink("", destination: RegisterBankCardView {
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
                                    }.environmentObject(bankCardVM), isActive: $showAddBankCard).hidden())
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
                                    HStack {
                                        ZStack(alignment: .trailing) {
                                            CustomTextField1(
                                                text: $viewModel.bankName,
                                                placeHolder: mobileWithdrawalAccount.localizable,
                                                fieldType: .withTrailingButton, leadingIcon: .username,
                                                trailingView: Rectangle().fill(.clear).frame(width: 84),
                                                isValidate: $viewModel.bankNameValidate,
                                                validateText: "",
                                                isDisable: true,
                                                onTap: {
                                                    Utilize.hideKeyboard()
                                                    isBankCardDropDown = true
                                                })
                                            Image(.arrowDown)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 16, height: 16)
                                                .background(.textfieldBG)
                                                .padding(.trailing, 22)
                                            
                                        }
                                        if  Configuration.maxbankCardLimit < Configuration.maxbankCardLimitMaster {
                                            CustomButton(
                                                title: mobileAddBankCard.localizable, width: 120,
                                                radius: 30, bgColor: .main) {
                                                    openBankcardView = true
                                                }
                                        }
                                    }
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
                                    HStack {
                                        CustomText(mobileEnterThe6DigitWithdrawalPassword.localizable, textColor: .gray, font: .interRegular(size: 12))
                                        Spacer()
                                    }
                                    CustomButton(
                                        title: mobileSetWithdrawPassword.localizable,
                                        bgColor: .main) {
                                            openSecurityCenter = true
                                        }
                                    ReminderView(text: mobileCheckThePayeeInformationToEnsureSmoothTransaction.localizable)
                                    Spacer()
                                    CustomButton(
                                        title: mobileSubmit.localizable,
                                        bgColor: .main,
                                        isDisabled: viewModel.disableButtonManualWithdraw()) {
                                            Utilize.hideKeyboard()
                                            viewModel.requestWithdraw { isSuccess in
                                                if isSuccess {
                                                    viewModel.resetManualWithdrawField()
                                                    memberViewModel.getUserMoneyData { data in
                                                        viewModel.eligibleWithdrawAmount = data?.drawMoney ?? "0.00"
                                                    }
                                                }
                                            }
                                        }
                                }
                            }
                        }
                        .padding(.top, 5)
                    }
                    .refreshable {
                        viewModel.resetManualWithdrawField()
                        viewModel.isLoadingWithdraw = true
                        viewModel.getUserBankCardWithDrawList {
                            viewModel.isLoadingWithdraw = false
                        }
                    }
                }
            }
            .onAppear {
                viewModel.resetManualWithdrawField()
                if !bankCardVM.isFetched {
                    viewModel.isLoadingWithdraw = true
                    viewModel.getUserBankCardWithDrawList {
                        viewModel.isLoadingWithdraw = false
                        bankCardVM.isFetched = true
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    var dropDownView: some View {
        VStack {
            if let list = viewModel.userBankList {
                if isBankCardDropDown {
                    VStack {
                        let height = CGFloat(45 * list.count)
                        Color.clear
                            .frame(height: viewModel.withdrawAmountValidate ? 330 : 310)
                        HStack {
                            HStack {
                                ScrollView(.vertical, showsIndicators: false) {
                                    VStack(alignment: .leading, spacing: 0) {
                                        ForEach(list, id: \.self) { item in
                                            let bankName = item.bankName ?? ""
                                            let bankAccount = item.bankAccount ?? ""
                                            let text = bankName.isEmpty ? bankAccount : "\(bankName)-\(bankAccount)"
                                            let id = item.id ?? 0
                                            Button {
                                                if item.paymentCode == nil {
                                                    viewModel.bankName = ""
                                                    viewModel.bankId = 0
                                                    DispatchQueue.main.asyncAfter(deadline: .now()+0.02) {
                                                        isBankCardDropDown = false
                                                    }
                                                    alertManager.showAlert(
                                                        type: .none,
                                                        title: mobileAlert.localizable,
                                                        subTitle: mobileAccountDoesNotHaveQrCode.localizable,
                                                        confirmButtonTitle: mobileProceed.localizable,
                                                        cancelButtonTitle: mobileCancel.localizable,
                                                        onConfirm: {
                                                            openBankcardView = true
                                                        }
                                                    )
                                                } else {
                                                    viewModel.bankName = text
                                                    viewModel.bankId = id
                                                    viewModel.bankNameValidate = false
                                                    
                                                    DispatchQueue.main.asyncAfter(deadline: .now()+0.02) {
                                                        isBankCardDropDown = false
                                                    }
                                                }
                                            } label: {
                                                HStack {
                                                    CustomText(text, font: .interRegular(size: 14))
                                                        .padding(.horizontal, Dimens.largePadding)
                                                    Spacer()
                                                }
                                                .frame(maxWidth: .infinity)
                                                .frame(height: 45)
                                                .background(Color.cardBg)
                                            }
                                        }
                                    }
                                }
                                .introspect(.scrollView, on: .iOS(.v13, .v14, .v15, .v16, .v17, .v18)) { scrollView in
                                    scrollView.bounces = false
                                }
                               
                            }
                            .frame(
                                width: Configuration.maxbankCardLimit < Configuration.maxbankCardLimitMaster ? UIScreen.screenWidth - 160 :
                                    UIScreen.screenWidth - 32,
                                height: height > 300 ? 300 : height
                            )
                            .background(Color.cardBg)
                            .cornerRadius(Dimens.cornerRadius)
                            if Configuration.maxbankCardLimit < Configuration.maxbankCardLimitMaster {
                                Spacer()
                            }
                        }
                        .background(.clear)
                        .cornerRadius(Dimens.cornerRadius)
                        .shadow(color: Color.black.opacity(0.3), radius: 5)
                        .padding(.horizontal, Dimens.largePadding)
                        Spacer()
                    }
                    .background(Color.black.opacity(0.01))
                    .onTapGesture {
                        isBankCardDropDown = false
                    }
                }
            }
        }
    }
}
