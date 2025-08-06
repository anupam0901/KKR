//
//  ReferralBonusView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 16/09/24.
//

import SwiftUI
import UniformTypeIdentifiers

struct ReferralBonusView: View {
    var activityId: Int
    var title: String
    @StateObject var viewModel = ActivityViewModel()
    let tableColumn = [
        mobileNumberOfInvitesPerson,
        "\(mobileInvite.localizable) (\(UserPreference.shared.getUserCurrencty()))",
        "\(mobileMaximumBonusAvailable.localizable) (\(UserPreference.shared.getUserCurrencty()))",
        mobileTurnoverMultiple
    ]
    var body: some View {
        ZStack {
            Color.commonBg.ignoresSafeArea()
            Image(.newHomeBackground)
                .resizable()
            VStack {
                if viewModel.isReferralActivityLoading {
                    ReferralBonusShimmer()
                } else {
                    ScrollView(showsIndicators: false) {
                    if let data = viewModel.activityDetails {
                        
                            VStack(alignment: .leading) {
                                CustomImageView(
                                    imageUrl: data.appListPic ?? "",
                                    placeHolder: .bannerPlaceHolder,
                                    imageSize: CGSize(width: (UIScreen.screenWidth-32), height: (UIScreen.screenWidth-32)/3),
                                    cornerRadius: Dimens.cornerRadius)
                                .frame(height: (UIScreen.screenWidth-32)/3)
                                .padding(.bottom, 10)
                                
                                CustomText(data.activityName ?? "", textColor: .commonText, font: .interBold(size: 16))
                                CustomText(data.activityMainTitle ?? "", textColor: .commonText, font: .interRegular(size: 16))
                                VStack(alignment: .leading, spacing: 0) {
                              
                                    CustomText("\(mobileWhoCanParticipate.localizable) \(data.target == 0 ? mobileAllSiteMember.localizable : mobileSpecificMember.localizable)")
                                    let openConditionType =  data.periodType ?? -1
                                    let strActivity = openConditionType == 1 ? "\(mobileShortTermEffective.localizable)" : "\(mobileLongTermEffective.localizable)"
                                    CustomText("\(mobileActivityTime.localizable): \(strActivity)", font: .interRegular(size: 12))
                                    let activityTime = "\(Utilize.formatActivityTime(start: data.activityTimeStart ?? "", end: data.activityTimeEnd ?? ""))"
                                    CustomText(
                                        "\(mobileActivityTimeSpin.localizable): \(activityTime)",
                                        textColor: .commonText,
                                        font: .interRegular(size: 12)
                                    )
                                }.padding(.bottom, 10)
                                    .padding(.top, 10)
                                
                                CustomText("\(mobileActivityDetail.localizable):", textColor: .commonText, font: .interRegular(size: 12))
                                var contentText: AttributedString {
                                    let combinedNSAttributedString = NSMutableAttributedString()
                                    
                                    for nsAttrString in viewModel.description {
                                        combinedNSAttributedString.append(nsAttrString)
                                    }
                                    
                                    var result = AttributedString(combinedNSAttributedString)
                                    result.foregroundColor = .commonText
                                    return result
                                }
                                
                                Text(contentText)
                                    .multilineTextAlignment(.leading)
                                HStack {
                                    VStack( alignment: .leading, spacing: 12) {
                                        let amount = Utilize.formatToCurrency(Double(data.invitationRule?.firstDepositAmount ?? 0))
                                        CustomText("\(mobileFirstDepositAmount.localizable)", textColor: .commonText, font: .interBold(size: 17))
                                        CustomText("\(amount)", textColor: .yellow, font: .interBold(size: 20))
                                    }
                                    .padding(.leading, 16)
                                    Spacer()
                                }
                                .frame(width: UIScreen.screenWidth - 32, height: 80 )
                                .background(.boxBg)
                                .cornerRadius(10)
                                .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.main))
                                VStack {
                                    
                                    HStack {
                                        ForEach(0..<tableColumn.count, id: \.self) { i in
                                            CustomText(tableColumn[i].localizable, font: .interRegular(size: 12), align: .center)
                                                .frame(maxWidth: .infinity)
                                        }
                                    }
                                    .padding(.vertical, 5)
                                    .padding(.horizontal, 8)
                                    .frame(height: 56)
                                    .background(Color.zebra2)
                                    //
                                    VStack(spacing: 0) {
                                        
                                        if let arr = data.invitationRule?.awardRules {
                                            LazyVStack(spacing: 0) {
                                                
                                                ForEach(0..<arr.count, id: \.self) { i in
                                                    HStack(spacing: 5) {
                                                        CustomText("\(arr[i].invitationCstNum ?? 0)", font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity)
                                                        
                                                        let amount = Utilize.formatToCurrency(Double(arr[i].invitationAwardAmount ?? 0))
                                                        CustomText(amount, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity)
                                                        
                                                        let cellingReceiveAmount = Utilize.formatToCurrency(Double(arr[i].cellingReceiveAmount ?? 0))
                                                        CustomText(cellingReceiveAmount, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity)
                                                        
                                                        let multiple = Utilize.formatToCurrency(Double(arr[i].multiple ?? 0))
                                                        CustomText(multiple, font: .interRegular(size: 12))
                                                            .frame(maxWidth: .infinity)
                                                        
                                                    }
                                                    .padding(.bottom, 5)
                                                    .frame(height: 35)
                                                    .background(i % 2 == 1 ? Color.zebra2 : Color.zebra1)
                                                }
                                            }
                                        }
                                    }
                                }
                                .frame(width: UIScreen.screenWidth - 32)
                                .overlay(
                                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                        .stroke(Color.textFieldBorder, lineWidth: 1)
                                )
                                .cornerRadius(Dimens.cornerRadius)
                                
                                HStack(alignment: .center) {
                                    VStack(alignment: .center, spacing: 6) {
                                        CustomText(mobileInviteToRegister.localizable, textColor: .commonText, font: .interRegular(size: 14), align: .center)
                                        if UserDataManager.shared.isUserLoggedIn() == true {
                                            CustomText("\(viewModel.referralInviteBoardModel?.registerCnt ?? 0)", textColor: .commonText, font: .interBold(size: 18))
                                        } else {
                                            CustomText("-")
                                        }
                                    }.padding(.leading, 16)
                                    
                                    Divider()
                                        .padding(.vertical, 16)
                                        .padding(.leading, 16)
                                    
                                    VStack(spacing: 6) {
                                        CustomText(mobileClaimBonus.localizable, textColor: .commonText, font: .interRegular(size: 14), lineLimit: 1)
                                        HStack(spacing: 0) {
                                            if UserDataManager.shared.isUserLoggedIn() == true {
                                                CustomText("\(UserPreference.shared.getUserCurrencty())", textColor: .green, font: .interBold(size: 18))
                                                CustomText("\(viewModel.referralInviteBoardModel?.claimed ?? 0.00)", textColor: .commonText, font: .interBold(size: 18))
                                            } else {
                                                CustomText("-")
                                            }
                                        }
                                    }
                                    .frame(width: 110)
                                    Divider()
                                        .padding(.vertical, 16)
                                        .padding(.trailing, 16)
                                    VStack(spacing: 6) {
                                        CustomText(mobileInvitationSucceed.localizable, textColor: .commonText, font: .interRegular(size: 14))
                                        if UserDataManager.shared.isUserLoggedIn() == true {
                                            CustomText("\(viewModel.referralInviteBoardModel?.effectCnt ?? 0)", textColor: .commonText, font: .interBold(size: 18))
                                        } else {
                                            CustomText("-")
                                        }
                                    }.padding(.trailing, 16)
                                }
                                .frame(width: UIScreen.screenWidth - 32, height: 100)
                                .background(.boxBg)
                                .cornerRadius(10)
                                .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.textFieldBorder))
                                
                                HStack {
                                    VStack(alignment: .center, spacing: 8) {
                                        CustomText(mobileClaimBonus.localizable, textColor: .commonText, font: .interRegular(size: 14), align: .center)
                                        if UserDataManager.shared.isUserLoggedIn() == true {
                                            HStack(spacing: 0) {
                                                CustomText("\(UserPreference.shared.getUserCurrencty())", textColor: .green, font: .interBold(size: 18))
                                                CustomText("\(viewModel.referralInviteBoardModel?.pending ?? 0.00)", textColor: .commonText, font: .interBold(size: 18))
                                            }
                                        } else {
                                            CustomText("-")
                                        }
                                    }.padding(.leading, 16)
                                    Spacer()
                                    CustomButton(
                                        title: mobileClaim.localizable,
                                        font: .interExtraBold(
                                            size: 16
                                        ),
                                        width: 160,
                                        height: 46,
                                        bgColor: (viewModel.referralInviteBoardModel?.pending != 0.00) ? .main : .gray,
                                        isDisabled: !(viewModel.referralInviteBoardModel?.pending ?? 0.0 > 0.00 && viewModel.isActivityStarted),
                                        action: {
                                            viewModel.claimReferralBonus(activityId: activityId)
                                        }
                                    )
                                    .padding(.trailing, 16)
                                }
                                .frame(width: UIScreen.screenWidth - 32, height: 80)
                                .background(.boxBg)
                                .cornerRadius(10)
                                .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.textFieldBorder))
                                
                                if viewModel.isActivityStarted && !viewModel.qrLink.isEmpty {
                                    VStack(alignment: .center, spacing: 14) {
                                        CustomText(mobileInvitationLinks.localizable, textColor: .commonText, font: .interBold(size: 14))
                                        
                                        if !viewModel.qrLink.isEmpty {
                                            Utilize.generateQRCode(qrCodeString: "")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 180, height: (UIScreen.screenHeight/2) * 0.4)
                                        } else {
                                            Image(.placeHolder)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 180, height: (UIScreen.screenHeight/2) * 0.4)
                                                .padding(.top, 32)
                                        }
                                        
                                        CustomText(viewModel.qrLink, textColor: .commonText, font: .interBold(size: 14))
                                        
                                        CustomButton(
                                            title: mobileCopy.localizable,
                                            icon: .copyIc,
                                            isOutline: true,
                                            textColor: .main,
                                            width: 80,
                                            height: 36,
                                            bgColor: .clear
                                        ) {
                                            if !viewModel.qrLink.isEmpty {
                                                UIPasteboard.general.setValue(viewModel.qrLink,
                                                                              forPasteboardType: UTType.plainText.identifier)
                                                Toast.showPositiveMessage(message: mobileCopiedToClipboard.localizable)
                                            } else {
                                                Toast.showNegativeMessage(message: mobileNoPromotionLink.localizable)
                                            }
                                        }
                                    }
                                    .padding(16)
                                    .frame(width: UIScreen.screenWidth - 32)
                                    .background(.boxBg)
                                    .cornerRadius(10)
                                    .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.textFieldBorder))
                                }
                            }
                    } else if (viewModel.activityDetails == nil && viewModel.referralInviteBoardModel == nil) || viewModel.activityDetails == nil {
                            DataView(isEmpty: true, content: {})
                                .padding(.top, UIScreen.screenHeight/5)
                        }
                    }
                    .refreshable {
                        self.referralApi()
                    }
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 16)
            .padding(.horizontal, Dimens.largePadding)
        }
        .titleNav(title: title)
        .onAppear {
            self.referralApi()
        }
    }
    func referralApi() {
        
           viewModel.isReferralActivityLoading = true
           let group = DispatchGroup()
           
           group.enter()
           viewModel.getActivityDetails(activityId: activityId, completion: {
               if viewModel.activityDetails?.activityStatus == 1 {
                   viewModel.isActivityStarted = false
               }
               group.leave()
           })
        
        if UserDataManager.shared.isUserLoggedIn() == true {
            group.enter()
            viewModel.getInviteBoardDetails(activityId: activityId, completion: {
                group.leave()
            })
            
            group.enter()
            viewModel.getQrLink(activityId: activityId, completion: {
                group.leave()
            })
        }
           group.notify(queue: .main) {
               withAnimation {
                   viewModel.isReferralActivityLoading = false
               }
           }
    }
}

struct ReferralBonusShimmer: View {
    var body: some View {
        GeometryReader { geo in
            VStack(alignment: .leading) {
                ShimmerView()
                    .cornerRadius(Dimens.cornerRadius)
                    .frame(height: (UIScreen.screenWidth-32)/3)
                    .padding(.bottom, 10)
                ShimmerView()
                    .frame(width: 200, height: 19)
               
                ShimmerView()
                    .frame(width: 250, height: 19)
                
                VStack(alignment: .leading) {
                    ShimmerView()
                        .frame(width: UIScreen.screenWidth - 32, height: 16)
                    
                    ShimmerView()
                        .frame(width: 49, height: 16)
                }
                    .padding(.bottom, 10)
                        .padding(.top, 10)
                
                ShimmerView()
                    .frame(width: 80, height: 18)   
                
                // From api 1 line of detail is coming. So I make shimmer according to it.
                ShimmerView()
                    .frame(width: 50, height: 18)
                
                HStack {
                    VStack( alignment: .leading, spacing: 12) {
                        ShimmerView()
                            .frame(width: 142, height: 17)
                        ShimmerView()
                            .frame(width: 142, height: 15)
                    }
                    .padding(.leading, 16)
                    Spacer()
                }
                .frame(width: UIScreen.screenWidth - 32, height: 80 )
                .background(.boxBg)
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.main))
        
                VStack {
                    ForEach(0..<5) { i in
                        HStack(spacing: 30) {
                            ForEach(0..<4, id: \.self) { _ in
                                ShimmerView()
                                    .frame(height: 15)
                            }
                        }
                        .frame(height: 45)
                        .padding(.horizontal, Dimens.mediumPadding)
                        .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                    }
                }
                .frame(width: UIScreen.screenWidth - 32)
                .overlay(
                    RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
                .cornerRadius(Dimens.cornerRadius)
                
                HStack(alignment: .center) {
                    VStack(alignment: .center, spacing: 6) {
                       ShimmerView()
                            .frame(width: 60, height: 12)  
                        ShimmerView()
                            .frame(width: 70, height: 12)  
                        ShimmerView()
                            .frame(width: 70, height: 12)
                           
                    }.padding(.leading, 16)
                    
                    Divider()
                        .padding(.vertical, 16)
                        .padding(.leading, 16)
                    
                    VStack(spacing: 6) {
                        ShimmerView()
                            .frame(width: 70, height: 12)
                        ShimmerView()
                            .frame(width: 70, height: 12)
                        }
                    
                        .frame(width: 110)
                    Divider()
                        .padding(.vertical, 16)
                        .padding(.trailing, 16)
                    VStack(spacing: 6) {
                        ShimmerView()
                             .frame(width: 60, height: 12)
                         ShimmerView()
                             .frame(width: 60, height: 12)
                         ShimmerView()
                             .frame(width: 70, height: 12)
                    }.padding(.trailing, 16)
                }
                .frame(width: UIScreen.screenWidth - 32, height: 100)
                .background(.boxBg)
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.textFieldBorder))

                HStack {
                    VStack(alignment: .center, spacing: 8) {
                            ShimmerView()
                                .frame(width: 70, height: 12)
                            ShimmerView()
                                .frame(width: 70, height: 12)
                            
                    }.padding(.leading, 16)
                    Spacer()
                    ShimmerView()
                        .frame(width: 160, height: 46)
                        .padding(.trailing, 16)
                }
                .frame(width: UIScreen.screenWidth - 32, height: 80)
                .background(.boxBg)
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.textFieldBorder))
                
                VStack(alignment: .center, spacing: 14) {
                    ShimmerView()
                        .frame(width: 105, height: 17)
                    
                    ShimmerView()
                        .frame(width: 180, height: (UIScreen.screenHeight/2) * 0.4)   
                    
                    ShimmerView()
                        .frame(width: 170, height: 17)
                    
                    ShimmerView()
                        .frame(width: 80, height: 36)
                 
                }
                .padding(16)
                .frame(width: UIScreen.screenWidth - 32)
                    .background(.boxBg)
                    .cornerRadius(10)
                    .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.textFieldBorder))

            }
            .padding(.top, Dimens.largePadding)
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
    }
}
