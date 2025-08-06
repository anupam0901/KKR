//
//  LuckyWheelAlertView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 06/10/23.
//

import SwiftUI

struct LuckyWheelAlertView: View {
    @Binding var isVisible: Bool
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        if isVisible {
            ZStack {
                Color.black.opacity(0.7)
                VStack(spacing: 0) {
                    Image("ic_LuckyWheelAlert")
                        .resizable()
                        .frame(width: 300, height: 246)
                        .scaledToFit()
                    Text("lucky_wheel".localizable)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Color.commonOrange)
                        .frame(height: 45)
                    Text("888_waiting".localizable)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Color.commonLightOrange)
                        .frame(height: 45)
                    HStack(spacing: 20) {
                        Button {
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            ZStack {
                                Image("ic_LuckyBack")
                                    .resizable()
                                Text("go_browse_first".localizable)
                                    .foregroundColor(Color.commonDarkOrange)
                                    .font(.system(size: 12))
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .frame(width: 85, height: 40)
                        
                        Button {
                            isVisible = false
                        } label: {
                            ZStack {
                                Image("ic_luckyCountinue")
                                    .resizable()
                                Text("continue_to_register".localizable)
                                    .foregroundColor(Color.white)
                                    .font(.system(size: 12))
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .frame(width: 85, height: 40)
                    }
                    .padding(EdgeInsets(top: 20, leading: 0, bottom: 0, trailing: 0))
                }
            }
            .ignoresSafeArea(.all)
        }
    }
}
