//
//  CongralationOverlay.swift
//  KKDollar-iOS
//
//  Created by lyborey on 15/10/24.
//

import SwiftUI

enum PopUpType: String {
    case claim
    case claimAll
    case winCard
}

struct CongratulationOverlay: View {
    @Binding var isShowCongratCard: Bool
    @Binding var popupType: PopUpType
    var amount: String
    var onClaim: () -> Void
    var onClose: () -> Void
    var body: some View {
        if isShowCongratCard {
            ZStack {
                if popupType != .winCard {
                    Color.black.opacity(0.6).ignoresSafeArea()
                }
                   
                VStack {
                    Spacer()
                    if popupType == .winCard {
                        ZStack(alignment: .top) {
                            Image(.overlayWinCArd)
                                .resizable()
                                .scaledToFit()
                                .frame(width: UIScreen.screenWidth/1.5, height: UIScreen.screenWidth/1.5)
                            
                            VStack(spacing: 0) {
                                CustomText(mobilePrize.localizable, textColor: Color(hex: "85330A"), font: .roboto(size: 22))
                                    .padding(.top, 8)
                                //                                .offset(y: -11)
                                CustomText(amount, textColor: .sliceAmount, font: .robotoBold(size: 75))
                                    .padding(.top, 14)
                                ZStack {
                                    Image(.claimBtn)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 150, height: 43)
                                    
                                    CustomText(mobileYouWin.localizable, textColor: .white, font: .roboto(size: 25))
                                } .frame(height: 53).padding(.top, 22)
                            }.frame(height: UIScreen.screenWidth/1.7).clipped()
                        }
                    } else {
                        ZStack(alignment: .top) {
                            HStack {
                                Spacer()
                                Button {
                                    isShowCongratCard = false
                                } label: {
                                    Image(.closeCard)
                                }
                            }.frame(width: UIScreen.screenWidth*0.6).offset(y: -90).zIndex(1)
                            Image(.claimAllPopUp)
                                .resizable()
                                .scaledToFill()
                                .frame(height: UIScreen.screenWidth*0.4)
                            
                            VStack {
                                CustomText(
                                    popupType == .claimAll ? mobileTotalPrizeWon.localizable : mobilePrizeWon.localizable,
                                    textColor: .sliceAmount,
                                    font: .robotoBold(size: 18)
                                )
                                
                                Text(amount)
                                    .foregroundStyle(Color.winCardAmt)
                                    .font(.robotoBold(size: 50))
                                
                                ZStack {
                                    Image(.claimBtn)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 150, height: 43)
                                    
                                    CustomText(mobileConfirm.localizable, textColor: .white, font: .robotoBold(size: 20))
                                } .frame(height: 53).padding(.top, 43).padding(.trailing, 9).onTapGesture {
                                    onClaim()
                                }
                            }.offset(y: -19)
                          
                        }
                    }
                    
                    Spacer()
                }
            }
//            .transition(.scale)
//            .animation(.linear, value: isShowCongratCard)
            .onAppear {
                if isShowCongratCard && popupType == .winCard {
                    print("xxxcxcxccxc")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4, execute: {
//                        withAnimation(.easeOut(duration: 0.3)) {
//                            isShowCongratCard = false
//                        }
                    })
                }
            }
          
        }
    }
}
