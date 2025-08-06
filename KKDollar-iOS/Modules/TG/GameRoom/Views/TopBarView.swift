//
//  TopBarView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 01/07/25.
//

import SwiftUI

enum TopViewTapeType: String {
    case backButton
    case switchTable
    case settingButton
    case betLimitButton
    case historyButton
}
struct TopBarView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var gameRoomVM: GameRoomViewModel
    @Binding var showBalance: Bool
    @Binding var showRange: Bool

    var betLimitAmount: String
    
    var onTapGesture: ((TopViewTapeType) -> Void)?
    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 4) {
                Button(action: {
                    print("Back tapped")
                    onTapGesture?(.backButton)
                    presentationMode.wrappedValue.dismiss()
                }, label: {
                    Image("gameBack")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 25, height: 25)
                        .padding(10)
                        .background(Color.clear) // for tapeable more area
                })
                .buttonStyle(.plain)

                if let userBalance = gameRoomVM.userBalance {
                    HStack(spacing: 4) {
                        Text(userBalance.symbol)
                            .foregroundColor(.gameRoomGold)
                            .font(.robotoBold(size: 18))
                            .frame(width: 25, height: 25)
                            .background(Color.black)
                            .clipShape(Circle())
                            .overlay(
                                Circle().stroke(Color.gameRoomGold, lineWidth: 1)
                            )
                        Text("\(Utilize.formatWalletAmount(userBalance.balance, isTwoDigit: userBalance.currency == "USD"))")
                            .foregroundColor(.gameRoomGold)
                            .font(.robotoMedium(size: 14))
                            .frame(height: 25)
                            .padding(.horizontal, 8)
                            .background(Color.black)
                            .cornerRadius(15)
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(Color.gameRoomGold, lineWidth: 1)
                            )
                    }
                }
            }
            Spacer(minLength: 0)
            HStack(spacing: 0) {
                if showRange {
                    Button(action: {
                        onTapGesture?(.betLimitButton)
                    }, label: {
                        HStack(spacing: 4) {
                            Image(.limitArrow)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 11, height: 10)
                                .clipped()
                            CustomText(betLimitAmount, textColor: .gameRoomGold, font: .robotoMedium(size: 13), lineLimit: 1, isScaleText: false)
                        }
                        .padding(.horizontal, 8)
                        .frame(height: 25)
                        .background(Color.black)
                        .cornerRadius(15)
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.gameRoomGold, lineWidth: 1)
                        )
                    })
                    .buttonStyle(.plain)
                }
                
                Button(action: {
                    print("History tapped")
                    onTapGesture?(.historyButton)
                }, label: {
                    Image("tgRecords")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 25, height: 25)
                        .padding(4)
                })
                .buttonStyle(.plain)
                
                Button(action: {
                    onTapGesture?(.switchTable)
                }, label: {
                    Image(.switchTable)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 25, height: 25)
                        .padding(4)
                })
                .buttonStyle(.plain)
                
                Button(action: {
                    print("Settings tapped")
                    onTapGesture?(.settingButton)
                }, label: {
                    Image("setting_icon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 25, height: 25)
                        .padding(4)
                })
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
    }
}
