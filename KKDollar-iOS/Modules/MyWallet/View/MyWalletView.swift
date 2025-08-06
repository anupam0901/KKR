//
//  MyWalletView.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 13/9/23.
//

import SwiftUI

struct MyWalletView: View {
    @StateObject private var viewModel = MyWalletViewModel()
    @State var memberVM = MemberViewModel()
    @AppStorage("isListing") var isListView: Bool = true
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 15) {
                    HStack {
                        CustomText(mobileWallet.localizable, textColor: .commonGray, font: .interBold(size: 16))
                        Spacer()
                        if viewModel.isLoading {
                            HStack(spacing: 15) {
                                ShimmerView()
                                    .frame(width: 24, height: 24)
                                ShimmerView()
                                    .frame(width: 24, height: 24)
                            }
                        } else {
                            if let walletList = viewModel.walletList, !walletList.isEmpty {
                                HStack(spacing: 15) {
                                    Button {
                                        isListView = false
                                    } label: {
                                        Image(isListView ? .gridIc : .gridActiveIc)
                                    }
                                    
                                    Button {
                                        isListView = true
                                    } label: {
                                        Image(isListView ? .listActiveIc : .listIc)
                                    }
                                }
                            }
                        }
                    }
                    if let walletList = viewModel.walletList, !walletList.isEmpty && !viewModel.isLoading {
                        HStack {
                            Spacer()
                            Button(action: {
                                memberVM.requestOneKeyRestore { success in
                                    if success {
                                        viewModel.isLoading = true
                                        viewModel.getWalletList {}
                                    }
                                }
                            }, label: {
                                HStack(spacing: 5) {
                                        Image(.restoreAllIc)
                                            .resizable()
                                            .frame(width: 22, height: 22)
                                    CustomText(mobileRestoreAll.localizable, textColor: Color.white, font: .interSemiBold(size: 11))
                                }
                                .padding(.horizontal, 10)
                                .frame(height: 35)
                                .background(Color.main)
                                .cornerRadius(20)
                            })
                        }
                    }
                    if viewModel.isLoading {
                        HStack {
                            Spacer()
                            ShimmerView()
                                .frame(width: 130, height: 35)
                        }
                        VStack {
                            if isListView {
                                ForEach(0..<10) { _ in
                                    ShimmerView()
                                        .frame(height: 110)
                                }
                            } else {
                                ForEach(0..<10) { _ in
                                    HStack {
                                        ShimmerView()
                                            .frame(height: 130)
                                        ShimmerView()
                                            .frame(height: 130)
                                    }
                                }
                            }
                        }
                    } else {
                        if let walletList = viewModel.walletList, !walletList.isEmpty {
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: isListView ? 1 : 2), spacing: 10) {
                                ForEach(0..<walletList.count, id: \.self) { i in
                                    WalletItemView(wallet: walletList[i], isListView: isListView) {
                                        CustomLoader.show(autoHide: true)
                                        memberVM.getSingleRecoverWallet(gameVenueCode: walletList[i].venueCode ?? "") { data in
                                            if data?.code == 0 {
                                                CustomLoader.hide()
                                                Toast.showPositiveMessage(message: data?.message ?? "")
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: {
                                                    viewModel.isLoading = true
                                                    viewModel.getWalletList {}
                                                })
                                            } else {
                                                CustomLoader.hide()
                                                Toast.showNegativeMessage(message: data?.message ?? "")
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            DataView(isEmpty: true, content: {}).padding(.top, UIScreen.screenHeight / 4)
                        }
                    }
                }
                .padding(Dimens.largePadding)
            }
            .refreshable {
                viewModel.isLoading = true
                viewModel.getWalletList {
                    viewModel.isLoading = false
                }
            }
            .onAppear {
                viewModel.isLoading = true
                viewModel.getWalletList {
                    viewModel.isLoading = false
                }
            }
        }
        .titleNav(title: mobileMyWallet.localizable)
    }
}

struct WalletItemView: View {
    let wallet: WalletListModel
    var isListView: Bool
    var action: () -> Void
    
    var body: some View {
        if isListView {
            HStack(alignment: .bottom, spacing: 0) {
                HStack(spacing: Dimens.largePadding) {
                    if let iconURL = wallet.appImage {
                        CustomImageView(
                            imageUrl: iconURL,
                            placeHolder: .placeHolder,
                            imageSize: CGSize(width: 1, height: 1),
                            cornerRadius: Dimens.cornerRadius)
                        .frame(width: 80, height: 80)
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        CustomText(wallet.venueCode ?? "", font: .interSemiBold(size: 16))
                        let balance = Utilize.formatToCurrency(Double(wallet.balance ?? 0))
                        CustomText(balance, font: .interBold(size: 22), lineLimit: 1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                CustomButton(title: mobileRestore.localizable, icon: .restoreAllIc, width: 80, height: 25, radius: 15) {
                    action()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: 110, alignment: .leading)
            .padding(Dimens.mediumPadding)
            .background(Color.cardBg)
            .cornerRadius(Dimens.largeCornerRadius)
        } else {
            VStack(alignment: .leading) {
                HStack(alignment: .top, spacing: 0) {
                    if let iconURL = wallet.appImage {
                        CustomImageView(
                            imageUrl: iconURL,
                            placeHolder: .placeHolder,
                            imageSize: CGSize(width: 1, height: 1),
                            cornerRadius: Dimens.cornerRadius)
                        .frame(width: 40, height: 40)
                    }
                    Spacer(minLength: 0)
                    Button(action: action) {
                        HStack(spacing: 5) {
                                Image(.restoreAllIc)
                                    .resizable()
                                    .frame(width: 20, height: 20)
                            CustomText(mobileRestore.localizable, textColor: Color.white, font: .interSemiBold(size: 11))
                        }
                        .padding(.horizontal, 5)
                        .frame(height: 25)
                        .background(Color.main)
                        .cornerRadius(15)
                    }
                }
                CustomText(wallet.walletName ?? "", font: .interMedium(size: 16), lineLimit: 1)
                let balance = Utilize.formatToCurrency(Double(wallet.balance ?? 0))
                CustomText(balance, font: .interBold(size: 20))
            }
            .frame(maxWidth: .infinity, maxHeight: 130, alignment: .leading)
            .padding(Dimens.mediumPadding)
            .background(Color.cardBg)
            .cornerRadius(Dimens.largeCornerRadius)
        }
    }
}
