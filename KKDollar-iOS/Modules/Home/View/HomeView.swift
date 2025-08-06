//
//  HomeView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 7/8/23.
//

import SwiftUI
import BottomSheet
// swiftlint:disable type_body_length
struct HomeView: View {
    @EnvironmentObject var tgTableListVm: TGTableListViewModel
    @EnvironmentObject var mainViewModel: MainViewModel
    @EnvironmentObject var homeViewModel: HomeViewModel
    @StateObject var memberViewModel = MemberViewModel()
    @EnvironmentObject var activityViewModel: ActivityViewModel
    @EnvironmentObject var gameListVM: GameListViewModel
    @EnvironmentObject var userDataManager: UserDataManager
    @EnvironmentObject var alertManager: GlobalAlertManager
    @StateObject var activityVm = ActivityViewModel()
    @StateObject var gameroomVM = GameRoomViewModel(repository: TGDataRepository.shared)
    @State var balanceAmount: Double = 0.0
    @Binding var alertNoticeData: [AlertNoticeData]
    @Binding var isShowAlertNotice: Bool
    @Binding var isShowServicePopup: Bool
    @State var isShowSetting: Bool = false
    @State private var selectedLanguage = Configuration.getSelectedLanguage(code: Configuration.userLanguage())
    @State var isBalanceLoad: Bool = false
    @State var openRedEnvelopView: Bool = false
    @State var degreesRotating = 0.0
    @State var dragOffset: CGFloat = 0
    @State var indexGameViewTab: Int = 0
    @State var indexSelected: Int = 0
    @State var subCategoryIndex: Int = 0
    @SceneStorage("isRedDotVIP") var isRedDotVIP: Bool = false
    @AppStorage("isShowBalance") var isShowBalance: Bool = true
    @State var timer: Timer?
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
    @State var isSearching: Bool = false
    @State var isShowSearchBar: Bool = false
    @State var openPriceCenter: Bool = false
    @State var activityId: Int = 0
    @State var mainTitle: String = ""
    @State var searchText: String = ""
    @State var gameVenueCode: String = ""
    @State var gameVenueId: Int = 0
    @State var integration: Int = 0
    @State var gotoTop: Bool = false
    @AppStorage("exitBaccarat") var exitBaccarat: Bool = false
    @AppStorage("isAuthScreen") var isAuthScreen: Bool = false
    @State private var isShowGoTo = false
    @State private var isBottomViewAppear = false
    @State var triggerTabSelectionApiCall: Bool = false
    @State var openTgSwitchView: Bool = false
    @State var isSelect: Bool = false
    @State var isTGSectionSelected: Int = 0
    @State var contentOffset: CGPoint?
    @State var selectedMode: SwitchViewMode = UserPreference.shared.loadViewMode()
    @State var secondCurrency: String = ""
    @State var isLiveMode: Bool = false
    @StateObject private var socketTableViewModel = SocketTableDataObserver()
    @State var pendingSwitchType: SwitchViewMode?
    @State private var isViewVisible = false
    @State var isBigRoadMode = true
    @State var originalOffsetOfFirstSection: CGFloat?
    @State var hasAnimatedSelection = false
    @State var openGameRoom = false
    @AppStorage("isDarkMode") private var isDarkMode = false
    var body: some View {
        ZStack(alignment: .top) {
            Color.commonBg.ignoresSafeArea()
            ZStack(alignment: .bottomTrailing) {
                Image(.newHomeBackground)
                    .resizable()
                VStack(spacing: 0) {
                    homeToolBarView
                    Spacer(minLength: 0)
                    if mainViewModel.isHomeLoading {
                        HomeShimmer()
                    } else {
                        ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            GeometryReader { geo in
                                Color.clear
                                    .onChange(of: geo.frame(in: .global).minY) { scrollOffset in
                                        pagination(offset: scrollOffset)
                                        contentOffset = nil // reset it to make action scroll to offset work
                                    }
                            }
                            .frame(height: 0)
                            LazyVStack(spacing: 7, pinnedViews: [.sectionHeaders]) {
                                BannerView(banners: homeViewModel.banners) { banner in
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
                                .onAppear {
                                    isShowGoTo = false
                                }
                                .onDisappear {
                                    isShowGoTo = true
                                }
                                AnnoucementView(annouceumentList: $homeViewModel.announcement) { data in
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
                                .onAppear {
                                    loadAnnouncement()
                                }
                                Section {
                                    homeCardView
                                    HomeFooterView(rechargesImages: homeViewModel.rechargesImages,
                                                   gamePlatformsImages: homeViewModel.gamePlatformsImages,
                                                   contactsInfoImages: homeViewModel.contactsInfoImages)
                                    .onAppear {
                                        isBottomViewAppear = true
                                    }.onDisappear {
                                        isBottomViewAppear = false
                                    }
                                } header: {
                                    homeCategoryView
                                        .id("Category")
                                }
                            }
                            .scrollToOffset(contentOffset: $contentOffset)
                        }
                        .introspect(.scrollView, on: .iOS(.v16, .v17, .v18)) { scrollView in
                            // Disable scrolling if content size is smaller than the container size
                            if gameListVM.isBaccaratLoading || gameListVM.isLobbyLoading {
                                scrollView.isScrollEnabled = false
                            } else {
                                scrollView.isScrollEnabled = true
                            }
                        }
                        .coordinateSpace(name: "scroll")
                        .onPreferenceChange(SectionOffsetKey.self) { offsets in
                            updateSelectedCategory(offsets: offsets)
                        }
                        .onChange(of: indexGameViewTab) { _ in
                            withAnimation {
                                if isShowGoTo {
                                    proxy.scrollTo("Category", anchor: .top)
                                }
                            }
                        }
                        .onChange(of: subCategoryIndex) { _ in
                            withAnimation {
                                if isShowGoTo {
                                    proxy.scrollTo("Category", anchor: .top)
                                }
                            }
                        }
                        .transition(.opacity)
                        .refreshable {
                            onRefreshApiCall()
                        }
                    }
                        authButtonPabelView
                    }
                }
                VStack(spacing: 16) {
                    CircleButton(action: {
                        contentOffset = .zero
                    }, isShow: isShowGoTo) // scrollOffset < -200
                    if let arrActivity = mainViewModel.arrOnGoingActivity {
                        if let matchingActivity = arrActivity.first(where: { $0.activityType == 4 }) {
                            Button {
                                self.activityId = matchingActivity.activityId ?? 0
                                self.isNavigateSpinningWheel = true
                          
                            } label: {
                                Image(.spinningWheelIc)
                                    .resizable()
                                    .frame(width: 50, height: 50)
                                    .rotationEffect(.degrees(degreesRotating))
                                    .onAppear {
                                        withAnimation(.linear(duration: 1)
                                            .speed(0.5).repeatForever(autoreverses: false)) {
                                                degreesRotating = 360.0
                                            }
                                    }
                            }
                        }
                    }
                }
                .padding(.trailing, 16)
                .padding(.bottom, UserDataManager.shared.isUserLoggedIn() == false ? 66 : 16)
                if gameListVM.isLoading {
                    GIFView(fileName: "loading")
                }
            }
        }
        
        .titleNav(title: "", isSubView: false)
        .onAppear {
            TGWSProtoBufClient.shared.resetReconnectAttempts()
            if Configuration.openDepostiView { // use for some activity that need to navigate to deposit screen
                mainViewModel.selectedTab = 2
            }
            isViewVisible = true // For update socket data only in this view
            indexGameViewTab = Configuration.selectedHomeViewLastGameIndex // last selected game view Tab
            if !mainViewModel.isMainLoading && mainViewModel.isMainFetched {
                callApisAfterLoginUser()
            }
        }
        .onDisappear {
            isViewVisible = false // For update socket data only in this view
            mainViewModel.isActivityDetailApiCalled = false
        }
        .fullScreenCover(isPresented: $mainViewModel.showWebView) {
            WebViewVcWrapper(titleGame: homeViewModel.titleGame,
                             urlString: gameListVM.gameLink ?? "",
                             isLandscape: mainViewModel.allowedLandscape, 
                             isWmGame: Configuration.isWmGame,
                             gameContentType: gameListVM.gameLinkContentType) {
                mainViewModel.showWebView = false
            }
            .onAppear {
                isAuthScreen = true
            }
            .onDisappear {
                DispatchQueue.main.async {
                    callApisAfterLoginUser()
                    isAuthScreen = false
                }
            }
            .edgesIgnoringSafeArea(.all)
        }
        .onChange(of: selectedMode) { _ in
            if indexGameViewTab == 0 {
                dragOffset = calculateBaccaratHeight(tgTableListVm.filteredTables)
            } else {
                dragOffset = calculateBaccaratHeight(tgTableListVm.filteredTables)
            }
        }
        .onReceive(tgTableListVm.$filteredTables) { tables in
            dragOffset = calculateBaccaratHeight(tables)
        }
        
        .bottomSheet(isPresented: $openTgSwitchView, cornerRadius: 25, showNavigationBar: false) {
            TGSwitchView(
                openSwithcView: $openTgSwitchView,
                selectedMode: $selectedMode,
                onSelect: { mode in
                    if selectedMode != mode {
                        selectedMode = mode
                        UserPreference.shared.saveViewMode(mode)
                        isLiveMode = (mode == .live)
                    }                    
                    openTgSwitchView = false
                }
            )
        }
        .background {
            ZStack {
                NavigationLink("", destination: SubGameListingView(isRedEnvelopActive: mainViewModel.isRedEnvelopActive,
                                                                   selectedGame: homeViewModel.selectedGame),
                               isActive: $mainViewModel.showGameList)
                .hidden()

                NavigationLink("", destination: RegistartionBounsView(activityId: activityId, title: mainTitle),
                               isActive: $isNavigateToRegistrationView)
                    .hidden()

                NavigationLink("", destination: RechargeBonusActivityView(activityId: activityId, title: mainTitle),
                               isActive: $isNavigateToRechargeView)
                    .hidden()

                NavigationLink("", destination: ReferralBonusView(activityId: activityId, title: mainTitle),
                               isActive: $isNavigateToReferralBonusView)
                    .hidden()

                NavigationLink("", destination: TurnoverActivityView(title: mainTitle, activityId: activityId),
                               isActive: $isNavigateTurnoverActivity)
                    .hidden()

                NavigationLink("", destination: TournamentMainView(activityId: activityId)
                                .environmentObject(userDataManager)
                                .environmentObject(alertManager),
                               isActive: $isNavigateToTournamentMainView)
                    .hidden()

                NavigationLink("", destination: LuckyWheelView(activityId: activityId)
                                .environmentObject(alertManager),
                               isActive: $isNavigateSpinningWheel)
                    .hidden()

                NavigationLink("", destination: RedEnvelopActivityView(activityId: activityId, title: mainTitle),
                               isActive: $isNavigateToRedEnvelop)
                    .hidden()

                NavigationLink("", destination: FirstDepositActivityView(activityId: activityId),
                               isActive: $isNavigateToFirstDepositActivity)
                    .hidden()

                NavigationLink("", destination: RechargeJoinActivityView(activityId: activityId),
                               isActive: $isNavigateRechargeJoin)
                    .hidden()

                NavigationLink("", destination: NewMemberFDActivityView(activityId: activityId),
                               isActive: $isNavigateNewMemberFD).environmentObject(activityVm).environmentObject(alertManager)
                    .hidden()

                NavigationLink("", destination: VenueDailyDepositActivityView(activityId: activityId)
                                .environmentObject(alertManager),
                               isActive: $isNavigateVenueDialyDeposit)
                    .hidden()
                if let selectedTable = gameroomVM.selectedtable {
                    NavigationLink(
                        "",
                        destination: GameRoomMainView(
                            gameRoomVM: gameroomVM,
                            selectedTable: selectedTable
//                            casinoDataModel: $homeViewModel.gameRoom
                        ).environmentObject(tgTableListVm),
                        isActive: $openGameRoom
                    )
                    .hidden()
                }
            }
        }
    }
    func updateSelectedCategory(offsets: [String: CGFloat]) {
       let firstID = "\(tgTableListVm.filteredTables.first?.gameId ?? 1)"
        let secondID = "\(tgTableListVm.filteredTables.last?.gameId ?? 1)"
        
        if originalOffsetOfFirstSection == nil, let firstOffset = offsets[firstID] {
            originalOffsetOfFirstSection = firstOffset
        }
        guard let targetOffset = originalOffsetOfFirstSection else { return }
        if let secondOffset = offsets[secondID], secondOffset <= targetOffset {
            if isTGSectionSelected != 1,  // Prevent redundant animation
               let index = tgTableListVm.filteredTables.firstIndex(where: { "\($0.gameId)" == secondID }) {
                withAnimation {
                    isTGSectionSelected = index
                }
            }
        }
        
        if let secondOffset = offsets[secondID], let firstOffset = originalOffsetOfFirstSection, secondOffset >= firstOffset {
            if isTGSectionSelected != 0,  // Prevent redundant animation
               let index = tgTableListVm.filteredTables.firstIndex(where: { "\($0.gameId)" == firstID }) {
                withAnimation {
                    isTGSectionSelected = index
                }
            }
        }
    }

    func loadAnnouncement() {
        DispatchQueue.main.asyncAfter(deadline: .now()+0.5) {
            // delay 0.5s due to TG UI loaded
            if homeViewModel.firstAnnouncement == false &&
                Configuration.isAutoLogout == false && // for prevent when login screen appear
                mainViewModel.isMainFetched == true && mainViewModel.isHomeLoading == false { // for prevent when maintenent screen appear
                if let data = homeViewModel.announcement, !data.isEmpty {
                    alertManager.anncounement = data[0]
                    alertManager.showAlert(
                        type: .none,
                        title: mobileSystemAnnouncement.localizable,
                        haveCrossBtn: true,
                        confirmButtonTitle: "",
                        cancelButtonTitle: "",
                        onCancel: {
                            alertManager.anncounement = nil
                            homeViewModel.firstAnnouncement = true
                        }
                    )
                }
            }
        }
    }
}

// Custom preference key to track offsets
struct SectionOffsetKey: PreferenceKey {
    static var defaultValue: [String: CGFloat] = [:]
   
   static func reduce(value: inout [String: CGFloat], nextValue: () -> [String: CGFloat]) {
       value.merge(nextValue(), uniquingKeysWith: { $1 })
   }
}
// swiftlint:enable type_body_length
extension HomeView {
    func onRefreshApiCall() {
        print("onRefreshApiCall")
        mainViewModel.isHomeLoading = true
        let group = DispatchGroup()
        group.enter()
        gameListVM.getGamePlaformList {
            tgTableListVm.refreshTableList()
            group.leave()
        }
        if userDataManager.isUserLoggedIn() == true {
            group.enter()
//            memberViewModel.getTGUserMoney(currency: "")
            memberViewModel.getUserMoneyData { _ in
                memberViewModel.balanceAmount = 0
                memberViewModel.balanceAmount = Double(userDataManager.getUserMoney()?.money ?? "") ?? 0
                increaseNumber(to: Double(userDataManager.getUserMoney()?.money ?? "") ?? 0)
                group.leave()
            }
            if Configuration.isTelegramRechargeActive {
                group.enter()
                homeViewModel.getTelegramList {
                    group.leave()
                }
            }
            
        }
        group.enter()
        homeViewModel.getBanner {
            group.leave()
        }
        group.enter()
        homeViewModel.getAnnouncement {
            group.leave()
        }
        
        group.enter()
        homeViewModel.getHomeBottomImages {
            group.leave()
        }
        
        group.notify(queue: .main) {
            mainViewModel.isHomeLoading = false
        }
    }
    func callApisForGetLatestData() {
        homeViewModel.getAlertNotice { isSuccess in
            if isSuccess {
                alertNoticeData = homeViewModel.alertNoticeData
                DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
                    if UserDataManager.shared.isUserLoggedIn() {
                        isShowAlertNotice = UserPreference.shared.isShowNoticeAlert(list: alertNoticeData)
                    }
                })
            }
        }
    }
    
    func increaseNumber(to amount: Double) {
        let incrementAmount = amount - Configuration.userBalance
        let incrementSteps = 20
        var currentStep = 0
        Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { timer in
            if currentStep >= incrementSteps {
                timer.invalidate() // Stop the timer once the animation is complete
            } else {
                Configuration.userBalance += incrementAmount / Double(incrementSteps)
                currentStep += 1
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
            if UserDataManager.shared.isUserLoggedIn() == false {
                UserDataManager.shared.presentLoginScreen = true
            } else {
                isNavigateToRechargeView = true
            }
            
        case 6: // Referral Bobus(registrationActivity)
            if UserDataManager.shared.isUserLoggedIn() == false {
                UserDataManager.shared.presentLoginScreen = true
            } else {
                isNavigateToRegistrationView = true
            }
        case 7: // rainOfRedActivity
            isNavigateToRedEnvelop = true
            
        case 8: // inviteFriends
            if UserDataManager.shared.isUserLoggedIn() == false {
                UserDataManager.shared.presentLoginScreen = true
            } else {
                isNavigateToReferralBonusView = true
            }
        case 10: // Rechare Join Info
            isNavigateRechargeJoin = true
        case 11, 12: // New member FD & Daily First Deposit
            isNavigateNewMemberFD = true
        case 13:
            isNavigateVenueDialyDeposit = true
        default:
            print("Please manage navigation")
        }
    }
    
    func pagination(offset: CGFloat) {
        if !gameListVM.gamePlaform.isEmpty {
            let gamePlatform = gameListVM.gamePlaform
            if gamePlatform.count == 1 && indexSelected > 0 {
                // Return because while pull to refresh get crash because of data
                return
            }
            if gamePlatform[indexSelected].gameCategoriesId == 5 || gamePlatform[indexSelected].gameCategoriesId == 3 {
                if gameListVM.pageNum*Constants.pageSize < gameListVM.subGameCount {
                    if !gameListVM.subGameList.isEmpty {
                        if -offset+700 > dragOffset && !gameListVM.isPaginating {
                            gameListVM.isPaginating = true
                            gameListVM.pageNum += 1
                            DispatchQueue.main.async {
                                gameListVM.getSubGameList(
                                    gameVenueCode: gameListVM.gamePlaform[indexSelected].items[subCategoryIndex].gameVenueCode,
                                    gameVenueId: gameListVM.gamePlaform[indexSelected].items[subCategoryIndex].gameVenueID ?? 0,
                                    gameName: searchText,
                                    pageNum: gameListVM.pageNum
                                ) {
                                    dragOffset = calculateHeight(count: gameListVM.subGameList.count, isSubgame: true) + 30
                                    gameListVM.isPaginating = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    func recoverWalletBalance(gameVenueCode: String, showMessage: Bool = false) {
        if UserDataManager.shared.isUserLoggedIn() == false {
            return
        }
        memberViewModel.isMoneyLoading = true
        memberViewModel.isTGMoneyLoading = true
        memberViewModel.getSingleRecoverWallet(gameVenueCode: gameVenueCode) { data in
            if data?.code == 0 {
                if showMessage {
                    Toast.showPositiveMessage(message: data?.message ?? "")
                }
                let currency = indexGameViewTab == 0 ? "" : tgTableListVm.currency
//                memberViewModel.getTGUserMoney(currency: currency)
                tgTableListVm.getUserBalance(currency: currency)
                memberViewModel.getUserMoneyData { data in
                    if data != nil {
                        mainViewModel.showWebView = false
                        memberViewModel.isMoneyLoading = false
                        if let chipMoneyStr = Float(data?.washCode ?? "0.00") {
                            mainViewModel.isRedDotRolling = chipMoneyStr > 0  ? true : false
                        }
                    } else {
                        mainViewModel.showWebView = false
                    }
                }
            } else {
                if showMessage {
                    Toast.showNegativeMessage(message: data?.message ?? "")
                }
            }
        }
    }
    func callApisAfterLoginUser() {
        if UserDataManager.shared.isUserLoggedIn() == false {
            return
        }
        userDataManager.presentRegisterScreen = false
        userDataManager.presentLoginScreen = false
        
        memberViewModel.getUserData {
            
        }
        // Call API for single Recover balance(TG game)
        if let walletName = UserPreference.shared.getLastWalletSelectedName() {
            if walletName == "TG" {
//                let currency = indexGameViewTab == 0 ? "" : (gameListVM.gamePlaform[indexSelected].currency ?? "")
//                memberViewModel.getTGUserMoney(currency: currency)
                memberViewModel.getUserMoneyData { data in
                    if let chipMoneyStr = Float(data?.washCode ?? "0.00") {
                        if chipMoneyStr > 0 {
                            mainViewModel.isRedDotRolling = true
                        } else {
                            mainViewModel.isRedDotRolling = false
                        }
                    }
                }
            } else {
                recoverWalletBalance(gameVenueCode: walletName)
            }
        } else if let gameVenueCode = homeViewModel.selectedGame?.gameVenueCode, gameVenueCode.count > 0 {
            recoverWalletBalance(gameVenueCode: gameVenueCode)
        } else if homeViewModel.selectedGame == nil {
//            let currency = indexGameViewTab == 0 ? "" : (gameListVM.gamePlaform[indexSelected].currency ?? "")
//            memberViewModel.getTGUserMoney(currency: currency)
            memberViewModel.getUserMoneyData { data in
                if let chipMoneyStr = Float(data?.washCode ?? "0.00") {
                    if chipMoneyStr > 0 {
                        mainViewModel.isRedDotRolling = true
                    } else {
                        mainViewModel.isRedDotRolling = false
                    }
                }
            }
        }
    }
}
