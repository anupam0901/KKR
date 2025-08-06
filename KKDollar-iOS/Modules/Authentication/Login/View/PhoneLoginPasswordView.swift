//
//  PhoneLoginPasswordView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 20/05/24.
//

import SwiftUI

struct PhoneLoginPasswordView: View {
    @Binding var loginType: LoginType
    
    var body: some View {
        HStack {
            Text("Login with")
                .font(.system(size: 14))
                .foregroundColor(Color.primaryTextColor)
                .padding(.trailing, 20)

            // Account Login
            Button(action: {
                withAnimation(.spring()) {
                    Utilize.hideKeyboard()
                    loginType = .phoneAndPassword
                }
            }, label: {
                HStack {
                    Image(loginType == .phoneAndPassword ? "radio_selected" : "radio_deSelected")
                        .resizable()
                        .frame(width: 24, height: 24)
                    Text("Password")
                        .font(.system(size: 12))
                        .foregroundColor(loginType == .phoneAndPassword ? Color.primaryThemeColor : Color.placeHolderColor)
                    
                }
            })
            Spacer()
            // Phone Login
            Button(action: {
                withAnimation(.spring()) {
                    Utilize.hideKeyboard()
                    loginType = .phoneAndVerification
                }
            }, label: {
                HStack {
                    Image(loginType == .phoneAndPassword ? "radio_deSelected" : "radio_selected")
                        .resizable()
                        .frame(width: 24, height: 24)
                    Text("OTP")
                        .font(.system(size: 12))
                        .foregroundColor(loginType != .phoneAndPassword ? Color.primaryThemeColor : Color.placeHolderColor)
                    
                }
            })
            Spacer()
        }
    }
}
