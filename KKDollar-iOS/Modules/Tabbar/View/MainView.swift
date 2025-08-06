//
//  MainView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 7/8/23.
//

import SwiftUI
import WebKit
import Combine
import Contacts

struct MainView: View {
    @EnvironmentObject var tgTableListVm: TGTableListViewModel
    @EnvironmentObject var mainViewModel: MainViewModel
    @EnvironmentObject var viewModel: HomeViewModel
    @EnvironmentObject var gameListVM: GameListViewModel
    @EnvironmentObject var alertManager: GlobalAlertManager
    @StateObject var userDataManager = UserDataManager.shared
    @StateObject var memberViewModel = MemberViewModel()
    @StateObject var eventViewModel = EventViewModel()
    @EnvironmentObject var registrationVM: RegistrationViewModel
    @EnvironmentObject var activityViewModel: ActivityViewModel
    @State private var isShowServicePopup = false
    @State private var isShowAlertNotice = false
    @State private var isShowAdsView = true
    @State private var alertNoticeData: [AlertNoticeData] = []
    @State private var selectedLanguage = Configuration.getSelectedLanguage(code: Configuration.userLanguage())
    @State private var showRainAnimationView: Bool = false
    
    @State private var isShowAddBankScreen = false
    @State private var isShowVIPScreen = false
    @State private var isShowProxyCenterScreen = false
    @State private var isWebViewLoaded = false
    @State var isClickFinish: Bool = false
    @State private var isShowTelegramBot = false
    var isAlloweLandscape: Bool = false
    @State private var langAPI = false
    @State private var showRippleIndex: Int?
    @State private var translateAPI = false
    @State private var showActionSheet: Bool = false
    @State private var showBindCardAlert: Bool = false
    @State private var openAddBankCardView: Bool = false
    @SceneStorage("isRedDotVIP") var isRedDotVIP: Bool = false
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    @AppStorage("isShowBalance") var isShowBalance: Bool = true
    @AppStorage("expiredBaccarat") var expiredBaccarat: Bool = false
    @StateObject private var webSocketService = WebSocketService.shared
    let tabItemList: [TabItem] = [
        .init(label: mobileHome, activeIcon: .homeActiveIc, icon: .homeIc),
        .init(label: mobileEvent, activeIcon: .eventsActiveIc, icon: .eventsIc),
        .init(label: mobileDeposit, activeIcon: .depositActiveIC, icon: .depositIc),
        .init(label: mobileSupport, activeIcon: .serviceActiveIc, icon: .serviceIc),
        .init(label: mobileMember, activeIcon: .memberActiveIc, icon: .memberIc),
        .init(label: mobileRecharge, activeIcon: .telegram, icon: .telegram)
    ]
    
    var body: some View {
        ZStack {
            Group {
                (UserDataManager.shared.isUserLoggedIn() == false && mainViewModel.selectedTab == 0 && !mainViewModel.isHomeLoading)
                ? Color.authBg : Color.commonBg
            }.animation(nil, value: mainViewModel.selectedTab)
            ZStack(alignment: .bottomLeading) {
                if mainViewModel.isMainLoading {
                    MainShimmer()
                } else {
                    VStack(spacing: 0) {
                        VStack(spacing: 0) {
                            switch mainViewModel.selectedTab {
                            case 1:
                                EventView()
                                    .environmentObject(eventViewModel)
                                    .environmentObject(viewModel)
                                    .environmentObject(userDataManager)
                                    .environmentObject(gameListVM)
                                    .environmentObject(mainViewModel)
                            case 2:
                                DepositsView()
                                    .environmentObject(mainViewModel)
                            case 3:
                                ServiceView()
                                    .environmentObject(viewModel)
                            case 4:
                                MemberView { }
                                    .environmentObject(userDataManager)
                                    .environmentObject(mainViewModel)
                                    .environmentObject(viewModel)
                                    .environmentObject(memberViewModel)
                                    .environmentObject(alertManager)
                            default:
                                HomeView(alertNoticeData: $alertNoticeData,
                                         isShowAlertNotice: $isShowAlertNotice,
                                         isShowServicePopup: $isShowServicePopup)
                                .environmentObject(mainViewModel)
                                .environmentObject(viewModel)
                                .environmentObject(memberViewModel)
                                .environmentObject(gameListVM)
                                .environmentObject(userDataManager)
                                .environmentObject(activityViewModel)
                                .environmentObject(alertManager)
                                .environmentObject(tgTableListVm)
                            }
                        }
                        .animation(nil, value: mainViewModel.selectedTab)
                        Spacer(minLength: 0)
                        
                        HStack(alignment: .bottom, spacing: 0) {
                            // 0. Home
                            TabItem(
                                label: mobileHome.localizable,
                                activeIcon: .homeActiveIc,
                                icon: .homeIc,
                                isSelected: mainViewModel.selectedTab == 0) {
                                    mainViewModel.selectedTab = 0
                                }
                            
                            // 1. Event
                            TabItem(label: mobileEvent.localizable,
                                    activeIcon: .eventsActiveIc,
                                    icon: .eventsIc,
                                    isSelected: mainViewModel.selectedTab == 1) {
                                mainViewModel.selectedTab = 1
                            }
                            
                            // 2. Deposit
                            TabItem(label: mobileDeposit.localizable,
                                    activeIcon: .depositActiveIC,
                                    icon: .depositIc,
                                    isSelected: mainViewModel.selectedTab == 2,
                                    isHidden: !Configuration.isRechargeConfigOnlineActive &&
                                    !Configuration.isRechargeConfigOfflineActive &&
                                    !Configuration.isRechargeConfigVirtualCoinActive) {
                                if UserDataManager.shared.isUserLoggedIn() == false {
                                    if Configuration.authSettings != nil {
                                        userDataManager.presentLoginScreen = true
                                    } else {
                                        Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
                                    }
                                } else {
                                    mainViewModel.selectedTab = 2
                                }
                            }
                            
                            // 3. Support
                            TabItem(label: mobileSupport.localizable,
                                    activeIcon: .serviceActiveIc,
                                    icon: .serviceIc,
                                    isSelected: mainViewModel.selectedTab == 3) {
                                mainViewModel.selectedTab = 3
                            }
                            
                            // 4. Memember
                            TabItem(label: mobileMember.localizable,
                                    activeIcon: .memberActiveIc,
                                    icon: .memberIc,
                                    isSelected: mainViewModel.selectedTab == 4,
                                    isRedDot: (mainViewModel.isRedDotRolling || isRedDotVIP)
                                    && userDataManager.isUserLoggedIn()) {
                                if UserDataManager.shared.isUserLoggedIn() == false {
                                    if Configuration.authSettings != nil {
                                        userDataManager.presentLoginScreen = true
                                    } else {
                                        Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
                                    }
                                } else {
                                    mainViewModel.selectedTab = 4
                                }
                            }
                            
                            // 5. Telegram
                            TabItem(label: mobileRecharge.localizable,
                                    activeIcon: .telegram,
                                    icon: .telegram,
                                    isSelected: false,
                                    isShowRippleIndex: false,
                                    isHidden: viewModel.telegramList?.isEmpty ?? true) {
                                if UserDataManager.shared.isUserLoggedIn() == false {
                                    if Configuration.authSettings != nil {
                                        userDataManager.presentLoginScreen = true
                                    } else {
                                        Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
                                    }
                                } else {
                                    if !(viewModel.telegramList?.isEmpty ?? true) {
                                        isShowTelegramBot = true
                                    } else {
                                        Toast.showNegativeMessage(message: mobileNoDataFound.localizable)
                                    }
                                }
                            }
                        }
                        .frame(width: UIScreen.screenWidth, height: 70)
                        .background(Color.headerNavBar.ignoresSafeArea())
                        .cornerRadius(16, corners: [.topLeft, .topRight])
                    }
                    .ignoresSafeArea(.keyboard)
                }
            }
            .onAppear {
                getMainHomeData()
                // Call data every time if user is not login for event list
                if UserDataManager.shared.isUserLoggedIn() == false {
                    eventViewModel.isEventFetched = false
                }
            }
            
            .onChange(of: Configuration.isContactSupport) { _ in
                mainViewModel.selectedTab = 3
            }
            .onChange(of: Configuration.isAuthScreen) { _ in
                if Configuration.isAuthScreen {
                    Configuration.isAuthScreen = false
                }
            }
            
            .onChange(of: userDataManager.getUserLoginTokenData()?.accessToken ?? "") { _ in
                isShowBalance = true // reset it to show when log out
                eventViewModel.isEventFetched = false // reset this flag when token changed
                if let token = UserDataManager.shared.getUserLoginTokenData()?.accessToken, !token.isEmpty {
                    mainViewModel.isToolbarLoading = true
                    let group = DispatchGroup()
                    
                    group.enter()
                    memberViewModel.getUserData {
                        group.leave()
                    }
                    
                    group.enter()
                    memberViewModel.getVipLevelInfo { res in
                        if let data = res {
                            let isRedDotVIP = memberViewModel.getLevelInfoWithShowtip(type: 0, data: data)
                            let passwordStatus = userDataManager.getUserData()?.passwordStatus
                            if isRedDotVIP || passwordStatus == 0 {
                                self.isRedDotVIP = true
                            } else {
                                self.isRedDotVIP = false
                            }
                        }
                        group.leave()
                    }
                    
                    group.enter()
                    memberViewModel.getUserMoneyData { data in
                        if let chipMoneyStr = Float(data?.washCode ?? "0.00") {
                            if chipMoneyStr > 1 {
                                mainViewModel.isRedDotRolling = true
                            } else {
                                mainViewModel.isRedDotRolling = false
                            }
                        }
                        group.leave()
                    }
                    if Configuration.isTelegramRechargeActive {
                        group.enter()
                        viewModel.getTelegramList {
                            group.leave()
                        }
                    }
                    
                    group.notify(queue: .main) {
                        DispatchQueue.main.asyncAfter(deadline: .now()+0.5) {
                            mainViewModel.isToolbarLoading = false
                        }
                    }
                }
            }
            .onChange(of: Configuration.lang) { _ in
                eventViewModel.isEventFetched = false // reset this flag when language changed
                mainViewModel.isHomeLoading = true
                gameListVM.gamePlaform = []
                viewModel.banners = nil
                viewModel.announcement = nil
                let group = DispatchGroup()
                
                group.enter()
                mainViewModel.getKeyTranslations {
                    tgTableListVm.getLanguageChange(lang: UserPreference.shared.getLanguageObj()?.languageCode ?? "en-US")
                    group.leave()
                } failure: { err in
                    Toast.showNegativeMessage(message: err)
                    group.leave()
                }
                
                group.enter()
                gameListVM.getGamePlaformList {
                    group.leave()
                }
                
                group.enter()
                viewModel.getBanner {
                    group.leave()
                }
                
                group.enter()
                viewModel.getAnnouncement {
                    group.leave()
                }
                
                group.notify(queue: .main) {
                    mainViewModel.isHomeLoading = false
                    
                }
            }
            .background(
                NavigationLink("", destination: LoginView(), isActive: $userDataManager.presentLoginScreen).hidden()
            )
            .background(
                NavigationLink("", destination: RegistrationView(), isActive: $userDataManager.presentRegisterScreen).hidden()
            )
            .background(
                NavigationLink("", destination: AddBankCardView {
                    if UserDataManager.shared.getUserData()?.bindCardNumber ?? 0 == 0 {
                        memberViewModel.getUserData {
                            print("memberViewModel.userData?.bindCardNumber", memberViewModel.userData?.bindCardNumber ?? 0)
                            if memberViewModel.userData?.bindCardNumber ?? 0 == 1 {
                                mainViewModel.getMerchantInfoByDomainName {
                                    if Configuration.isTelegramRechargeActive {
                                        viewModel.getTelegramList {
                                        }
                                    }
                                } failure: {}
                                
                            }
                            
                        }
                    }
                }, isActive: $openAddBankCardView).hidden()
            )
            .fullScreenCover(isPresented: $isShowAlertNotice) {
                AlertNoticeView(isPresented: $isShowAlertNotice, noticeList: $alertNoticeData)
            }
            .onChange(of: Configuration.isCountdownFinish) { _ in
                if showBindCardAlert {
                    showBindCardAlert = false
                }
            }
            
            .overlay(
                LanguageDropDown(
                    showActionSheet: $mainViewModel.showActionSheet,
                    arrLang: $mainViewModel.arrLanguages
                )
            )
            if isShowAlertNotice || isShowServicePopup {
                Color.black.opacity(0.5).edgesIgnoringSafeArea(.all)
            }
            
            if isShowAddBankScreen {
                NavigationLink("", destination: AddBankCardView(), isActive: $isShowAddBankScreen)
            }
            if isShowVIPScreen {
                NavigationLink("", destination: VIPView().environmentObject(mainViewModel), isActive: $isShowVIPScreen)
            }
            if isShowProxyCenterScreen {
                NavigationLink("", destination: AgentCenterView(), isActive: $isShowProxyCenterScreen)
            }
        }
        .background(
            Color.headerNavBar.ignoresSafeArea()
        )
        .fullScreenCover(isPresented: $isShowTelegramBot) {
            TelegramBotView(isShowTelegramBot: $isShowTelegramBot, telegramList: viewModel.telegramList)
        }
        
        .onChange(of: expiredBaccarat) { _ in
            print("expiredBaccarat --", expiredBaccarat)
            UserDefaults.standard.removeObject(forKey: UserPreferenceKeys.keyUserLoginTokenData.rawValue)
            UserDefaults.standard.removeObject(forKey: UserPreferenceKeys.keyUserDetailsData.rawValue)
            UserDefaults.standard.removeObject(forKey: UserPreferenceKeys.keyUserMoneyData.rawValue)
            UserPreference.shared.resetDataOnLogout()
            Utilize.popToRootView(animated: true)
        }
    }
    
}

extension MainView {
    func getMainHomeData() {
        if !mainViewModel.isMainFetched {
            mainViewModel.isMainLoading = true
            let group = DispatchGroup()
            group.enter()
            mainViewModel.getMerchantInfoByDomainName(success: {
//                self.langAPI = false
//                self.translateAPI = false
//                self.registrationVM.settingAPI = false
                if !langAPI {
                    group.enter()
                    mainViewModel.getLanguageList(success: {
                        if !translateAPI {
                            group.enter()
                            mainViewModel.getKeyTranslations(success: {
                                // self.showRedEnvelop()  closed temporary 26/jul
                                TGWSProtoBufClient.shared.connectWSSocket()
                                translateAPI = true
                                group.leave()
                            }, failure: { _ in
                                translateAPI = false
                                group.leave()
                            })
                        }
                        
                        if gameListVM.gamePlaform.isEmpty {
                            group.enter()
                            gameListVM.getGamePlaformList {
                                group.leave()
                            }
                        }
                        if viewModel.banners == nil {
                            group.enter()
                            viewModel.getBanner {
                                group.leave()
                            }
                        }
                        
                        if viewModel.announcement == nil {
                            group.enter()
                            viewModel.getAnnouncement {
                                group.leave()
                            }
                        }
                        
                        group.enter()
                        viewModel.getHomeBottomImages {
                            group.leave()
                        }
//                        DispatchQueue.global().async {
//                            let store = CNContactStore()
//                            store.requestAccess(for: .contacts) { (granted, error) in
//                                if error != nil {
//                                    // print("failed to request access", error)
//                                    return
//                                }
//                                if granted {
//                                    mainViewModel.saveVisitsDevice()
//                                }
//                            }
//                        }
                        
                        if userDataManager.isUserLoggedIn() == true {
                            group.enter()
                            memberViewModel.getUserData {
                                group.leave()
                            }
                            
                            group.enter()
                            memberViewModel.getVipLevelInfo { res in
                                group.leave()
                                if let data = res {
                                    let isRedDotVIP = memberViewModel.getLevelInfoWithShowtip(type: 0, data: data)
                                    let passwordStatus = userDataManager.getUserData()?.passwordStatus
                                    if isRedDotVIP || passwordStatus == 0 {
                                        self.isRedDotVIP = true
                                    } else {
                                        self.isRedDotVIP = false
                                    }
                                }
                            }
                            
                            group.enter()
                            memberViewModel.getUserMoneyData { data in
                                group.leave()
                                if let chipMoneyStr = Float(data?.washCode ?? "0.00") {
                                    if chipMoneyStr > 1 {
                                        mainViewModel.isRedDotRolling = true
                                    } else {
                                        mainViewModel.isRedDotRolling = false
                                    }
                                }
                            }
                            
                            if Configuration.isTelegramRechargeActive {
                                group.enter()
                                viewModel.getTelegramList {
                                    group.leave()
                                }
                            }
                        }
                        langAPI = true
                        group.leave()
                    }, failure: {
                        langAPI = false
                        group.leave()
                    })
                }
                
                if !registrationVM.settingAPI {
                    group.enter()
                    registrationVM.getRegistrationSettings {
                        registrationVM.settingAPI = true
                        group.leave()
                    } failure: {
                        registrationVM.settingAPI = false
                        group.leave()
                    }
                }
                
                group.leave()
            }, failure: {
                print("From mainnnnnn1111")
                SthWentWrongView.shared.show {
                    getMainHomeData()
                }
                group.leave()
            })
            
            group.notify(queue: .main) {
                mainViewModel.isMainLoading = false
                mainViewModel.isHomeLoading = false
                
                if langAPI && translateAPI && registrationVM.settingAPI {
                    mainViewModel.isMainFetched = true
                } else {
                    SthWentWrongView.shared.show {
                        getMainHomeData()
                    }
                }
            }
        }
    }
    
    func showRedEnvelop() {
        // MARK: removed condition after compare with H5 as they are connect the socket always
        webSocketService.connect(successCallback: { data in
            if ((data.beginTipTime ?? 0) * 60 >= data.nextGameTime ?? 0 && data.nextGameTime ?? 0 >= 0) || data.status == 0 {
                isShowRedEnvelopIc = true
                mainViewModel.activityId = data.activityId ?? 0
                mainViewModel.timeline = data.currentTimeStr ?? ""
                if data.status == 1 && Configuration.isCountdownFinish == false {
                    Configuration.isCountdownFinish = false
//                    DispatchQueue.main.async {
                        mainViewModel.startTimer(seconds: data.nextGameTime ?? 0)
//                    }
                    
                } else {
                    Configuration.isCountdownFinish = true
                }
            } else {
                isShowRedEnvelopIc = false
            }
        })
        
        // ProtoBuf socket
        TGWSProtoBufClient.shared.connectWSSocket()
    }
    
    func manageNavigationFromWebViewClickEvent(url: String) {
        if url.contains("gotoactive://ProxyCenter") {
            debugPrint("Show ProxyCenter screen")
            if isShowProxyCenterScreen == false {
                isShowProxyCenterScreen = true
            }
        } else if url.contains("gotoactive://VIP") {
            debugPrint("Show VIP screen")
            if isShowVIPScreen == false {
                isShowVIPScreen = true
            }
            
        } else if url.contains("BankCard") {
            debugPrint("Show BankCard screen")
            if isShowAddBankScreen == false {
                isShowAddBankScreen = true
            }
            
        } else if url.contains("gotoactive://login") {
            debugPrint("Show login screen")
            UserDataManager.shared.logoutUser(isAutoLogout: true)
        }
    }
}
