//
//  RegisterBankCardView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 15/9/23.
//

import SwiftUI

struct RegisterBankCardView: View {
    @EnvironmentObject var viewModel: BankCardViewModel
    @State private var isDropDown = false
    @State private var cardHodlerNameDisable = false
    @Environment(\.presentationMode) var presentationMode
    var actionAfterAddCard: () -> Void
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea(.keyboard)
            VStack(alignment: .leading, spacing: Dimens.largePadding) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: Dimens.largePadding) {
                        CustomText(mobileBankAccountNumber.localizable, textColor: .commonGray, font: .interBold(size: 18))
                            .padding(.bottom, 5)
                        
                        CustomTextField1(text: $viewModel.cardHolderName,
                                         placeHolder: mobileAccountHolderNameSameAsIdCard.localizable,
                                         charLimit: 30,
                                         fieldType: .normal,
                                         isAutoCorrect: false,
                                         leadingIcon: .personalCardTFIc,
                                         trailingView: EmptyView(),
                                         isValidate: $viewModel.cardHolderNameValidate,
                                         validateText: viewModel.cardHolderNameValidateText.localizable, 
                                         isDisable: (UserDataManager.shared.getUserData()?.realName?.count ?? 0 != 0),
                                         isReadOnly: (UserDataManager.shared.getUserData()?.realName?.count ?? 0 != 0) || viewModel.editBankCard != nil,
                                         onTextChange: { _ in
                            viewModel.checkCardHolderName()
                        })
                        CustomTextField1(text: $viewModel.bankName,
                                         placeHolder: mobileBankName.localizable,
                                         leadingIcon: .username,
                                         trailingView: Image(.arrowDown).resizable().scaledToFit().frame(width: 16, height: 16).padding(.trailing, 22),
                                         isValidate: $viewModel.bankNameValidate,
                                         validateText: viewModel.bankNameValidateText.localizable,
                                         isDisable: true,
                                         isReadOnly: viewModel.editBankCard != nil,
                                         onTap: {
                            if viewModel.editBankCard == nil { // be able to show dropdown when only fresh add bank card
                                Utilize.hideKeyboard()
                                isDropDown = true
                            }
                        })
                        CustomTextField1(text: $viewModel.bankCardNumber,
                                         placeHolder: mobileBankAccountNumber.localizable,
                                         charLimit: 16,
                                         keyboardType: .numberPad,
                                         leadingIcon: .bankCardTFIc,
                                         trailingView: EmptyView(),
                                         isValidate: $viewModel.bankCardNumberValidate,
                                         validateText: viewModel.bankCardNumberValidateText.localizable,
                                         isReadOnly: viewModel.editBankCard != nil,
                                         onTextChange: { _ in
                            viewModel.checkBankAccountNumber()
                        })
                        CustomTextField1(text: $viewModel.accountOpenAddress,
                                         placeHolder: mobileBankBranchName.localizable,
                                         charLimit: 100,
                                         fieldType: .normal,
                                         isAutoCorrect: false,
                                         leadingIcon: .lock,
                                         trailingView: EmptyView(),
                                         isValidate: $viewModel.accountOpenAddressValidate,
                                         validateText: viewModel.accountOpenAddressValidateText.localizable,
                                         isReadOnly: viewModel.editBankCard != nil,
                                         onTextChange: { _ in
                            viewModel.checkAccountOpenAddress()
                        })
                        
                        VStack(alignment: .leading) {
                            VoucherView(
                                image: $viewModel.image,
                                fileName: $viewModel.fileName,
                                voucherLink: $viewModel.paymentCode,
                                title: mobileUploadBankAccountQr.localizable,
                                subTitle: mobilePleaseUploadScreenshotQr.localizable
                            ) {
                                if let imageData = Utilize.jpegImage(image: viewModel.image, maxSizeinMb: 1) {
                                    viewModel.submitUploadScreenshot(imageData: [ImageData(name: viewModel.fileName, imageData: imageData)])
                                }
                            }
                            if viewModel.paymentCodeValidate {
                                Text(mobilePleaseUploadScreenshotQr.localizable)
                                    .font(.system(size: 12))
                                    .foregroundColor(Color.textFieldError)
                            }
                        }
                        
                        ReminderView(text: mobileAddBankCardReminder.localizable)
                        
                    }
                    .padding(Dimens.largePadding)
                }
                Spacer(minLength: 0)
                VStack(alignment: .leading, spacing: Dimens.largePadding) {
                    CustomButton(title: mobileConfirm.localizable) {
                        if viewModel.editBankCard == nil {
                            viewModel.registerBankAccount {
                                actionAfterAddCard()
                                viewModel.clearTextfield()
                                viewModel.isFetched = false // to make bank list call again when pop to onAppear
                                self.presentationMode.wrappedValue.dismiss()
                            }
                        } else {
                            if let id = viewModel.editBankCard?.id {
                                viewModel.updateUserCardPaymentCode(id: id) {
                                    actionAfterAddCard()
                                    viewModel.clearTextfield()
                                    viewModel.isFetched = false // to make bank list call again when pop to onAppear
                                    self.presentationMode.wrappedValue.dismiss()
                                }
                            }
                        }
                    }
                    
                    CustomButton(title: mobileCancel.localizable, isOutline: true, bgColor: .btnBG) {
                        viewModel.clearTextfield()
                        self.presentationMode.wrappedValue.dismiss()
                    }
                }
                .padding(Dimens.largePadding)
            }
            .ignoresSafeArea(.keyboard)
            .onTapGesture {
                Utilize.hideKeyboard()
            }
        }
        .titleNav(title: mobileBankCard.localizable)
        .overlay(
            dropDownView
        )
        .onAppear {
            viewModel.getBankCardList()
            if viewModel.editBankCard == nil {
                viewModel.clearTextfield()
                viewModel.cardHolderName = UserDataManager.shared.getUserData()?.realName ?? ""
            } else {
                viewModel.bankName = viewModel.editBankCard?.bankName ?? ""
                viewModel.bankCardNumber = viewModel.editBankCard?.bankAccount ?? ""
                viewModel.accountOpenAddress = viewModel.editBankCard?.address ?? ""
                viewModel.cardHolderName = viewModel.editBankCard?.realName ?? ""
            }
        }
        .onDisappear {
            viewModel.clearTextfield()
        }
    }
    
    @ViewBuilder
    var dropDownView: some View {
        if let bankcard = viewModel.bankCardList {
            if isDropDown {
                ZStack(alignment: .top) {
                    Color.black.opacity(0.2).ignoresSafeArea()
                        .onTapGesture {
                            isDropDown = false
                            viewModel.checkBankName()
                        }
                    let height = CGFloat(45 * bankcard.count)
                    HStack {
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(bankcard.indices, id: \.self) { index in
                                    Button {
                                        viewModel.bankName = bankcard[index].bankName ?? ""
                                        viewModel.bankId = bankcard[index].id ?? 0
                                        DispatchQueue.main.asyncAfter(deadline: .now()+0.02) {
                                            isDropDown = false
                                            viewModel.bankNameValidate = false
                                        }
                                    } label: {
                                        HStack {
                                            CustomText(bankcard[index].bankName ?? "", font: .interRegular(size: 14))
                                                .padding(.horizontal, Dimens.largePadding)
                                            Spacer()
                                        }
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 45)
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
                    .padding(.horizontal, Dimens.largePadding)
                    .padding(.top, viewModel.cardHolderNameValidate ? 190 : 170)
                }
            }
        }
    }
}

struct DropDownTextBox: View {
    @Binding var text: String
    @Binding var isFocus: Bool
    let placeHolder: String
    let leadingIcon: ImageResource
    
    var body: some View {
        Button {
            isFocus.toggle()
        } label: {
            ZStack(alignment: .leading) {
                HStack(spacing: Dimens.largePadding) {
                    Image(leadingIcon)
                        .resizable()
                        .frame(width: 24, height: 24)
                    CustomText(placeHolder, textColor: .placeHolderColor, font: .interRegular(size: 16))
                    Spacer()
                    Image(.arrowDown)
                }
                .padding(.horizontal, Dimens.largePadding)
                .frame(height: 45)
                .background(Color.textfieldBG)
                .overlay(RoundedRectangle(cornerRadius: Dimens.cornerRadius).stroke(Color.textFieldBorder, lineWidth: 1))
                .cornerRadius(Dimens.cornerRadius)
                CustomText(placeHolder, textColor: .placeHolderColor, font: .interRegular(size: isFocus ? 11 : 16))
                    .padding(.horizontal, 5)
                    .offset(x: isFocus ? 20 : 4, y: isFocus ? -20 : 0)
            }
        }

    }
}
