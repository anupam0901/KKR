//
//  AgentOpenAccountView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 19/09/23.
//

import SwiftUI
import UniformTypeIdentifiers

struct AgentOpenAccountView: View {
    @EnvironmentObject var viewModel: AgentCenterViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
            VStack {
                if viewModel.inviteCodeApiLoading {
                    InviteCodeShimmer()
                } else {
                VStack(spacing: 16) {
                    if let qrLink = viewModel.inviteCodeModel?.inviteLink, qrLink != "" {
                        Utilize.generateQRCode(qrCodeString: qrLink)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: (UIScreen.screenHeight/2) * 0.4)
                            .padding(.top, 32)
                    } else {
                        Image(.placeHolder)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: (UIScreen.screenHeight/2) * 0.4)
                            .padding(.top, 32)
                    }
                    
                    CustomButton(
                        title: mobileCopyLink.localizable,
                        icon: .copyIc,
                        isOutline: true,
                        textColor: .main,
                        width: 115,
                        height: 36,
                        bgColor: .clear
                    ) {
                        if let link = viewModel.inviteCodeModel?.inviteLink {
                            UIPasteboard.general.setValue(link,
                                                          forPasteboardType: UTType.plainText.identifier)
                            Toast.showPositiveMessage(message: mobileCopiedToClipboard.localizable)
                        } else {
                            Toast.showNegativeMessage(message: mobileNoPromotionLink.localizable)
                        }
                    }
                    .frame(width: 200, height: 50)
                    .padding(.top, 1)
                    
                    CustomText(
                        mobileRegisterThroughInviteLink.localizable,
                        textColor: .red,
                        font: .interRegular(size: 12)
                    )
                    
                    VStack(spacing: 8) {
                        AgentOpenAccount(
                            title: "\(mobileSuperiorAccount.localizable): ",
                            value: viewModel.inviteCodeModel?.recommender ??  mobileNone.localizable
                        )
                        
                        AgentOpenAccount(title: "\(mobileInvitationAccount.localizable): ", value: viewModel.inviteCodeModel?.code ?? "-")
                    }
                    .padding(.bottom, 32)
                }
               
                .frame(width: UIScreen.screenWidth - 32, height: UIScreen.screenHeight/2)
                .background(.inviteCodeCardBG)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
            }
                   
                Spacer()
            }
            .padding(.top, 16)
        }
        .navigationBarItems(leading: CustomBackButtonHeaderView(title: mobileInviteCode.localizable) {
            presentationMode.wrappedValue.dismiss()
        })
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.getEveryoneSpreadData()
        }
    }
}

struct AgentOpenAccount: View {
    let title: String
    let value: String
    var body: some View {
        HStack(spacing: 4) {
            CustomText(title, textColor: .commonText, font: .interBold(size: 14))
            
            CustomText(value, textColor: .commonText, font: .interBold(size: 14))
        }
    }
}

struct InviteCodeShimmer: View {
    var body: some View {
            VStack {
                ShimmerView()
                    .frame(width: 190, height: 190)
                
                ShimmerView()
                    .frame(width: 107, height: 36)
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 100, height: 9)
                
                ShimmerView()
                    .frame(width: 160, height: 53)
            }
            .padding(.top, 8)
            .frame(width: UIScreen.screenWidth - 32, height: UIScreen.screenHeight/2)
            .background(.inviteCodeCardBG)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.textFieldBorder, lineWidth: 1)
            )
    }
    
}
