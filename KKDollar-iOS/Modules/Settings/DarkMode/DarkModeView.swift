//
//  DarkModeView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 4/9/23.
//

import SwiftUI

struct DarkModeView: View {
    @Binding var isShowTheme: Bool
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("isBlur") var isBlur: Bool = false
    @State private var isDarkModeTemp: Bool = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    isBlur = false
                    isShowTheme = false
            }
            VStack(spacing: 0) {
                Button {
                    isDarkModeTemp = false
                } label: {
                    HStack {
                        Text(mobileLight.localizable)
                            .font(.robotoMedium(size: 16))
                            .foregroundColor(Color.commonText)
                        Spacer()
                        Image(!isDarkModeTemp ? .circleSelected : .circleUnselected)
                    }
                    .padding(.vertical, 15)
                }
                Color.panelDivider
                    .frame(height: 1)
                Button {
                    isDarkModeTemp = true
                } label: {
                    HStack {
                        Text(mobileDark.localizable)
                            .font(.robotoMedium(size: 16))
                            .foregroundColor(Color.commonText)
                        Spacer()
                        Image(isDarkModeTemp ? .circleSelected : .circleUnselected)
                    }
                    .padding(.vertical, 15)
                }
                CustomButton(title: mobileConfirm.localizable) {
                    isBlur = false
                    isDarkMode = isDarkModeTemp
                    isShowTheme = false
                }
            }
            .padding([.horizontal, .bottom], 16)
            .background(Color.cardBg)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.3), radius: 5)
            .padding(30)
        }
        .background(TransparentView())
        .onAppear {
            isBlur = true
            self.isDarkModeTemp = isDarkMode
        }
        .onDisappear {
            isBlur = false
        }
    }
}
