//
//  AddBankCard.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 14/9/23.
//

import SwiftUI
import UniformTypeIdentifiers

struct AddBankCardView: View {
    @StateObject var viewModel = BankCardViewModel()
    @StateObject var withdrawVm = WithdrawViewModel()
    @StateObject var withdrawAddressVm = WithdrawAddressViewModel()
    @State private var isPresented: Bool = false
    @State private var isShowAddCryptoView: Bool = false
    @State var indexTabBar: Int = 0
    var action: (() -> Void)?
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
            VStack {
                FixedSegmentView(
                    index: $indexTabBar,
                    items: [mobileBankCard.localizable, mobileCrypto.localizable])
                .padding(.top, 10)
                Group {
                    if indexTabBar == 0 {
                        self.backCardList
                    } else {
                        cryptoCardList
                    }
                }
                
            }
        }
        .titleNav(title: mobileBankCardsAndDigitalWallets.localizable)
        .background(NavigationLink("", destination: RegisterBankCardView {action?()}
            .environmentObject(viewModel), isActive: $isPresented).hidden())
        .background(NavigationLink("", destination: AddAddressCryptoView(onSuccess: {
            withdrawVm.getUserVirtualCoinlist {
                isShowAddCryptoView = false
            }
        }
    )
    .environmentObject(withdrawAddressVm), isActive: $isShowAddCryptoView).hidden())
    }
    
    var backCardList: some View {
        VStack {
            if viewModel.isLoading {
                GeometryReader { geometry in
                    VStack {
                        ForEach(0..<5) { _ in
                            ShimmerView()
                                .frame(height: 200)
                        }
                    }
                    .padding(EdgeInsets(top: Dimens.largePadding, leading: Dimens.largePadding, bottom: 0, trailing: Dimens.largePadding))
                    .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
                }
            } else {
                if let userBankList = viewModel.userBankList, !userBankList.isEmpty {
                    ScrollView(showsIndicators: false) {
                        VStack {
                            ForEach(userBankList, id: \.id) { item in
                                let isEdit = item.paymentCode?.isEmpty ?? true
                                SingleBankCard(
                                    bankName: item.bankName ?? "",
                                    bankAccount: item.bankAccount ?? "",
                                    paymentCode: item.paymentCode ?? "",
                                    accountName: item.realName ?? "",
                                    holderName: "",
                                    isCrypto: false,
                                    isEdit: isEdit) {
                                        isPresented = true
                                        viewModel.editBankCard = item
                                    }
                            }
                        }
                        .padding(Dimens.largePadding)
                    }
                    .refreshable {
                        viewModel.getUserBankCardWithDrawList()
                    }
                    
                    if userBankList.count < Configuration.authSettings?.maxSupportedBankCard ?? 0 {
                        CustomButton(title: mobileAddYourCard.localizable, icon: .addBankCardWhiteIc) {
                            isPresented = true
                        }
                        .padding(.horizontal, Dimens.largePadding)
                        .padding(.bottom, 16)
                    }
                } else {
                    Button {
                        isPresented = true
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
                        .padding(Dimens.largePadding)
                    }
                }
            }
        }
        .onAppear {
            viewModel.editBankCard = nil
            if !viewModel.isFetched {
                viewModel.getUserBankCardWithDrawList()
                viewModel.isFetched = true
            }
            
        }
    }
    var cryptoCardList: some View {
        VStack {
            if withdrawVm.isLoadingCrypto {
                GeometryReader { geometry in
                    VStack {
                        ForEach(0..<5) { _ in
                            ShimmerView()
                                .frame(height: 200)
                        }
                    }
                    .padding(EdgeInsets(top: Dimens.largePadding, leading: Dimens.largePadding, bottom: 0, trailing: Dimens.largePadding))
                    .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
                }
            } else {
                if let cryptoList = withdrawVm.userVirtualCoinList, !cryptoList.isEmpty {
                    ScrollView(showsIndicators: false) {
                        VStack {
                            ForEach(cryptoList, id: \.id) { item in
                                SingleBankCard(
                                    bankName: item.coinName ?? "",
                                    bankAccount: item.protocols ?? "",
                                    coinIcon: item.virtualCoinIcon ?? "",
                                    accountName: item.virtualCoinAddress ?? "",
                                    holderName: item.holderName ?? "",
                                    isCrypto: true,
                                    isEdit: false
                                )
                            }
                        }
                        .padding(Dimens.largePadding)
                    }
                    .refreshable {
                        withdrawVm.getUserVirtualCoinlist { }
                    }
                    
                    if cryptoList.count < Configuration.authSettings?.maxSupportedBankCard ?? 0 {
                        CustomButton(title: mobileAddWalletAddress.localizable, icon: .addBankCardWhiteIc) {
                            isShowAddCryptoView = true
                        }
                        .padding(.horizontal, Dimens.largePadding)
                        .padding(.bottom, 16)
                    }
                } else {
                    Button {
                        isShowAddCryptoView = true
                    } label: {
                        VStack(spacing: 5) {
                            Image(.walletAddress)
                            CustomText(mobileWalletsAddress.localizable, textColor: .main, font: .interBold(size: 16))
                            CustomText(mobilePleaseAddAddressBeforeSelectCurrency.localizable, textColor: .commonGray)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
                        .background(Color.commonBg)
                        .overlay(
                            RoundedRectangle(cornerRadius: Dimens.largeCornerRadius)
                                .stroke(Color.main, style: StrokeStyle(lineWidth: 1, dash: [5]))
                        )
                        .padding(Dimens.largePadding)
                    }
                }
            }
        }
        .onAppear {
            if !withdrawVm.isFetched {
                withdrawVm.getUserVirtualCoinlist {
                    withdrawVm.isFetched = true
                }
            }
            withdrawAddressVm.getVirtualCoinlist {
            }
        }
    }
}

struct SingleBankCard: View {
    var bankName: String
    var bankAccount: String
    var coinIcon: String?
    var paymentCode: String?
    var accountName: String
    var holderName: String
    var isCrypto: Bool
    var isEdit: Bool
    var onEdit: (() -> Void)?
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                if let coinIcon, !coinIcon.isEmpty {
                    CustomImageView(
                        imageUrl: coinIcon,
                        imageSize: CGSize(width: 1, height: 1))
                    .frame(width: 25, height: 25)
                }
                CustomText(bankName, textColor: .white, font: .interExtraBold(size: 16))
                Spacer()
                if isEdit { // editable only QR code is not yet upload
                    Button(
                        action: {
                            onEdit?()
                        }, label: {
                            HStack {
                                Image(.editBankCardIc)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 22, height: 22)
                                Text(mobileUploadQR.localizable)
                                    .foregroundColor(Color.black)
                                    .font(.system(size: 14))    
                            }.frame(height: 36)
                                .padding(.horizontal, Dimens.mediumPadding)
                            .background(
                                Capsule()
                                    .fill(Color.white))
                        })
                }
            }
            Spacer(minLength: 0)
            if let paymentCode, !paymentCode.isEmpty {
                CustomImageView(
                    imageUrl: paymentCode,
                    imageSize: CGSize(width: 1, height: 1))
                .padding(8)
                .frame(width: 80, height: 80)
                .background(Color.white)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.textFieldBorder, lineWidth: 1))
                .cornerRadius(12)
            }
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 5) {
                    CustomText(bankAccount, textColor: .white, font: .interExtraBold(size: 16))
                    if isCrypto {
                        CustomText(holderName, textColor: .white, font: .interExtraBold(size: 16))
                    }
                    CustomText(accountName, textColor: .white, font: .interExtraBold(size: 16), lineLimit: 2, isScaleText: false)
                }
                Spacer()
                Button {
                    UIPasteboard.general
                        .setValue(isCrypto ? accountName : bankAccount, forPasteboardType: UTType.plainText.identifier)
                    Toast.showPositiveMessage(message: mobileCopiedToClipboard.localizable)
                } label: {
                    HStack {
                        Image(.copyBlackIc)
                            .resizable()
                            .frame(width: 24, height: 24)
                        
                        Text(mobileCopy.localizable)
                            .foregroundColor(Color.black)
                            .font(.system(size: 14))
                    }
                    .frame(height: 36)
                    .padding(.horizontal, Dimens.mediumPadding)
                    .background(
                        Capsule()
                            .fill(Color.white))
                }
                
            }
        }
        .padding(Dimens.largePadding)
        .frame(height: 200)
        .background(Image(.bankCardBgImg).resizable().scaledToFill())
        .background(Color.main)
        .cornerRadius(Dimens.largeCornerRadius)
    }
}
