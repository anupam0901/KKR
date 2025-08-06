//
//  KKDollariOSApp.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 8/8/23.

import SwiftUI

@main
struct KKDollariOSApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    @State var isLoadMainApp: Bool = false
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("isConnect") private var isConnect: Bool = Reachability.isConnectedToNetwork()
    @AppStorage("exitBaccarat") var exitBaccarat: Bool = false // Added here for Reset status(If user was kill app from game this never change so I added here)

    init() {
        exitBaccarat = true
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.commonBg)
        appearance.shadowColor = nil
        appearance.shadowImage = UIImage(resource: .shadow)
        appearance.titleTextAttributes = [.foregroundColor: UIColor.commonText]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().tintColor = .white
        
        UIPageControl.appearance().currentPageIndicatorTintColor = UIColor.main
        UIPageControl.appearance().pageIndicatorTintColor = UIColor.white
    }
    var body: some Scene {
        WindowGroup {
            if isLoadMainApp {
                MainAppView() // Replace with your actual main app view
//                BaccartLiveModeCard()
            } else {
                LaunchScreenView(isLoadMainApp: $isLoadMainApp)
                    .preferredColorScheme(isDarkMode ? .dark : .light)
            }
        }
    }
}

struct MainAppView: View {
    @ObservedObject private var networkMonitor = NetworkMonitor.shared
    @StateObject var tgTableListVm = TGTableListViewModel(repository: TGDataRepository.shared)

    @AppStorage("exitBaccarat") var exitBaccarat: Bool = false
    @AppStorage("isConnect") private var isConnect: Bool = Reachability.isConnectedToNetwork()
    @AppStorage("isDarkMode") private var isDarkMode = false
    @StateObject var mainViewModel = MainViewModel()
    @StateObject var viewModel = HomeViewModel()
    @StateObject var activityViewModel = ActivityViewModel()
    @StateObject var gameListVM = GameListViewModel()
    @StateObject var registrationVM = RegistrationViewModel()
    @AppStorage("isBlur") var isBlur: Bool = false
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    @AppStorage("isAuthScreen") var isAuthScreen: Bool = false
    @State private var showRainAnimationView: Bool = false
    @State private var showActionSheet: Bool = false
    @State private var showAlert: Bool = false
    @State private var showAlertForEventEnded: Bool = false
    @State var isClickFinish: Bool = false
    @State var openPriceCenter: Bool = false
    @State var openLogin: Bool = false
    @State var isNotCloseTap: Bool = false
    @State var isNotWinRedEnvelop: Bool = false
    @State var delayTime: Int = 0
    @State var animationOffTime: Int = 0
    @StateObject private var alertManager = GlobalAlertManager()
    @Environment(\.scenePhase) var scenePhase
    @State private var wasInBackground = false

    var body: some View {
        ZStack {
            if networkMonitor.isConnected {
                NavigationView {
                    MainView()
                        .environmentObject(mainViewModel)
                        .environmentObject(viewModel)
                        .environmentObject(gameListVM)
                        .environmentObject(activityViewModel)
                        .environmentObject(alertManager)
                        .environmentObject(registrationVM)
                        .environmentObject(tgTableListVm)
                        .background(NavigationLink("", destination: PrizeClaimView(activityId: mainViewModel.activityId), isActive: $openPriceCenter).hidden())
                        .background(NavigationLink("", destination: LoginView(), isActive: $openLogin).hidden())
                }
                .navigationViewStyle(.stack)
                
                if isShowRedEnvelopIc && !isAuthScreen {
                    DraggableButtonView(time: mainViewModel.formatTime(), isCountDownFinish: Configuration.isCountdownFinish) {
                        if UserDataManager.shared.isUserLoggedIn() == true {
                            CustomLoader.show(autoHide: true)
                            activityViewModel.getActivityDetails(activityId: mainViewModel.activityId) {
                                if activityViewModel.isActivityStarted {
                                    getRemainingEnvelopClick(isFromAlert: false)
                                } else if activityViewModel.isActivityCompleted {
                                    showActivityEndedAlert()
                                }
                            }
                            
                        } else {
                            openLogin = true
                        }
                    }
                }
            } else {
                NoConnectionViewSwiftUI()
            }
        }
        .blur(radius: isBlur ? 3.0 : 0.01, opaque: false)
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .onAppear {
            isBlur = false
            isShowRedEnvelopIc = false
            isAuthScreen = false
            registrationVM.getRegistrationSettings {
                registrationVM.settingAPI = true
                
            } failure: {
                registrationVM.settingAPI = false
                
            }
        }
        .onChange(of: isConnect) { _ in
            if isConnect == true {
                self.mainViewModel.isMainFetched = false
            } else if !isConnect && alertManager.isAlertVisible {
                alertManager.hideAlert()
            }
        }
        .onChange(of: showActionSheet) {_ in
            if showActionSheet == false {
                self.isBlur = false
            }
        }
        .onChange(of: networkMonitor.isConnected) { newValue in
            isConnect = newValue
            if newValue == true {
                if WebSocketService.shared.isConnected == false {
                    self.showRedEnvelop(isFromTokenChange: false) // socket connect if disconnected
                } else {
                    self.showRedEnvelop(isFromTokenChange: true)
                }
            }
        }
        // MARK: Reconnect red envelop socket after login & logout
        .onChange(of: UserDataManager.shared.getUserLoginTokenData()?.accessToken) {_ in
            self.showRedEnvelop(isFromTokenChange: true)
            if Configuration.envelopeClickFinish {
                Configuration.envelopeClickFinish = false
            }
        }
        .onChange(of: exitBaccarat) { _ in
            self.mainViewModel.tgExitChange = exitBaccarat
            if WebSocketService.shared.isConnected == false {
                self.showRedEnvelop(isFromTokenChange: false) // this is for safe side(Becase never close this socket
            }
            if exitBaccarat {
                isAuthScreen = false
            } else if !exitBaccarat {
                isAuthScreen = true
            }
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                if wasInBackground {
                    wasInBackground = false  // Reset the flag
                    showRedEnvelop(isFromTokenChange: false)
                }
            } else if newPhase == .background {
                WebSocketService.shared.disconnect()
                TGWSProtoBufClient.shared.wSProtoDisConnect()
                wasInBackground = true
                print("KKDollariOSApp Background")
            }
        }
        // Red envelop was raining in login screen after token expired, It fixed here
        .onChange(of: isAuthScreen) { _ in
            if isAuthScreen {
                if showRainAnimationView {
                    showRainAnimationView = false
                }
            }
        }
        .onChange(of: Configuration.isCountdownFinish) {_ in
            if Configuration.isCountdownFinish && !isAuthScreen {
                showAlertForRedEnvelop()
            }
        }
        .fullScreenCover(isPresented: $alertManager.isAlertVisible) {
            CustomAlertView1()
                .environmentObject(alertManager)
        }
        .fullScreenCover(isPresented: $showRainAnimationView,
                         content: {
            RedEnvelopeRainView(showAnimationView: $showRainAnimationView, activityId: mainViewModel.activityId,
                                timeline: mainViewModel.timeline,
                                animationOffTime: $animationOffTime,
                                delayOffTime: $delayTime,
                                clickCount: activityViewModel.getRedEnvelopRemainCounts?.remainingTimes ?? 0,
                                totalClicksCounts: activityViewModel.activityDetails?.redPackRain?.perRedPackCeilings ?? 0,
                                envelopOnClickAction: {
            }, action: { _ in
                isNotCloseTap = true
            }, closeAction: { _ in
            }).onAppear {
                self.isBlur = true
                delayTime = activityViewModel.redEnvelopData?.countDownSecond ?? 0
                animationOffTime = getRemainingTimeForPlayRedEnvelop(seconds: (activityViewModel.redEnvelopData?.delayTime ?? 0))
            }.onDisappear {
                if Configuration.envelopeClickFinish {
                    isNotCloseTap = true
                }
                if isNotCloseTap {
                    var dict: [String: Any] = [:]
                    dict = [
                        "activityId": mainViewModel.activityId,
                        "timeLine": mainViewModel.timeline
                    ]
                    CustomLoader.show(autoHide: true)
                    activityViewModel.getRedEnvelopRemainCount(dict: dict) { success in
                        if success {
                            activityViewModel.redPackRainLotteryResult(activityId: mainViewModel.activityId, timeline: mainViewModel.timeline) {
                                if let amount = activityViewModel.redPackRainLotteryResultdata?.totalAward, amount > 0 {
                                    isNotWinRedEnvelop = false
                                } else {
                                    isNotWinRedEnvelop = true
                                }
                                CustomLoader.hide()
                                self.isBlur = true
                                showActionSheet = true
                                self.isNotCloseTap = false
                            }
                        } else {
                            CustomLoader.hide()
                        }
                    }
                    
                }
            }
        })
        
        .fullScreenCover(isPresented: $showActionSheet,
                         content: {
            RedEnvelopWinningView(
                showCard: $showActionSheet,
                isNotWinRedEnvelop: $isNotWinRedEnvelop, totalClicksCounts: activityViewModel.activityDetails?.redPackRain?.perRedPackCeilings ?? 0,
                clickCount: activityViewModel.getRedEnvelopRemainCounts?.remainingTimes ?? 0,
                awardAmount: Utilize.formatToCurrency(Double(activityViewModel.redPackRainLotteryResultdata?.totalAward ?? 0)), pickAgainAction: {
                    if Configuration.envelopeClickFinish {
                        showActionSheet = false
                        self.openPriceCenter = true
                        self.isBlur = false
                    } else {
                        if Configuration.isCountdownFinish {
                            showActionSheet = false
                            showRainAnimationView = true
                        } else {
                            showActionSheet = false
                            showActivityEndedAlert()
                        }
                    }
                }
            )
            .onDisappear {
                self.isBlur = false
            }
        })
    }
    
    func getRemainingTimeForPlayRedEnvelop(seconds: Int) -> Int {
        let calendar = Calendar.current
        let currentMinutes = calendar.component(.minute, from: Date())
        let currentSeconds = calendar.component(.second, from: Date())
        
        if currentMinutes >= seconds {
            return 0
        } else {
            let remainingMinutes = seconds - currentMinutes - 1
            let remainingSeconds = 60 - currentSeconds
            return (remainingMinutes * 60 + (remainingSeconds - delayTime))
        }
    }
    
    // MARK: Socket connection for red envelop
    func showRedEnvelop(isFromTokenChange: Bool) {
        if WebSocketService.shared.isConnected { // reset previous connection (not required but again disconnect and connect for latest info)
            WebSocketService.shared.disconnect()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            WebSocketService.shared.connect(successCallback: { data in
                if ((data.beginTipTime ?? 0) * 60 >= data.nextGameTime ?? 0 && data.nextGameTime ?? 0 >= 0) || data.status == 0 {
                    isShowRedEnvelopIc = true
                    mainViewModel.activityId = data.activityId ?? 0
                    mainViewModel.timeline = data.currentTimeStr ?? ""
                    if data.status == 1 {
                        Configuration.isCountdownFinish = false
                        mainViewModel.startTimer(seconds: data.nextGameTime ?? 0)
                    } else {
                        Configuration.isCountdownFinish = true
                    }
                } else {
                    isShowRedEnvelopIc = false
                }
            })
        })
        // ProtoBuf socket
//        if !isFromTokenChange {
        // eveytime logout or login, it will reconnect
        TGWSProtoBufClient.shared.connectWSSocket(reconnect: true)
//        }
    }
    
    func getRemainingEnvelopClick(isFromAlert: Bool) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": mainViewModel.activityId,
            "timeLine": mainViewModel.timeline
        ]
        activityViewModel.getRedEnvelopRemainCount(dict: dict) { success in
            if success {
                CustomLoader.hide()
                if activityViewModel.getRedEnvelopRemainCounts?.remainingTimes ?? 0 != 0 {
                    Configuration.envelopeClickFinish = false
                    showRainAnimationView = true
                    self.isBlur = true
                } else {
                    if isFromAlert {
                        alertManager.hideAlert()
                        Configuration.envelopeClickFinish = true
                    }
                    Configuration.envelopeClickFinish = true
                    self.isBlur = true
                    showAlertForRedEnvelop()
                }
            } else {
                CustomLoader.hide()
            }
        }
    }
    
    func showAlertForRedEnvelop() {
        alertManager.showAlert(
            type: .redEnvelope, title: Configuration.envelopeClickFinish ? mobileOops.localizable : mobileTip.localizable,
            subTitle: Configuration.envelopeClickFinish ? mobileTheNumberOfTimesAvailableForThisEventHasBeenUsedUp.localizable :
                mobileDoYouWantToStartRedEnvelopRainActivity.localizable, confirmButtonTitle: Configuration.envelopeClickFinish ? "" : mobileConfirm.localizable,
            onConfirm: {
                if UserDataManager.shared.isUserLoggedIn() == true {
                    Configuration.envelopeClickFinish = false
                    if !Configuration.envelopeClickFinish {
                        activityViewModel.getActivityDetails(activityId: mainViewModel.activityId) {
                            getRemainingEnvelopClick(isFromAlert: true)
                        }
                    }
                } else {
                    alertManager.hideAlert()
                    openLogin = true
                }
            },
            onCancel: {}
        )
    }
    
    func showActivityEndedAlert() {
        alertManager.showAlert(
            type: .none, title: mobileOops.localizable,
            subTitle: mobileThisRedEnvelopRainActivityHasEnded.localizable, confirmButtonTitle: "",
            onConfirm: {
            },
            onCancel: { }
        )
    }
}
