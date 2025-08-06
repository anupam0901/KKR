//
//  homeToolBar.swift
//  KKDollar-iOS
//
//  Created by lyborey on 17/10/24.
//

import SwiftUI
import Kingfisher

extension HomeView {
    @ViewBuilder
    var homeToolBarView: some View {
        HStack(spacing: 0) {
            KFImage(URL(string: UserPreference.shared.getLogoImageUrl() ?? ""))
                .placeholder({
                    Image(.placeHolder).resizable()
                })
              //  .placeholder(Image(.placeHolder).resizable())
                .resizable()
                .scaledToFit()
                .frame(width: 45, height: 40)
                .padding(.trailing, 8)
            Spacer()
            HStack(spacing: 15) {
                HStack(spacing: 8) {
                    Button {
                        if UserDataManager.shared.isUserLoggedIn() == false {
                            if Configuration.authSettings != nil {
                                userDataManager.presentLoginScreen = true
                            } else {
                                Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
                            }
                        } else {
                            isShowSetting = true
                        }
                    } label: {
                        Image(UserDataManager.shared.isUserLoggedIn() == false ? .homeProfileIc : .profileDummyImg)
                            .resizable()
                            .frame(width: 26, height: 26)
                            .clipShape(.circle)
                    }
                    if mainViewModel.isToolbarLoading {
                        ShimmerView()
                            .frame(width: 70, height: 30)
                    } else {
                        if userDataManager.isUserLoggedIn() == true {
                            VStack(alignment: .leading, spacing: 1) {
                                HStack(spacing: 2) {
                                    CustomText(userDataManager.getUserData()?.name ?? "", textColor: .commonText, font: .interSemiBold(size: 10))
                                    Text("VIP \(userDataManager.getUserData()?.level ?? 0)")
                                        .font(.system(size: 10, weight: .black))
                                        .italic()
                                        .foregroundColor(.main)
                                }
                                HStack(alignment: .top, spacing: 0) {
                                    if memberViewModel.isMoneyLoading {
                                        ShimmerView()
                                            .frame(width: 45, height: 12)
                                            .cornerRadius(5)
                                    } else {
                                        if isShowBalance {
                                            CustomText(UserPreference.shared.getUserCurrencty(), textColor: .commonText, font: .interBold(size: 10))
                                            CustomText(Configuration.userBalance.formatedAmount, textColor: .commonText, font: .interExtraBold(size: 12))
                                            
                                        } else {
                                            Color.gray.opacity(0.5)
                                                .frame(width: 50, height: 15)
                                                .cornerRadius(5)
                                        }
                                    }
                                    Button {
                                        isShowBalance.toggle()
                                    } label: {
                                        Image(isShowBalance ? .eyeOpen : .eyeClose)
                                            .resizable()
                                            .frame(width: 15, height: 12)
                                    }
                                    .padding(.leading, 3)
                                }
                            }
                        }
                    }
                }
                Button {
                    withAnimation {
                        mainViewModel.showActionSheet = true
                    }
                } label: {
                    HStack(spacing: 5) {
                        if let imgUrl = Configuration.selectedLanguage?.languageIcon {
                            KFImage(URL(string: imgUrl))
                                .placeholder({
                                    Image(.placeHolder).resizable()
                                })
                                .resizable()
                                .frame(width: 20, height: 20)
                                .cornerRadius(30)
                        } else {
                            Image("home_language_en")
                                .resizable()
                                .frame(width: 20, height: 20)
                        }
                        Text(Configuration.selectedLanguage?.languageName ?? "English")
                            .foregroundColor(Color.commonText)
                            .font(.system(size: 13))
                        Image(systemName: "arrowtriangle.down.fill")
                            .resizable()
                            .foregroundColor(Color.commonText)
                            .frame(width: 7, height: 4)
                    }
                }
            }
        }
        .padding(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
        .toolbarEvelation()
        .background(
            NavigationLink("", destination: SettingView().environmentObject(mainViewModel)
                .environmentObject(userDataManager), isActive: $isShowSetting)
        )
    }
}
