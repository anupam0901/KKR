//
//  AddAddressCryptoView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 26/9/24.
//

import SwiftUI

struct AddAddressCryptoView: View {
    @EnvironmentObject var viewModel: WithdrawAddressViewModel
    var onSuccess: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: Dimens.largePadding) {
            CustomTextField1(
                text: $viewModel.currencyTf,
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
            CustomTextField1(
                text: $viewModel.protocolAddressTf,
                placeHolder: mobileSelectProtocol.localizable,
                leadingIcon: .dollarCircleTFIc,
                trailingView: Image(.arrowDown).resizable().scaledToFit().frame(width: 16, height: 16).padding(.trailing, 22),
                isValidate: .constant(false),
                validateText: "",
                isDisable: true,
                onTap: {
                    Utilize.hideKeyboard()
                    if viewModel.currencyTf.isEmpty {
                        AlertMessage.shared.showAlertTopOnView(title: mobileAlert.localizable, message: mobileFirstNeedToChooseCurrency.localizable)
                    } else {
                        viewModel.showProtocolDropDown = true
                    }
                })
            CustomTextField1(
                text: $viewModel.nameTf,
                placeHolder: mobileName.localizable,
                charLimit: 50,
                isStarMark: true,
                leadingIcon: .username,
                trailingView: EmptyView(),
                isValidate: $viewModel.nameTfValidate,
                validateText: viewModel.nameTfValidateText.localizable) { _ in
                    viewModel.checkName()
            }
            CustomTextField1(
                text: $viewModel.addressTf,
                placeHolder: mobileAddress.localizable,
                charLimit: 50,
                isStarMark: true,
                leadingIcon: .addressTFIc,
                trailingView: EmptyView(),
                isValidate: $viewModel.addressTfValidate,
                validateText: viewModel.addressTfValidateText.localizable) { _ in
                    viewModel.checkAccountOpenAddress()
            }
            CustomButton(title: mobileAdd.localizable, bgColor: .main, isDisabled: viewModel.disableButtonAddAddress(), action: {
                viewModel.onAddAddressCrypto { status in
                    if status {
                        onSuccess()
                    }
                }
            })
            
            CustomText(mobileAddAddressDescription.localizable, textColor: .gray, font: .interRegular(size: 12))
            Spacer()
        }
        .ignoresSafeArea(.keyboard)
        .titleNav(title: mobileAddress.localizable)
        .padding(Dimens.largePadding)
        .overlay {
            virtulaCurrencyDropDownView
        }
        .overlay {
            virtualProtocolDropDownView
        }
        .onAppear {
            viewModel.clearTextfield()
        }
    }
    
    @ViewBuilder
    var virtulaCurrencyDropDownView: some View {
        if viewModel.showCurrencyDropDown {
            VStack {
                let height = CGFloat(45 * (viewModel.coinCurrencyList?.count ?? 0))
                Color.clear
                    .frame(height: 60)
                HStack {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            if let list = viewModel.coinCurrencyList {
                                ForEach(list, id: \.self) { item in
                                    Button {
                                        if viewModel.currencyTf != item.coinName {
                                            viewModel.currencyTf = item.coinName ?? "-"
                                            viewModel.protocolList = item.coinProtocolsList ?? []
                                            // clear protocol
                                            viewModel.protocolAddressTf = ""
                                            viewModel.selectedProtocol = nil
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now()+0.02) {
                                            viewModel.showCurrencyDropDown = false
                                        }
                                    } label: {
                                        HStack {
                                            CustomText(item.coinName ?? "-", font: .interRegular(size: 14), lineLimit: 1)
                                                .padding(.horizontal, Dimens.largePadding)
                                            Spacer()
                                        }
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 45)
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
                .padding(.horizontal, Dimens.largePadding)
                Spacer()
            }
            .background(Color.black.opacity(0.5))
            .onTapGesture {
                viewModel.showCurrencyDropDown = false
            }
        }
    }
    
    @ViewBuilder
    var virtualProtocolDropDownView: some View {
        if viewModel.showProtocolDropDown {
            VStack {
                let height = CGFloat(45 * (viewModel.protocolList?.count ?? 0))
                Color.clear
                    .frame(height: 120)
                HStack {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            if let list = viewModel.protocolList {
                                ForEach(list, id: \.self) { item in
                                    Button {
                                        viewModel.protocolAddressTf = item.protocols ?? "-"
                                        viewModel.selectedProtocol = item
                                        DispatchQueue.main.asyncAfter(deadline: .now()+0.02) {
                                            viewModel.showProtocolDropDown = false
                                        }
                                    } label: {
                                        HStack {
                                            CustomText(item.protocols ?? "-", font: .interRegular(size: 14), lineLimit: 1)
                                                .padding(.horizontal, Dimens.largePadding)
                                            Spacer()
                                        }
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 45)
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
                .padding(.horizontal, Dimens.largePadding)
                Spacer()
            }
            .background(Color.black.opacity(0.5))
            .onTapGesture {
                viewModel.showProtocolDropDown = false
            }
        }
    }
}
