//
//  RedEnvelopWinningView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 23/09/24.
//

import SwiftUI

struct RedEnvelopWinningView: View {
    @AppStorage("isBlur") var isBlur: Bool = false
    @State private var scale: Bool = false
    @Binding var showCard: Bool
    @Binding var isNotWinRedEnvelop: Bool
    var totalClicksCounts: Int
     var clickCount: Int
    @StateObject var viewModel = ActivityViewModel()
    var awardAmount: String
    var pickAgainAction: (() -> Void)?
    var closeBtnAction: (() -> Void)?
    var body: some View {
        if showCard {
            ZStack {
                VStack {
                    Spacer()
                    ZStack(alignment: .top) {
                        HStack {
                            Spacer()
                            Button {
                                withAnimation {
//                                    isBlur = false
                                    self.showCard = false
                                    closeBtnAction?()
                                }
                            } label: {
                                Image(.closeCard)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 32, height: 32)
                            }
                        }.frame(width: UIScreen.screenWidth - 100).offset(y: 45).zIndex(1)
                        ZStack(alignment: .top) {
                            Image(.redEnvelopClaimCard)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 600, height: 500)
                            VStack(spacing: 0) {
                                CustomText(
                                    isNotWinRedEnvelop ? "\(mobileOops.localizable)" : "\(mobileCongratulations.localizable)!",
                                    textColor: .white,
                                    font: .interBold(size: 18)
                                )
                                .padding(.top, 45)
                                if isNotWinRedEnvelop {
                                    CustomText(
                                        mobileBetterLuckNextTime.localizable,
                                        textColor: Color.revEnvelopAmount,
                                         font: .interBold(size: 13), align: .center
                                    )
//                                    .frame(width: 90)
                                    .padding(.top, 42)
                                } else {
                                    CustomText(
                                         awardAmount,
                                        textColor: Color.revEnvelopAmount,
                                        font: .interExtraBold(size: 32)
                                    )
                                    .padding(.top, 32 )
                                }
                                CustomText(
                                    "\(mobileRemainingAttempts.localizable): \(clickCount)/\(totalClicksCounts)",
                                    textColor: Color.white,
                                    font: .interRegular(size: 12)
                                )
                                .padding(.top, isNotWinRedEnvelop ? 28 : 20 )
                                if Configuration.envelopeClickFinish {
                                    CustomText(
                                        mobileTheNumberOfTimesAvailableForThisEventHasBeenUsedUp.localizable,
                                        textColor: Color.white,
                                        font: .interRegular(size: 10),
                                        align: .center
                                    )
                                    .padding(.horizontal, 28)
                                    .padding(.top, 8)
                                }
                                ZStack {
                                    Image(.coinBg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 90, height: 90)
                                    
                                    CustomText(
                                        Configuration.envelopeClickFinish ? mobileGoToPrizeCenter.localizable : mobilePickAgain.localizable,
                                        textColor: Color.revEnvelopAmount,
                                        font: .interBold(size: 13),
                                        lineLimit: 3,
                                        align: .center
                                    )
                                    .frame(width: 44)
                                }
                                .scaleEffect(scale ? 0.9 : 1)
                                .shadow(color: Color.black.opacity(0.65), radius: 8, x: 0, y: 15)
                                .padding(.top, !Configuration.envelopeClickFinish ? 40 : 0)
                                .padding(.top, isNotWinRedEnvelop ? 35 : 0)
                                .frame(width: 90, height: 90)
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.1)) {
                                        scale = true
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            scale = false
                                        }
                                        pickAgainAction?()
                                        
                                    }
                                }
                            }.padding(.top, 80).frame(width: UIScreen.screenWidth - 150)
                        }
                    }
                    Spacer()
                }
            }
            .offset(x: 15)
            .background(TransparentView())
            .onAppear {
                print("isClicksFinish", Configuration.envelopeClickFinish)
//                isBlur = true
            }
            .onDisappear {
//                isBlur = false
            }
        }
    }
}
