//
//  OfflineDepositView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 25/9/24.
//

import SwiftUI
import UniformTypeIdentifiers
import Combine
extension DepositsView {
    @ViewBuilder
    var offlineDepositView: some View {
        if Configuration.isRechargeConfigOfflineActive {
            VStack {
                if depositVM.isLoadingOffline {
                    GeometryReader { geo in
                        VStack(alignment: .leading, spacing: Dimens.largePadding) {
                            ShimmerView()
                                .frame(height: 45)
                            ShimmerView()
                                .frame(height: 100)
                            ShimmerView()
                                .frame(width: 200, height: 20)
                            ShimmerView()
                                .frame(height: 45)
                            ShimmerView()
                                .frame(height: 45)
                            ShimmerView()
                                .frame(height: 90)
                            ShimmerView()
                                .frame(width: 200, height: 20)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack {
                                    ForEach(0..<3) { _ in
                                        ShimmerView()
                                            .frame(width: 200, height: 100)
                                    }
                                }
                            }
                            ShimmerView()
                                .frame(height: 200)
                        }
                        .padding(.horizontal, Dimens.largePadding)
                        .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                        .clipped()
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: Dimens.largePadding) {
                            if let cardlist = depositVM.collectBankCardList, !cardlist.isEmpty {
                                
                                CustomText(mobileDepositBankAccount.localizable, textColor: .main, font: .interBold(size: 18))
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack {
                                        ForEach(cardlist.indices, id: \.self) { index in
                                            DepositBankAccountCard(
                                                cardlist: cardlist[index],
                                                isSelected: depositVM.selectedBankCard == cardlist[index])
                                            .highPriorityGesture(
                                                TapGesture()
                                                    .onEnded {
                                                        depositVM.selectedAmountIndex = 0
                                                        depositVM.selectedBankCardIndex = index
                                                        depositVM.bankcardDetailTabIndex = 0
                                                        depositVM.selectedBankCard = cardlist[index]
                                                        depositVM.bankcardListModel = depositVM.selectedBankCard?.bankcardList?[0]
                                                        depositVM.offlineDepositAmountPlaceHolder = depositVM.showPlaceHolderOfflineAmount()
                                                        if !depositVM.depositAmount.isEmpty {
                                                            depositVM.checkAmounOfflineDeposit()
                                                        }
                                                        if let bankcard = depositVM.selectedBankCard?.bankcardList, !bankcard.isEmpty {
                                                            if let imageUrl = bankcard[0].bankQrScan, !imageUrl.isEmpty {
                                                                isHasQRcode = true
                                                            } else {
                                                                isHasQRcode = false
                                                            }
                                                        }
                                                    }
                                            )
                                        }
                                    }
                                }
                                
                                // MARK: Bank Account Detail with QR code
                                if let bankcard = depositVM.selectedBankCard?.bankcardList, !bankcard.isEmpty {
                                    VStack(alignment: .leading, spacing: Dimens.largePadding) {
                                        HStack {
                                            CustomText(mobileAccountDetail.localizable, textColor: .main, font: .interBold(size: 18))
                                            Spacer()
                                            if let imageUrl = bankcard[depositVM.bankcardDetailTabIndex].bankQrScan, !imageUrl.isEmpty {
                                                Button {
                                                    RestApi.downloadAndSaveToPhotos(from: imageUrl)
                                                } label: {
                                                    Image(.saveIc)
                                                        .resizable()
                                                        .frame(width: 40, height: 40)
                                                }
                                            }
                                        }
                                        .padding(EdgeInsets(top: 16, leading: 16, bottom: 0, trailing: 16))
                                        
                                        TabView(selection: $depositVM.bankcardDetailTabIndex) {
                                            ForEach(bankcard.indices, id: \.self) { i in
                                                VStack(spacing: Dimens.largePadding) {
                                                    if let imageUrl = bankcard[i].bankQrScan, !imageUrl.isEmpty {
                                                        CustomImageView(
                                                            imageUrl: imageUrl,
                                                            placeHolder: .placeHolder,
                                                            imageSize: CGSize(width: 1, height: 1),
                                                            cornerRadius: Dimens.cornerRadius)
                                                        .frame(width: 200, height: 200)
                                                        .id(depositVM.selectedBankCardIndex)
                                                    }
                                                    ZStack(alignment: .trailing) {
                                                        CustomTextField1(
                                                            text: .constant(bankcard[i].accountName ?? ""),
                                                            placeHolder: mobileBankAccountName.localizable,
                                                            leadingIcon: .username,
                                                            trailingView: Rectangle().fill(.clear).frame(width: 70, height: 30),
                                                            
                                                            backgroundColor: .disableTextfieldBG,
                                                            isValidate: .constant(false),
                                                            isDisable: true)
                                                        CustomButton(
                                                            title: mobileCopy.localizable,
                                                            icon: .copyIc,
                                                            isOutline: true, width: 70, height: 28,
                                                            bgColor: .btnBG) {
                                                                UIPasteboard.general
                                                                    .setValue(bankcard[i].accountName ?? "", forPasteboardType: UTType.plainText.identifier)
                                                                Toast.showPositiveMessage(message: mobileCopiedToClipboard.localizable)
                                                            }.padding(.trailing, 8)
                                                    }
                                                    ZStack(alignment: .trailing) {
                                                        CustomTextField1(
                                                            text: .constant(bankcard[i].bankNo ?? ""),
                                                            placeHolder: mobileAccountNumber.localizable,
                                                            leadingIcon: .personalCardTFIc,
                                                            trailingView: Rectangle().fill(.clear).frame(width: 70, height: 30),
                                                            
                                                            backgroundColor: .disableTextfieldBG,
                                                            isValidate: .constant(false),
                                                            isDisable: true)
                                                        
                                                        CustomButton(
                                                            title: mobileCopy.localizable,
                                                            icon: .copyIc,
                                                            isOutline: true,
                                                            width: 70, height: 28,
                                                            bgColor: .btnBG) {
                                                                UIPasteboard.general
                                                                    .setValue(bankcard[i].bankNo ?? "", forPasteboardType: UTType.plainText.identifier)
                                                                Toast.showPositiveMessage(message: mobileCopiedToClipboard.localizable)
                                                            } .padding(.trailing, 8)
                                                    }
                                                }
                                                .padding(.horizontal, 16)
                                                .tag(i)
                                            }
                                        }
                                        .tabViewStyle(.page(indexDisplayMode: .never))
                                        .onChange(of: depositVM.bankcardDetailTabIndex) { _ in
                                            if let bankcard = depositVM.selectedBankCard?.bankcardList, !bankcard.isEmpty {
                                                depositVM.bankcardListModel = bankcard[depositVM.bankcardDetailTabIndex]
                                                depositVM.offlineDepositAmountPlaceHolder = depositVM.showPlaceHolderOfflineAmount()
                                                if !depositVM.depositAmount.isEmpty {
                                                    depositVM.checkAmounOfflineDeposit()
                                                }
                                                
                                                if let imageUrl = bankcard[depositVM.bankcardDetailTabIndex].bankQrScan, !imageUrl.isEmpty {
                                                    isHasQRcode = true
                                                } else {
                                                    isHasQRcode = false
                                                }
                                            }
                                        }
                                        .frame(height: isHasQRcode ? 350: 150)
                                        
                                        if bankcard.count > 1 {
                                            HStack {
                                                Spacer(minLength: 0)
                                                ForEach(bankcard.indices, id: \.self) { i in
                                                    Circle()
                                                        .fill(depositVM.bankcardDetailTabIndex == i ? Color.main : Color.gray)
                                                        .frame(width: 6, height: 6)
                                                }
                                                Spacer(minLength: 0)
                                            }
                                            .padding(.bottom, 16)
                                        }
                                    }
                                    .background(Color.commonBg2)
                                    .cornerRadius(10)
                                    
                                }
                                
                                VStack(alignment: .leading) {
                                    CustomTextField1(
                                        text: $depositVM.depositAmount,
                                        placeHolder: depositVM.offlineDepositAmountPlaceHolder, keyboardType: .decimalPad, isFormDeposit: true,
                                        leadingIcon: .depositTFIc,
                                        trailingView: CustomText(
                                            UserPreference.shared.getUserCurrencyCode(),
                                            textColor: .commonText,
                                            font: .interRegular(size: 14)
                                        ).padding(.trailing, 16),
                                        isValidate: $depositVM.offlineDepositAmountValidate,
                                        validateText: depositVM.offlineDepositAmountValidateText.localizable
                                    ) { text in
                                        depositVM.checkAmounOfflineDeposit()
                                        depositVM.selectedAmountIndex = depositVM.selectAmounts.firstIndex(where: {$0 == text}) ?? 0
                                    }
                                    .id(depositVM.offlineDepositAmountPlaceHolder)
                                    if depositVM.offlineDepositAmountValidate {
                                        Text(depositVM.offlineDepositAmountValidateText.localizable)
                                            .font(.system(size: 12))
                                            .foregroundColor(Color.textFieldError)
                                            .id(depositVM.offlineDepositAmountValidate)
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
                                
                                CustomButton(title: mobileSubmit.localizable, isDisabled: !depositVM.enableSubmitBtnOfflineRecharge()) {
                                    Utilize.hideKeyboard()
                                    depositVM.onSubmit {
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
                                }
                                .padding(EdgeInsets(top: 10, leading: 0, bottom: 0, trailing: 0))
                                
                            } else {
                                VStack {
                                    Image(.sthWentWrongImg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: UIScreen.screenWidth-100)
                                    CustomText("Oops!", font: .interRegular(size: 24))
                                    CustomText(mobileSomethingWentWrong.localizable, font: .interRegular(size: 20))
                                }
                            }
                        }
                        .padding(.horizontal, Dimens.largePadding)
                        .padding(.top, 5)
                        .padding(.bottom, 10)
                    }
                    .padding(.bottom, keyboardHeight != 0 ? keyboardHeight * 0.74 : 0)
                    .onReceive(Publishers.keyboardHeight) { self.keyboardHeight = $0 }
                    .refreshable {
                        depositVM.bankcardDetailTabIndex = 0
                        depositVM.isLoadingOffline = true
                        depositVM.getCollectBankCardList {
                            if let bankcard = depositVM.selectedBankCard?.bankcardList, !bankcard.isEmpty {
                                if let imageUrl = bankcard[0].bankQrScan, !imageUrl.isEmpty {
                                    isHasQRcode = true
                                } else {
                                    isHasQRcode = false
                                }
                            }
                            depositVM.isLoadingOffline = false
                            if Configuration.isAutoLogout {
                                mainViewModel.selectedTab = 0
                            }
                        }
                    }
                }
            }
            .onAppear {
                if depositVM.collectBankCardList == nil {
                    depositVM.isLoadingOffline = true
                    depositVM.getCollectBankCardList {
                        if let bankcard = depositVM.selectedBankCard?.bankcardList, !bankcard.isEmpty {
                            if let imageUrl = bankcard[0].bankQrScan, !imageUrl.isEmpty {
                                isHasQRcode = true
                            } else {
                                isHasQRcode = false
                            }
                        }
                        depositVM.isLoadingOffline = false
                        if Configuration.isAutoLogout {
                            mainViewModel.selectedTab = 0
                        }
                    }
                }
                _ = depositVM.showPlaceHolderOfflineAmount()
            }
            .onDisappear {
                //            Utilize.hideKeyboard()
                //            depositVM.offlineDepositAmountValidateText = ""
                depositVM.checkAmounOfflineDeposit()
            }
        }
    }
}

struct DepositBankAccountCard: View {
    var cardlist: CollectBankCardModel
    var isSelected: Bool
    
    var body: some View {
            HStack(alignment: .top) {
                CustomImageView(
                    imageUrl: cardlist.bankIcon ?? "",
                    placeHolder: .placeHolder,
                    imageSize: CGSize(width: 1, height: 1),
                    cornerRadius: 9)            
                    .frame(width: 24, height: 24)
                
                CustomText(cardlist.bankName ?? "", font: .interRegular(size: 14), lineLimit: 2)
                Spacer()
            }
        .padding(Dimens.largePadding)
        .frame(width: 200, height: 70)
        .background(Color.commonBg2)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isSelected ? Color.main : Color.clear, lineWidth: 2).padding(1)
        )
        .cornerRadius(10)
    }
}
