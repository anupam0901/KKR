//
//  UserDetailsView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 28/8/23.
//

import Foundation
import SwiftUI

// MARK: - User details show when user is logged in

extension HomeView {
    var authorizationView: some View {
        HStack(spacing: 5) {
            HStack(spacing: 5) {
                Image("home_userIcon")
                Text("未登录".localizable)
                    .font(.system(size: 14))
                    .fontWeight(.semibold)
                    .foregroundColor(Color.commonText)
            }
            Spacer()
            if homeViewModel.isShowRegisterButton {
                NavigationLink("", destination: RegistrationView())
            }
            Button {
                userDataManager.presentLoginScreen = true
            } label: {
                Text("login".localizable)
                    .font(.system(size: 12))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 25)
                    .background(Color.main)
                    .cornerRadius(4)
            }
        }.padding()
    }
    
    var userDetailsView: some View {
        HStack(spacing: 10) {
            HStack(alignment: .center, spacing: 5) {
                Image("user_logo")
                    .resizable()
                    .frame(width: 35, height: 35)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 3) {
                        Text(userDataManager.getUserName())
                            .multilineTextAlignment(.center)
                            .font(.roboto(size: 12))
                            .foregroundColor(.commonText)
                        ZStack {
                            Image("home_left_h")
                                .resizable()
                                .frame(width: 32, height: 12)
                                .cornerRadius(3)
                            HStack(spacing: 2) {
                                Image("home_vip")
                                    .resizable()
                                    .renderingMode(.template)
                                    .foregroundColor(.white)
                                    .frame(width: 18, height: 8)
                                Text("\(userDataManager.getUserData()?.level ?? 0)")
                                    .font(.roboto(size: 12))
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                    }
//                    Spacer(minLength: 0)
                    Text("\(UserPreference.shared.getUserCurrencty())\(userDataManager.getUserMoney()?.money ?? "")")
                        .font(.roboto(size: 10))
                        .foregroundColor(.commonText)
                }
            }
            Spacer(minLength: 0)
//            Button {
//                withAnimation {
//                    homeViewModel.gameViewasList.toggle()
//                }
//            } label: {
//                Image(homeViewModel.gameViewasList ? .listIcon : .gridIcon)
//                    .resizable()
//                    .frame(width: 30, height: 30)
//            }
//            Button {
//                homeViewModel.showGameFilter.toggle()
//            } label: {
//                Image(.gameFilter)
//                    .resizable()
//                    .frame(width: 30, height: 30)
//            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 16)
    }
    
//            HStack(spacing: 3) {
//                VStack(alignment: .center, spacing: 5) {
//                    Text("withdraw_amount_available".localizable)
//                        .multilineTextAlignment(.center)
//                        .font(.system(size: 10))
//                        .lineLimit(2)
//                        .minimumScaleFactor(0.5)
//                        .foregroundColor(Color.homeFontColor)
//                    Spacer(minLength: 0)
//                    Text("\(UserPreference.shared.getUserCurrencty())\(userDataManager.getUserMoney()?.drawMoney ?? "")")
//                        .font(.system(size: 14))
//                        .foregroundColor(Color.homeFontColor)
//                }
//                
//                VStack(alignment: .center, spacing: 5) {
//                    Text("unfinished_rolling".localizable)
//                        .multilineTextAlignment(.center)
//                        .font(.system(size: 10))
//                        .lineLimit(2)
//                        .minimumScaleFactor(0.5)
//                        .foregroundColor(Color.homeFontColor)
//                    Spacer(minLength: 0)
//                    Text("\(UserPreference.shared.getUserCurrencty())\(userDataManager.getUserMoney()?.unfinshTurnover ?? "")")
//                        .font(.system(size: 14))
//                        .foregroundColor(Color.homeFontColor)
//                }
//            }
}
