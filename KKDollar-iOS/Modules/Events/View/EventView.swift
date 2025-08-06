//
//  EventView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 10/8/23.
//

import SwiftUI

struct EventView: View {
    @EnvironmentObject var eventVM: EventViewModel
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var userDataManager: UserDataManager
    @EnvironmentObject var gameListVM: GameListViewModel
    @EnvironmentObject var alertManager: GlobalAlertManager
    @EnvironmentObject var mainVm: MainViewModel
    @StateObject var activityVm = ActivityViewModel()
    @StateObject var memberVM = MemberViewModel()
    @State var currentTime: String = ""
    @State private var scrollPosition: CGPoint = .zero
    @State private var maxPosition: CGPoint = .zero
    @State private var isRefresh: Bool = false
    @State private var willRefresh: Bool = false
    @State private var isNavigate: Bool = false
    @State private var isNavigateToTournamentMainView: Bool = false
    @State private var isNavigateToRechargeView: Bool = false
    @State private var isNavigateToRegistrationView: Bool = false
    @State private var isNavigateToReferralBonusView: Bool = false
    @State private var isNavigateTurnoverActivity: Bool = false
    @State private var isNavigateToFirstDepositActivity: Bool = false
    @State private var isNavigateSpinningWheel: Bool = false
    @State private var isNavigateToRedEnvelop: Bool = false
    @State private var isNavigateRechargeJoin: Bool = false
    @State private var isNavigateNewMemberFD: Bool = false
    @State private var isNavigateVenueDialyDeposit: Bool = false
    @State private var showGameList = false
    @State private var showWebView = false
    @State private var isAlloweLandscape = false
    @State private var activityId: Int = 0
    @State private var mainTitle: String = ""
    private let token = UserDataManager.shared.getUserLoginToken()
    
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea()
            VStack(spacing: 0) {
                CustomText(mobileEvent.localizable, font: .interBold(size: 16))
                    .toolbarEvelation()
                if eventVM.isLoading {
                    EventShimmer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 7) {
                            BannerView(banners: homeVM.banners) { banner in
                                if let isRedirect = banner.isRedirect, isRedirect {
                                    switch banner.redirectTypeID {
                                    case 1: // For game
                                        if let item = gameListVM.findGame(gameList: gameListVM.gamePlaform,
                                                                          redirectUrl: Int(banner.redirectURL ?? "0") ?? 0) {
                                            handleCardTap(item: item)
                                        }
                                    case 2: // For Event Activity
                                        activityId = Int(banner.redirectURL ?? "0") ?? 0
                                        mainTitle = banner.activityName ?? ""
                                        if let aType = banner.activityType {
                                            print("ActiveType:\(aType) activityId:\(activityId)")
                                            activityVm.activityType = aType
                                            navigationSwitchActivity(aType: aType)
                                        }
                                    default:
                                        if let link = banner.redirectURL, let appURL = URL(string: link) {
                                            if UIApplication.shared.canOpenURL(appURL) {
                                                if #available(iOS 10.0, *) {
                                                    UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
                                                } else {
                                                    UIApplication.shared.openURL(appURL)
                                                }
                                            } else {
                                                Toast.showNegativeMessage(message: mobileInvalidWebLink.localizable)
                                            }
                                        } else {
                                            Toast.showNegativeMessage(message: mobileInvalidWebLink.localizable)
                                        }
                                    }
                                    
                                }
                            }
                            .padding(.top, 7)
                            AnnoucementView(annouceumentList: $homeVM.announcement) { data in
                                alertManager.anncounement = data
                                alertManager.showAlert(
                                    type: .none,
                                    title: mobileSystemAnnouncement.localizable,
                                    haveCrossBtn: true,
                                    confirmButtonTitle: "",
                                    cancelButtonTitle: "",
                                    onCancel: {
                                        alertManager.anncounement = nil
                                    }
                                )
                            }
                            if let event = eventVM.eventList, !event.isEmpty {
                                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.mediumPadding), count: 2), spacing: Dimens.mediumPadding) {
                                    ForEach(event, id: \.id) { event in
                                        EventCard(event: event)
                                            .onTapGesture {
                                                activityId = event.id ?? 0
                                                mainTitle = event.name ?? ""
                                                if let aType = event.activeType {
                                                    print("ActiveType:\(aType) activityId:\(activityId)")
                                                    activityVm.activityType = aType
                                                    navigationSwitchActivity(aType: aType)
                                                }
                                            }
                                    }
                                }
                                .padding(.horizontal, Dimens.largePadding)
                            } else {
                                DataView(isEmpty: true, content: {})
                            }
                            Spacer(minLength: 0)
                        }
                        .padding([.bottom], Dimens.largePadding)
                    }
                    .refreshable {
                        eventVM.isEventFetched = false
                        getEventData()
                    }
                }
            }
        }
        .background(
            NavigationLink("", destination: RegistartionBounsView(activityId: self.activityId, title: self.mainTitle), isActive: $isNavigateToRegistrationView).hidden())
        .background(NavigationLink("", destination: RechargeBonusActivityView(activityId: self.activityId, title: self.mainTitle).environmentObject(alertManager),
                                   isActive: $isNavigateToRechargeView).hidden())
        .background(NavigationLink("", destination: ReferralBonusView(activityId: self.activityId, title: self.mainTitle), isActive: $isNavigateToReferralBonusView).hidden())
        .background(NavigationLink("", destination: TurnoverActivityView(title: self.mainTitle, activityId: self.activityId).environmentObject(alertManager),
                                   isActive: $isNavigateTurnoverActivity).hidden())
        .background(NavigationLink("", destination: TournamentMainView(activityId: self.activityId)
            .environmentObject(userDataManager).environmentObject(alertManager), isActive: $isNavigateToTournamentMainView).hidden())
        .background(NavigationLink("", destination: LuckyWheelView(activityId: self.activityId).environmentObject(alertManager), isActive: $isNavigateSpinningWheel).hidden())
        .background(NavigationLink("", destination: RedEnvelopActivityView(activityId: self.activityId, title: self.mainTitle), isActive: $isNavigateToRedEnvelop).hidden())
        .background(NavigationLink("", destination: FirstDepositActivityView(activityId: self.activityId).environmentObject(alertManager), 
                                   isActive: $isNavigateToFirstDepositActivity).hidden())
        .background(NavigationLink("", destination: RechargeJoinActivityView(activityId: self.activityId), isActive: $isNavigateRechargeJoin).hidden())
        .background(NavigationLink("", destination: NewMemberFDActivityView(activityId: self.activityId).environmentObject(activityVm)
            .environmentObject(alertManager), isActive: $isNavigateNewMemberFD).hidden())
        .background(NavigationLink("", destination: VenueDailyDepositActivityView(activityId: self.activityId).environmentObject(alertManager),
                                   isActive: $isNavigateVenueDialyDeposit).hidden())
        .fullScreenCover(isPresented: $showWebView) {
            WebViewVcWrapper(titleGame: homeVM.titleGame, urlString: gameListVM.gameLink ?? "", isLandscape: isAlloweLandscape, isWmGame: Configuration.isWmGame)
                .edgesIgnoringSafeArea(.all)
        }
        .background(
            NavigationLink("", destination: SubGameListingView(isRedEnvelopActive: mainVm.isRedEnvelopActive,
                                                               selectedGame: homeVM.selectedGame) {
            }, isActive: $showGameList)
        )
        .titleNav(title: "", isSubView: false)
        .onAppear {
            getEventData()
            if Configuration.openDepostiView {
                mainVm.selectedTab = 2
            }
            if homeVM.selectedGame != nil {
                memberVM.getSingleRecoverWallet(gameVenueCode: homeVM.selectedGame?.gameVenueCode ?? "") { _ in
                }
                homeVM.selectedGame = nil
            }
        }
    }
    
    private func getEventData() {
        if token != userDataManager.getUserLoginTokenData()?.accessToken ?? "" {
            eventVM.isEventFetched = false
        }
        if !eventVM.isEventFetched {
            eventVM.isLoading = true
            homeVM.announcement = nil
            let group = DispatchGroup()
            group.enter()
            homeVM.getBanner {
                group.leave()
            }
            
            group.enter()
            homeVM.getAnnouncement {
                group.leave()
            }
            group.enter()
            eventVM.getEventList {
                group.leave()
            }
            
            group.notify(queue: .main) {
                eventVM.isLoading = false
                eventVM.isEventFetched = true
            }
        }
    }
    
    func handleCardTap(item: Items) {
        gameListVM.itemId = item.id ?? 0
        Configuration.isWmGame = (item.gameVenueCode == "WM")
        if UserDataManager.shared.isUserLoggedIn() == false {
            if Configuration.authSettings != nil {
                userDataManager.presentLoginScreen = true
            } else {
                Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
            }
        } else {
            homeVM.titleGame = item.platformName
            homeVM.selectedGame = item
            UserPreference.shared.saveLastWalletSelectedName(name: item.gameVenueCode)
            if item.gameMode {
                showGameList = true
            } else {
                gameListVM.getGameOpenLink(gamePlatformId: item.id ?? 0, gameId: 0, isSubGameLlist: false) {
                    isAlloweLandscape = item.allowedLandscape
                    showWebView = true
                }
            }
        }
    }
    
    func navigationSwitchActivity(aType: Int) {
        switch aType {
        case 1: // firstDepositActivity
            isNavigateToFirstDepositActivity = true
            
        case 2: // runningWaterActivity
            isNavigateToTournamentMainView = true
            
        case 3: // turnoverActivity
            isNavigateTurnoverActivity = true
                
        case 4: // Spinny wheel(luckyWheelActivity)
                isNavigateSpinningWheel = true
        
        case 5: // topupActivity Tournament
//            if UserDataManager.shared.isUserLoggedIn() == false {
//                UserDataManager.shared.presentLoginScreen = true
//            } else {
                isNavigateToRechargeView = true
//            }

        case 6: // Referral Bobus(registrationActivity)
//            if UserDataManager.shared.isUserLoggedIn() == false {
//                UserDataManager.shared.presentLoginScreen = true
//            } else {
                isNavigateToRegistrationView = true
//            }
        case 7: // rainOfRedActivity
            isNavigateToRedEnvelop = true

        case 8: // inviteFriends
//            if UserDataManager.shared.isUserLoggedIn() == false {
//                UserDataManager.shared.presentLoginScreen = true
//            } else {
                isNavigateToReferralBonusView = true
//            }
        case 10: // Rechare Join Info
            isNavigateRechargeJoin = true    
        case 11, 12: // New member FD & Daily First Deposit
            isNavigateNewMemberFD = true
        case 13:
            isNavigateVenueDialyDeposit = true
        default:
            print("Please manage navigation")
            // after add new case for Activity here also one more in homeview
        }
    }
}

struct EventView_Previews: PreviewProvider {
    static var previews: some View {
        EventView()
    }
}

struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
        
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
