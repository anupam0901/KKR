//
//  authButtonPabelView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 17/10/24.
//

import SwiftUI

extension HomeView {
    @ViewBuilder
    var authButtonPabelView: some View {
        if UserDataManager.shared.isUserLoggedIn() == false {
            HStack {
                Image(.homeProfileIc)
                    .resizable()
                    .frame(width: 26, height: 26)
                CustomText(mobileNotLoggedIn.localizable, textColor: Color.authTitle)
                Spacer()
                CustomButton(title: mobileLogin.localizable, width: 90, height: 32, radius: 5) {
                    if Configuration.authSettings != nil {
                        userDataManager.presentLoginScreen = true
                    } else {
                        Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
                    }
                }
                if UserPreference.shared.getRegisterStatus() == true {
                    CustomButton(title: mobileRegister.localizable, isOutline: true, width: 90, height: 32, radius: 5, bgColor: .clear) {
                        if Configuration.authSettings != nil {
                            userDataManager.presentRegisterScreen = true
                        } else {
                            Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
                        }
                    }
                }
            }
            .padding(.horizontal, Dimens.largePadding)
            .frame(height: 50)
            .background(Color.authBg)
        }
    }
}
