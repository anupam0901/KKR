//
//  MainView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 7/8/23.
//

import SwiftUI

struct MainView: View {
    
    @State private var showingPopup = false
    @State private var isShowLogin = false
    @State private var isShowAlertNotice = false
    @State private var alertNoticeData: [AlertNoticeData] = []
    
    @EnvironmentObject var mainViewModel: MainViewModel

    var tabItemList: [TabItem] = [
        .init(label: "tab_home".localizable, activeIcon: "tabBar_home_h", unactiveIcon: "tabBar_home"),
        .init(label: "优惠".localizable, activeIcon: "tabBar_gift_h", unactiveIcon: "tabBar_gift"),
        .init(label: "tab_recharge".localizable, activeIcon: "tabBar_recharge_h", unactiveIcon: "tabBar_recharge"),
        .init(label: "tab_customer_service".localizable, activeIcon: "tabBar_im_h", unactiveIcon: "tabBar_im"),
        .init(label: "tab_member_center".localizable, activeIcon: "tabBar_me_h", unactiveIcon: "tabBar_me")
    ]
    var body: some View {
        ZStack {
            Color(red: 0.02, green: 0.05, blue: 0.11).edgesIgnoringSafeArea(.all)
            VStack(spacing: 0) {
                    switch mainViewModel.selectedTab {
                    case 1:
                        EventView()
                    case 2:
                        DepositsView()
                    case 4:
                        MemberView()
                            .environmentObject(UserDataManager.shared)
                            .environmentObject(mainViewModel)
                    default:
                        HomeView(alertNoticeData: $alertNoticeData, isShowAlertNotice: $isShowAlertNotice, isShowLogin: $isShowLogin)
                            .environmentObject(UserDataManager.shared)
                    }
                Spacer()

                HStack(alignment: .top, spacing: UIScreen.main.bounds.size.width * 0.07) {
                    ForEach(Array(tabItemList.enumerated()), id: \.element.id) { index, item in
                        TabItem(
                            label: item.label,
                            activeIcon: item.activeIcon,
                            unactiveIcon: item.unactiveIcon,
                            isSelected: index == mainViewModel.selectedTab)
                        .onTapGesture {
//                            if index == 3 && UserDataManager.shared.isUserLoggedIn() == false {
//                                showingPopup = true
//                            } else {
                                if (index == 2 || index == 3 || index == 4) && UserDataManager.shared.isUserLoggedIn() == false {
                                    debugPrint("Show login screen UI")
                                    isShowLogin = true
                                } else {
                                    if index == 3 {
                                        showingPopup = true
                                    } else {
                                        mainViewModel.selectedTab = index
                                    }
                                }
//                            }
                        }
                        }
                    }.frame(width: UIScreen.screenWidth, height: 40)
                    .background(Color(red: 0.02, green: 0.05, blue: 0.11))
                }
            if showingPopup {
                Color.black.opacity(0.5).edgesIgnoringSafeArea(.all)
            }
        }
        .fullScreenCover(isPresented: $showingPopup) {
            ServiceView(isPresented: $showingPopup)
        }
        .fullScreenCover(isPresented: $isShowLogin) {
            LoginView(isPresented: $isShowLogin) { isLoginFinish in
                debugPrint("isLoginFinish", isLoginFinish)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
                    isShowAlertNotice = UserPreference.shared.isShowNoticeAlert(list: alertNoticeData)
                })
            }
        }
        .fullScreenCover(isPresented: $isShowAlertNotice) {
            AlertNoticeView(isPresented: $isShowAlertNotice, noticeList: $alertNoticeData)
        }
    }
}

struct TabItem: View {
    let id = UUID()
    var label, activeIcon, unactiveIcon: String
    var isSelected: Bool = false
    var body: some View {
        VStack {
            Image(isSelected ? activeIcon : unactiveIcon).resizable().frame(width: UIScreen.screenWidth * 0.05, height: UIScreen.screenWidth * 0.05)
            Text(label).font(.system(size: 10))
                .foregroundColor(isSelected ? Color(red: 0.29, green: 0.52, blue: 1) : Color(red: 0.12, green: 0.37, blue: 0.55) )
        }.frame(width: 50)
    }
}

struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
    }
}
