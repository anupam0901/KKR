//
//  SubGameListingView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 28/8/23.
//

import SwiftUI

struct SubGameListingView: View {
    var isRedEnvelopActive: Bool
    var selectedGame: Items?
    var action: () -> Void = {}
    @State var searchText: String = ""
    @State var titleGame: String = ""
    @StateObject var gameListVM = GameListViewModel()
    @StateObject var home = HomeViewModel()
    @State var gameFilter: [SubGameModel] = []
    @State private var isPaginating: Bool = false
    @State private var isLoading: Bool = false
    @State private var isSearching: Bool = false
    @State private var pageNum: Int = 1
    
    @State private var gotoTop: Bool = false
    @State private var scrollOffset: CGFloat = 0
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("isAuthScreen") var isAuthScreen: Bool = false
    @State private var isAlloweLandscape: Bool = false
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea(.keyboard)
            VStack {
                CustomBackButtonHeaderView(title: selectedGame?.platformName ?? "") {
                    presentationMode.wrappedValue.dismiss()
                    action()
                }
                if isLoading {
                    self.firstLoadingShimmer
                } else {
                    self.searchBoxView
                    
                    if isSearching {
                        self.subgameShimmer
                    } else {
                        DataView(isEmpty: gameListVM.subGameList.isEmpty) {
                            ScrollViewReader { proxy in
                                ScrollView(showsIndicators: false) {
                                    VStack(spacing: 0) {
                                        // Use GeometryReader to track scroll offset
                                        GeometryReader { geo in
                                            Color.clear
                                                .onChange(of: geo.frame(in: .global).minY) { offset in
                                                    withAnimation {
                                                        scrollOffset = offset
                                                    }
                                                }
                                        }
                                        .frame(height: 0)
                                        .id(0)
                                        let size = ((UIScreen.screenWidth - (Dimens.largePadding * 2) - Dimens.gaps) / 2)
                                            VStack(spacing: 10) {
                                                let items = gameListVM.subGameList
                                                if !items.isEmpty {
                                                    VStack(spacing: 10) {
                                                        if (items.count % 2) == 0 {
                                                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.gaps, alignment: .top), count: 2),
                                                                      spacing: Dimens.gaps) {
                                                                ForEach(items) { item in
                                                                    VStack {
                                                                        Button {
                                                                            titleGame = item.gameName ?? ""
                                                                            isAlloweLandscape = item.allowedLandscape
                                                                            UserPreference.shared.saveLastWalletSelectedName(name: selectedGame?.gameVenueCode)
                                                                            gameListVM.getGameOpenLink(
                                                                                gamePlatformId: selectedGame?.id ?? 0,
                                                                                gameId: item.id ?? 0,
                                                                                isSubGameLlist: true
                                                                            ) {
                                                                                isAuthScreen = true
                                                                                Configuration.isWmGame = (item.gameVenueCode == "WM")
                                                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                                                    gameListVM.showWebView = true
                                                                                }
                                                                            }
                                                                        } label: {
                                                                            GameCardView(title: item.gameName ?? "",
                                                                                         url: item.gameIcon ?? "",
                                                                                         width: size, height: size * 3 / 5)
                                                                        }
                                                                        .onAppear {
                                                                            if pageNum * Constants.pageSize < gameListVM.subGameCount {
                                                                                if !gameListVM.subGameList.isEmpty {
                                                                                    if item.id == gameListVM.subGameList.last?.id, !isPaginating {
                                                                                        isPaginating = true
                                                                                        pageNum += 1
                                                                                        DispatchQueue.main.async {
                                                                                            gameListVM.getSubGameList(
                                                                                                gameVenueCode: selectedGame?.gameVenueCode ?? "",
                                                                                                gameVenueId: selectedGame?.gameVenueID ?? 0,
                                                                                                pageNum: pageNum
                                                                                            ) {
                                                                                                isPaginating = false
                                                                                                withAnimation {
                                                                                                    proxy.scrollTo(gameListVM.subGameList.last?.id, anchor: .bottom)
                                                                                                }
                                                                                            }
                                                                                        }
                                                                                    }
                                                                                }
                                                                            }
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        } else {
                                                            if items.count > 1 {
                                                                VStack(spacing: 10) {
                                                                    let dropLast = items.dropLast()
                                                                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.gaps, alignment: .top), count: 2),
                                                                              spacing: Dimens.gaps) {
                                                                        ForEach(dropLast) { item in
                                                                            VStack {
                                                                                Button {
                                                                                    titleGame = item.gameName ?? ""
                                                                                    isAlloweLandscape = item.allowedLandscape
                                                                                    UserPreference.shared.saveLastWalletSelectedName(name: selectedGame?.gameVenueCode)
                                                                                    gameListVM.getGameOpenLink(
                                                                                        gamePlatformId: selectedGame?.id ?? 0,
                                                                                        gameId: item.id ?? 0,
                                                                                        isSubGameLlist: true
                                                                                    ) {
                                                                                        isAuthScreen = true
                                                                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                                                            gameListVM.showWebView = true
                                                                                        }
                                                                                    }
                                                                                } label: {
                                                                                    GameCardView(title: item.gameName ?? "",
                                                                                                 url: item.gameIcon ?? "",
                                                                                                 width: size, height: size * 3 / 5)
                                                                                }
                                                                            }
                                                                        }
                                                                    }
                                                                              
                                                                }
                                                            }
                                                            
                                                            if let lastItem = items.last {
                                                                VStack {
                                                                    Button {
                                                                        titleGame = lastItem.gameName ?? ""
                                                                        isAlloweLandscape = lastItem.allowedLandscape
                                                                        UserPreference.shared.saveLastWalletSelectedName(name: selectedGame?.gameVenueCode)
                                                                        gameListVM.getGameOpenLink(
                                                                            gamePlatformId: selectedGame?.id ?? 0,
                                                                            gameId: lastItem.id ?? 0,
                                                                            isSubGameLlist: true
                                                                        ) {
                                                                            isAuthScreen = true
                                                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                                                gameListVM.showWebView = true
                                                                            }
                                                                        }
                                                                    } label: {
                                                                        GameCardView(title: lastItem.gameName ?? "",
                                                                                     url: lastItem.gameIcon ?? "",
                                                                                     width: UIScreen.screenWidth - 32, height: size)
                                                                    }
                                                                }
                                                            }
                                                        }
                                                    }
                                                    .padding(.horizontal, 16)
                                                }
                                                Spacer(minLength: 0)
                                            }
                                    }
                                    
                                    if isPaginating {
                                        HStack(spacing: 15) {
                                            Spacer()
                                            ProgressView()
                                            CustomText("\(mobileLoading.localizable)...", font: .interRegular(size: 14))
                                            Spacer()
                                        }
                                        .padding(Dimens.mediumPadding)
                                    } else if pageNum*Constants.pageSize >= gameListVM.subGameCount {
                                        HStack(spacing: 15) {
                                            Spacer()
                                            CustomText(mobileNoMoreData.localizable, font: .interRegular(size: 14))
                                            Spacer()
                                        }
                                        .padding(Dimens.mediumPadding)
                                    }
                                }
                                .onChange(of: gotoTop) { _ in
                                    print("gotoTop", gotoTop)
                                    withAnimation {
                                        proxy.scrollTo(0, anchor: .top)
                                        gotoTop = false
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Dimens.largePadding)
            .transition(.opacity)
            
            CircleButton(action: {
                gotoTop = true
            }, isShow: scrollOffset < -200)
            
            if gameListVM.isLoading {
                GIFView(fileName: "loading")
            }
        }
        .fullScreenCover(isPresented: $gameListVM.showWebView) {
            WebViewVcWrapper(titleGame: titleGame, urlString: gameListVM.gameLink ?? "", isLandscape: isAlloweLandscape, isWmGame: Configuration.isWmGame,
                             gameContentType: gameListVM.gameLinkContentType) {
                gameListVM.showWebView = false
            }.onDisappear {
                isAuthScreen = false
            }
                .edgesIgnoringSafeArea(.all)
        }
        .onAppear {
            gameListVM.showWebView = false
            CustomLoader.hide()
            isLoading = true
            gameListVM.subGameList = []
            gameListVM.subGameCount = 0
            gameListVM.getSubGameList(gameVenueCode: selectedGame?.gameVenueCode ?? "", gameVenueId: selectedGame?.gameVenueID ?? 0, pageNum: pageNum) {
                withAnimation {
                    isLoading = false
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    @ViewBuilder
    private var firstLoadingShimmer: some View {
        GeometryReader { geometry in
            VStack(spacing: Dimens.gaps) {
                ShimmerView()
                    .frame(height: 45)
                    .padding(.top, Dimens.largePadding)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.gaps, alignment: .top), count: 2), spacing: Dimens.gaps) {
                    ForEach(0..<10, id: \.self) { _ in
                        ShimmerView()
                            .frame(height: ((UIScreen.screenWidth-(Dimens.largePadding*2) - Dimens.gaps)/2)*3/5)
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
        }
    }
    
    @ViewBuilder
    private var subgameShimmer: some View {
        GeometryReader { geometry in
            VStack(spacing: Dimens.gaps) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.gaps, alignment: .top), count: 2), spacing: Dimens.gaps) {
                    ForEach(0..<10, id: \.self) { _ in
                        ShimmerView()
                            .frame(height: ((UIScreen.screenWidth-(Dimens.largePadding*2) - Dimens.gaps)/2)*3/5)
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
        }
    }
    
    @ViewBuilder
    private var searchBoxView: some View {
        HStack(spacing: Dimens.gaps) {
            Image(.searchIc)
                .resizable()
                .frame(width: 24, height: 24)
            TextField("", text: $searchText)
                .placeholder(when: searchText.isEmpty) {
                    CustomText("\(mobileSearch.localizable)...".localizable, textColor: .placeHolderText, font: .interRegular(size: 16))
                }
                .autocapitalization(.none)
                .autocorrectionDisabled()
                .onChange(of: searchText) { _ in
                    isSearching = true
                    gameListVM.subGameList = []
                    gameListVM.subGameCount = 0
                    gameListVM.getSubGameList(gameVenueCode: selectedGame?.gameVenueCode ?? "", gameVenueId: selectedGame?.gameVenueID ?? 0, gameName: searchText, pageNum: pageNum) {
                        withAnimation {
                            isSearching = false
                        }
                    }
                }
        }
        .frame(height: 45)
        .padding(.horizontal, Dimens.largePadding)
        .background(Color.searchTFBg)
        .cornerRadius(Dimens.cornerRadius)
        .padding(.horizontal, Dimens.largePadding)
     
        .padding(.top, 10)
    }
}
