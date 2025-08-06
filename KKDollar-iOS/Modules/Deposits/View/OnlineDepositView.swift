//
//  OnlineDepositView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 25/9/24.
//

import SwiftUI
import Combine
extension DepositsView {
    @ViewBuilder
    var onlineDepositView: some View {
        if Configuration.isRechargeConfigOnlineActive {
            VStack {
                if depositVM.isLoadingOnline {
                    GeometryReader { geo in
                        VStack(alignment: .leading, spacing: Dimens.largePadding) {
                            ShimmerView()
                                .frame(height: 45)
                            ShimmerView()
                                .frame(height: 100)
                            ShimmerView()
                                .frame(width: 200, height: 20)
                            VStack(spacing: Dimens.gaps) {
                                ForEach(0..<10) { _ in
                                    ShimmerView()
                                        .frame(height: 52)
                                }
                            }
                        }
                        .padding(.horizontal, Dimens.largePadding)
                        .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                        .clipped()
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: Dimens.largePadding) {
                            VStack(alignment: .leading) {
                                CustomTextField1(
                                    text: $depositVM.depositAmount,
                                    placeHolder: depositVM.depositAmountPlaceHolder,
                                    keyboardType: .numberPad,
                                    isFormDeposit: true,
                                    leadingIcon: .depositTFIc,
                                    trailingView: CustomText(
                                        UserPreference.shared.getUserCurrencyCode(),
                                        textColor: .commonText,
                                        font: .interRegular(size: 14)
                                    ).padding(.trailing, 16),
                                    isValidate: $depositVM.depositAmountValidate,
                                    validateText: depositVM.depositAmountValidateText.localizable
                                ) { text in
                                    depositVM.checkAmountOnlineDeposit()
                                    depositVM.selectedAmountIndex = depositVM.selectAmounts.firstIndex(where: {$0 == text}) ?? 0
                                }
                                .id(depositVM.depositAmountPlaceHolder)
                                
                                if depositVM.depositAmountValidate {
                                    Text(depositVM.depositAmountValidateText.localizable)
                                        .font(.system(size: 12))
                                        .foregroundColor(Color.textFieldError)
                                        .id(depositVM.depositAmountValidate)
                                }
                            }
                            
                            self.selectAmountView
                            HStack {
                                CustomText(mobileRechargeMethod.localizable, textColor: .main, font: .interBold(size: 18))
                                Spacer()
                            }
                            if let paySwitch = depositVM.paySwitchPageList, !paySwitch.isEmpty {
                                VStack(spacing: Dimens.gaps) {
                                    ForEach(paySwitch, id: \.id) { item in
                                        Button {
                                            depositVM.selectedAmountIndex = 0
                                            depositVM.selectedPaySwitch = item
                                            depositVM.depositAmountPlaceHolder = depositVM.showPlaceHolderOnlineAmount()
                                            if !depositVM.depositAmount.isEmpty {
                                                depositVM.checkAmountOnlineDeposit()
                                            }
                                        } label: {
                                            HStack {
                                                CustomImageView(
                                                    imageUrl: item.payerIcon ?? "",
                                                    placeHolder: .placeHolder,
                                                    imageSize: CGSize(width: 1, height: 1),
                                                    cornerRadius: 0)
                                                .frame(width: 24, height: 24)
                                                CustomText(item.payerName ?? "", font: .interRegular(size: 14))
                                                Spacer()
                                                Image(depositVM.selectedPaySwitch == item ? ImageResource.radioActiveCircleIc : ImageResource.radioCircleIc)
                                                    .resizable()
                                                    .frame(width: 16, height: 16)
                                            }
                                            .padding(Dimens.mediumPadding)
                                            .frame(height: 52)
                                            .background(Color.commonBg2)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                                    .stroke(Color.textFieldBorder, lineWidth: 1)
                                            )
                                            .cornerRadius(Dimens.cornerRadius)
                                        }
                                    }
                                    CustomButton(title: mobileSubmit.localizable, isDisabled: depositVM.isDisableOnlineDepositButton()) {
                                        Utilize.hideKeyboard()
                                        depositVM.onSubmit {
                                            depositVM.submitOnlineToGetPaymentLink(totalAmount: Double(depositVM.depositAmount) ?? 0,
                                                                                   providerId: depositVM.selectedPaySwitch?.id ?? 0)
                                        }
                                    }
                                    .padding(EdgeInsets(top: 10, leading: 0, bottom: 10, trailing: 0))
                                }
                            } else {
                                DataView(isEmpty: true, content: {})
                                //                                .padding(.top, UIScreen.screenHeight/5)
                            }
                            //                        } else {
                            //                            VStack {
                            //                                Image(.sthWentWrongImg)
                            //                                    .resizable()
                            //                                    .scaledToFit()
                            //                                    .frame(width: UIScreen.screenWidth-100)
                            //                                CustomText("Oops!", font: .interRegular(size: 24))
                            //                                CustomText(mobileSomethingWentWrong.localizable, font: .interRegular(size: 20))
                            //                            }
                            //                        }
                        }
                        .padding(.horizontal, Dimens.largePadding)
                        .padding(.top, 5)
                    }
                    .padding(.bottom, keyboardHeight != 0 ? keyboardHeight * 0.74 : 0)
                    .onReceive(Publishers.keyboardHeight) { self.keyboardHeight = $0 }
                    .refreshable {
                        depositVM.isLoadingOnline = true
                        depositVM.getFindPaySwitchPage { _ in
                            depositVM.isLoadingOnline = false
                            if Configuration.isAutoLogout {
                                mainViewModel.selectedTab = 0
                            }
                        }
                    }
                    
                }
            }
            .onAppear {
                _ = depositVM.showPlaceHolderOnlineAmount()
                depositVM.clearTextFieldData()
                
                if depositVM.paySwitchPageList == nil {
                    depositVM.isLoadingOnline = true
                    depositVM.getFindPaySwitchPage { _ in
                        depositVM.isLoadingOnline = false
                        if Configuration.isAutoLogout {
                            mainViewModel.selectedTab = 0
                        }
                    }
                }
            }
        }
    }
}
