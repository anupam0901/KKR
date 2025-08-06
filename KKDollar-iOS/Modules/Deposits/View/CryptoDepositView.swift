//
//  CryptoDepositView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 25/9/24.
//

import SwiftUI
import UniformTypeIdentifiers
import Combine
import UIKit
extension DepositsView {
    @ViewBuilder
    var cryptoDepositView: some View {
        if Configuration.isRechargeConfigVirtualCoinActive {
            VStack {
                if depositVM.isLoadingCrypto {
                    GeometryReader { geo in
                        VStack(alignment: .leading, spacing: Dimens.largePadding) {
                            ShimmerView()
                                .frame(height: 45)
                            ShimmerView()
                                .frame(height: 45)
                            ShimmerView()
                                .frame(height: 45)
                            ShimmerView()
                                .frame(height: 100)
                            ShimmerView()
                                .frame(height: 45)
                            ShimmerView()
                                .frame(height: 90)
                            ShimmerView()
                                .frame(height: 250)
                        }
                        .padding(.horizontal, Dimens.largePadding)
                        .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                        .clipped()
                    }
                } else {
                    ScrollViewReader { scroll in
                        ScrollView(showsIndicators: false) {
                            if let list = depositVM.coinCurrencyList, !list.isEmpty {
                                VStack(spacing: 0) {
                                    GeometryReader { geo in
                                        Color.clear
                                            .preference(key: ScrollOffsetPreferenceKey.self, value: geo.frame(in: .global).minY)
                                    }
                                    .frame(height: 0)
                                    .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                                        self.currencyDropDownPosition = value > 0 ? value : 0
                                    }
                                    VStack(alignment: .leading, spacing: Dimens.largePadding) {
                                        CustomTextField1(
                                            text: $depositVM.currency,
                                            placeHolder: mobileSelectCurrency.localizable,
                                            leadingIcon: .dollarCircleTFIc,
                                            trailingView: Image(.arrowDown).resizable().scaledToFit().frame(width: 16, height: 16).padding(.trailing, 22),
                                            isValidate: .constant(false),
                                            validateText: "",
                                            isDisable: true,
                                            onTap: {
                                                Utilize.hideKeyboard()
                                                depositVM.showCurrencyDropDown = true
                                            })
                                        CustomTextField1(
                                            text: $depositVM.protocolAddress,
                                            placeHolder: mobileSelectProtocol.localizable,
                                            leadingIcon: .dollarCircleTFIc,
                                            trailingView: Image(.arrowDown).resizable().scaledToFit().frame(width: 16, height: 16).padding(.trailing, 22),
                                            isValidate: .constant(false),
                                            validateText: "",
                                            isDisable: true,
                                            onTap: {
                                                if depositVM.currency.isEmpty {
                                                    AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: mobileFirstNeedToChooseCurrency.localizable)
                                                } else {
                                                    Utilize.hideKeyboard()
                                                    depositVM.showProtocolDropDown = true
                                                }
                                            })
                                        
                                        VStack(alignment: .leading) {
                                            CustomTextField1(
                                                text: $depositVM.depositAmount,
                                                placeHolder: depositVM.cryptoDepositAmountPlaceHolder,
                                                keyboardType: .decimalPad,
                                                isFormDeposit: true,
                                                leadingIcon: .depositTFIc,
                                                trailingView: CustomText(
                                                    UserPreference.shared.getUserCurrencyCode(),
                                                    textColor: .commonText,
                                                    font: .interRegular(size: 14)
                                                ).padding(.trailing, 16),
                                                isValidate: $depositVM.cryptoDepositAmountValidate,
                                                validateText: depositVM.cryptoDepositAmountValidateText
                                            ) { text in
                                                if !depositVM.protocolAddress.isEmpty {
                                                    depositVM.checkAmountCryptoDeposit()
                                                }
                                                depositVM.selectedAmountIndex = depositVM.selectAmounts.firstIndex(where: {$0 == text}) ?? 0
                                            } .id(depositVM.cryptoDepositAmountPlaceHolder)
                                            if depositVM.cryptoDepositAmountValidate {
                                                Text(depositVM.cryptoDepositAmountValidateText.localizable)
                                                    .font(.system(size: 12))
                                                    .foregroundColor(Color.textFieldError)
                                                //                                                .id(depositVM.cryptoDepositAmountValidate)
                                            }
                                        }
                                        self.selectAmountView
                                        CustomTextField1(
                                            text: $depositVM.remmitterName,
                                            placeHolder: mobileAccountName.localizable, charLimit: 30, keyboardType: .default,
                                            leadingIcon: .username,
                                            trailingView: EmptyView(),
                                            isValidate: .constant(false),
                                            validateText: "",
                                            isDisable: false)
                                        
                                        if Configuration.authSettings?.rechargedVoucherIdSwitch ?? false {
                                            CustomTextField1(
                                                text: $depositVM.refferenceId,
                                                placeHolder: mobileReferencedId.localizable,
                                                charLimit: 100,
                                                keyboardType: .default,
                                                leadingIcon: .personalCardTFIc,
                                                trailingView: EmptyView(),
                                                isValidate: .constant(false),
                                                validateText: "",
                                                isDisable: false)
                                        }
                                        
                                        if Configuration.authSettings?.rechargedVoucherSwitch ?? false {
                                            VoucherView(
                                                image: $depositVM.image,
                                                fileName: $depositVM.fileName,
                                                voucherLink: $depositVM.voucherLink,
                                                title: mobileTapHereToUpload.localizable,
                                                subTitle: mobileUploadScreenshot.localizable) {
                                                    if let imageData = Utilize.jpegImage(image: depositVM.image, maxSizeinMb: 1) {
                                                        depositVM.submitUploadScreenshot(imageData: [ImageData(name: depositVM.fileName, imageData: imageData)])
                                                    }
                                                }
                                        }
                                        
                                        if !depositVM.walletAddress.isEmpty {
                                            VStack(spacing: Dimens.largePadding) {
                                                Utilize.generateQRCode(qrCodeString: depositVM.walletAddress)
                                                    .resizable()
                                                    .scaledToFit()
                                                    .frame(width: 190, height: 190)
                                                CustomText(depositVM.walletAddress, font: .interBold(size: 14), align: .center)
                                                CustomButton(title: mobileCopyLink.localizable, icon: .copyIc, isOutline: true, width: 100, height: 36, bgColor: .btnBG) {
                                                    UIPasteboard.general
                                                        .setValue(depositVM.walletAddress, forPasteboardType: UTType.plainText.identifier)
                                                    Toast.showPositiveMessage(message: mobileCopiedToClipboard.localizable)
                                                }
                                            }
                                            .padding(Dimens.largePadding)
                                            .frame(maxWidth: .infinity)
                                            .background(Color.commonBg)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                                    .stroke(Color.textFieldBorder, lineWidth: 1)
                                            )
                                            .id(bottomID)
                                        }
                                        CustomButton(title: mobileSubmit.localizable, isDisabled: !depositVM.enableSubmitBtnCryptoRecharge()) {
                                            Utilize.hideKeyboard()
                                            depositVM.onSubmit {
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
                                        }
                                        .padding(EdgeInsets(top: 10, leading: 0, bottom: 0, trailing: 0))
                                    }
                                    .padding(.horizontal, Dimens.largePadding)
                                    .padding(.top, 5)
                                }
                            } else {
                                VStack {
                                    Image(.sthWentWrongImg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: UIScreen.screenWidth-100)
                                    CustomText(mobileOops.localizable, font: .interRegular(size: 24))
                                    CustomText(mobileSomethingWentWrong.localizable, font: .interRegular(size: 20))
                                }
                            }
                        }
                        .padding(.bottom, keyboardHeight != 0 ? keyboardHeight * 0.79 : 0)
                        .onReceive(Publishers.keyboardHeight) { self.keyboardHeight = $0 }
                        .onChange(of: depositVM.walletAddress) { _ in
                            withAnimation {
                                scroll.scrollTo(bottomID)
                            }
                        }
                        .onChange(of: depositVM.currency) { _ in
                            if !depositVM.depositAmount.isEmpty {
                                depositVM.depositAmount = ""
                                
                                depositVM.cryptoDepositAmountValidateText = ""
                                depositVM.cryptoDepositAmountValidate = false
                            }
                        }
                        .refreshable {
                            depositVM.isLoadingCrypto = true
                            depositVM.getCoinCurrency {
                                depositVM.isLoadingCrypto = false
                                if Configuration.isAutoLogout {
                                    mainViewModel.selectedTab = 0
                                }
                            }
                        }
                    }
                    
                    if let list = depositVM.coinCurrencyList, !list.isEmpty {
                        
                    }
                }
            }
            .onAppear {
                depositVM.cryptoDepositAmountPlaceHolder = mobileDepositAmount.localizable
                depositVM.showCurrencyDropDown = false
                if depositVM.coinCurrencyList == nil {
                    depositVM.isLoadingCrypto = true
                    depositVM.getCoinCurrency {
                        depositVM.isLoadingCrypto = false
                        if Configuration.isAutoLogout {
                            mainViewModel.selectedTab = 0
                        }
                    }
                }
                _ = depositVM.showPlaceHolderCryptoAmount()
            }
            .overlay {
                currencyDropDownView
            }
            .overlay {
                protocolDropDownView
            }
            .onDisappear {
                //            Utilize.hideKeyboard()
                depositVM.cryptoDepositAmountValidateText = ""
                depositVM.cryptoDepositAmountValidate = false
            }
        }
    }
    
    @ViewBuilder
    var currencyDropDownView: some View {
        if depositVM.showCurrencyDropDown {
            VStack {
                let height = CGFloat(45 * (depositVM.coinCurrencyList?.count ?? 0))
                Color.clear
                    .frame(height: currencyDropDownPosition*0.25)
                HStack {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            if let list = depositVM.coinCurrencyList {
                                ForEach(list, id: \.self) { item in
                                    Button {
                                        if depositVM.currency != item.coinName {
                                            depositVM.currency = item.coinName ?? "-"
                                            depositVM.protocolList = item.protocols ?? []
                                            depositVM.protocolAddress = ""
                                            depositVM.walletAddress = ""
                                            depositVM.walletId = ""
                                            depositVM.cryptoDepositAmountPlaceHolder = mobileDepositAmount.localizable
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now()+0.02) {
                                            depositVM.showCurrencyDropDown = false
                                        }
                                    } label: {
                                        HStack {
                                            CustomText(item.coinName ?? "-", font: .interRegular(size: 14))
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
                Spacer(minLength: 0)
            }
            .background(Color.black.opacity(0.01))
            .simultaneousGesture(
                TapGesture()
                    .onEnded {
                        depositVM.showCurrencyDropDown = false
                    }
            )
        }
    }
    
    @ViewBuilder
    var protocolDropDownView: some View {
        if depositVM.showProtocolDropDown {
            VStack {
                let height = CGFloat(45 * (depositVM.protocolList?.count ?? 0))
                Color.clear
                    .frame(height: currencyDropDownPosition*0.6)
                HStack {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            if let list = depositVM.protocolList {
                                ForEach(list, id: \.self) { item in
                                    Button {
                                        depositVM.selectedAmountIndex = 0
                                        depositVM.protocolAddress = item.protocolName ?? "-"
                                        depositVM.walletAddress = item.walletAddress ?? "-"
                                        depositVM.walletId = item.walletAddressId ?? ""
                                        depositVM.protocolModel = item
                                        depositVM.cryptoDepositAmountPlaceHolder = depositVM.showPlaceHolderCryptoAmount()
                                        
                                        if !depositVM.depositAmount.isEmpty {
                                            depositVM.checkAmountCryptoDeposit()
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now()+0.02) {
                                            depositVM.showProtocolDropDown = false
                                        }
                                    } label: {
                                        HStack {
                                            CustomText(item.protocolName ?? "-", font: .interRegular(size: 14))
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
            .background(Color.black.opacity(0.01))
            .simultaneousGesture(
                TapGesture()
                    .onEnded {
                        depositVM.showProtocolDropDown = false
                    }
                )
        }
    }
}
