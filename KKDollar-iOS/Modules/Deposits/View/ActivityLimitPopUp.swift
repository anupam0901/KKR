//
//  ActivityLimitPopUp.swift
//  KKDollar-iOS
//
//  Created by Jatin Dave on 22/05/25.
//

import SwiftUI

struct ActivityLimitPopUp: View {
    @Binding var showPopUp: Bool
    @AppStorage("isBlur") var isBlur: Bool = false
    var onContinue: () -> Void
    var body: some View {
        if showPopUp {
            ZStack {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                VStack {
                    Spacer()
                    VStack(alignment: .center) {
                        HStack {
                            Spacer()
                            Button {
                                showPopUp = false
                                isBlur = false
                            } label: {
                                Image(systemName: "xmark")
                                    .resizable()
                                    .foregroundStyle(Color.gray)
                                    .frame(width: 15, height: 15)
                            }
                        }
                        
                        CustomText(mobileRemiderPopup.localizable, textColor: .main, font: .interExtraBold(size: 18))
                            .padding(.bottom, 20)
                        CustomText(
                            mobileMinimumAmountForEventEligibilityIs.localizable,
                            textColor: .commonText,
                            font: .interMedium(size: 16),
                            align: .center
                        )
                          
                        CustomText(
                            Utilize.formatToCurrency(Configuration.dailyRechargeActivityAmountModel?.minAmount ?? 0),
                            textColor: .main,
                            font: .interBold(size: 18),
                            align: .center
                        )
                            .padding(.bottom, 10)
                        CustomText(mobileYourCurrentRechargeAmountIsBelow.localizable, textColor: .commonText, font: .interRegular(size: 16), align: .center)
                            .padding(.bottom, 12)
                        CustomButton(title: mobileAdjustAmount.localizable, font: .interExtraBold(size: 16), height: 47, action: {
                            showPopUp = false
                            isBlur = false
                        })
                            .padding(.bottom, 6)
                        CustomButton(
                            title: mobileContinueWithoutJoining.localizable,
                            isOutline: true,
                            font: .interExtraBold(size: 16),
                            textColor: .main,
                            bgColor: .clear) {
                                onContinue()
                            }
                            
                    }.padding(.horizontal, 16).padding(.vertical, 12)
                        .frame(width: UIScreen.screenWidth - 32)
                        .background(.commonBg2)
                        .cornerRadius(16)
                    
                    Spacer()
                }
            }
            .background(TransparentView())
            .onAppear {
                isBlur = true
            }
            .onDisappear {
                isBlur = false
            }
        }
    }
}
    
