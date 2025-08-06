//
//  HomeCardView.swift
//  KKDollar-iOS
//
//  Created by Brilliant Dev on 23/7/24.
//

import SwiftUI
import UniformTypeIdentifiers

extension HomeView {
    @ViewBuilder
    var homeCardView: some View {
      //  if !gameListVM.gamePlaform.isEmpty {
        Group {
            TabView(selection: $indexGameViewTab) {
                let size = UIScreen.screenWidth-(Dimens.largePadding*2) - 10
                VStack(alignment: .leading, spacing: 10) {
                    if tgTableListVm.isBaccaratLoading {
                        BaccaratShimmerView()
                    } else if !tgTableListVm.filteredTables.isEmpty {
                        ForEach(0..<tgTableListVm.filteredTables.count, id: \.self) { section in
                            VStack(alignment: .leading, spacing: 5) {
                                if section > 0, let game = tgTableListVm.filteredTables[safeIndex: section] {
                                    TGTitleChip(gameId: "\(game.gameId)", isSelected: true)
                                }
                                if tgTableListVm.filteredTables.count > 0, !tgTableListVm.filteredTables[section].tableWrappers.isEmpty {
                                    Section(
                                        header:
                                            Color.clear
                                            .frame(height: 0)
                                            .background(GeometryReader { geo in
                                                if section < tgTableListVm.filteredTables.count {
                                                    let gameID = tgTableListVm.filteredTables[section].gameId
                                                    Color.clear
                                                        .preference(key: SectionOffsetKey.self,
                                                                    value: ["\(gameID)": geo.frame(in: .named("scroll")).minY])
                                                } else {
                                                    Color.clear
                                                }
                                            })
                                    ) { // TG list
                                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.gaps, alignment: .top), count: selectedMode == .bigRoad ? 1 : 2),
                                                  spacing: Dimens.gaps) {
                                            let casinoTables = tgTableListVm.filteredTables[safe: section]?.tableWrappers ?? []
                                            ForEach(casinoTables.indices, id: \.self) { index in
                                                let table = casinoTables[index]
                                                let timerObj = tgTableListVm.timerArray[table.tableNo] ?? TimerObject(value: 0)
                                                BaccaratCard(
                                                    selectedMode: $selectedMode,
                                                    model: tgTableListVm.filteredTables[section].tableWrappers[index],
                                                    size: size,
                                                    timerObject: timerObj,
                                                    isBaccarat: tgTableListVm.filteredTables[section].originalTable.gameID == 101,
                                                    gameName: tgTableListVm.filteredTables[section].originalTable.gameName
                                                ) {
                                                    if !UserDataManager.shared.isUserLoggedIn() {
                                                        if Configuration.authSettings != nil {
                                                            userDataManager.presentLoginScreen = true
                                                        } else {
                                                            Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
                                                        }
                                                    } else {
                                                        openGameRoom = true
                                                        tgTableListVm.didSelectedTable(section: section, index: index)
                                                    }
                                                }
                                            }
                                        }.id(tgTableListVm.reloadKey)
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    } else {
                        VStack(alignment: .center) {
                            Image("no_data1")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 200, height: 200, alignment: .center)
                                .cornerRadius(10)
                                .padding(.top, 50)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    Spacer(minLength: 0)
                }
                .overlay(
                    tgTableListVm.socketStatus != .connected ?
                        Color.black.opacity(0.6)
                            .overlay(
                                SocketDisconnectView()
                                    .environmentObject(tgTableListVm)
                            )
                            .frame(maxWidth: .infinity, maxHeight: .infinity) // <- Ensures VStack expands
                        : nil
                )
                .tag(0)
                
                if !gameListVM.gamePlaform.isEmpty {
                    let gamePlatform = gameListVM.gamePlaform
                    ForEach(Array(gamePlatform.enumerated()), id: \.element) { index, game in
                        Group {
                            if game.currency != nil {
                                VStack(alignment: .leading, spacing: 10) {
                                    // MARK: Coin Lobby
                                    if tgTableListVm.isBaccaratLoading {
                                        BaccaratShimmerView()
                                    } else if !tgTableListVm.filteredTables.isEmpty {
                                        ForEach(0..<tgTableListVm.filteredTables.count, id: \.self) { section in
                                            VStack(alignment: .leading, spacing: 5) {
                                                if section > 0, let game = tgTableListVm.filteredTables[safeIndex: section] {
                                                    TGTitleChip(gameId: "\(game.gameId)", isSelected: true)
                                                }
                                                if !tgTableListVm.filteredTables[section].tableWrappers.isEmpty {
                                                    Section(
                                                        header:
                                                            Color.clear
                                                            .frame(height: 0)
                                                            .background(GeometryReader { geo in
                                                                if section < tgTableListVm.filteredTables.count {
                                                                    let gameID = "\(tgTableListVm.filteredTables[section].gameId)"
                                                                    Color.clear
                                                                        .preference(key: SectionOffsetKey.self,
                                                                                    value: [gameID: geo.frame(in: .named("scroll")).minY])
                                                                } else {
                                                                    Color.clear
                                                                }
                                                            })
                                                    ) { // Coin Lobby
                                                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.gaps, alignment: .top),
                                                                                 count: selectedMode == .bigRoad ? 1 : 2),
                                                                  spacing: Dimens.gaps) {
                                                            let casinoTables = tgTableListVm.filteredTables[safe: section]?.tableWrappers ?? []
                                                            ForEach(casinoTables.indices, id: \.self) { index in
                                                                let table = casinoTables[index]
                                                                let timerObj = tgTableListVm.timerArray[table.tableNo] ?? TimerObject(value: 0)
                                                                BaccaratCard(
                                                                    selectedMode: $selectedMode,
                                                                    model: tgTableListVm.filteredTables[section].tableWrappers[index],
                                                                    size: size, timerObject: timerObj,
                                                                    isBaccarat: tgTableListVm.filteredTables[section].gameId == 101 ? true : false,
                                                                    gameName: tgTableListVm.filteredTables[section].gameName) {
                                                                        if UserDataManager.shared.isUserLoggedIn() == false {
                                                                            if Configuration.authSettings != nil {
                                                                                userDataManager.presentLoginScreen = true
                                                                            } else {
                                                                                Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
                                                                            }
                                                                        } else {
                                                                            tgTableListVm.didSelectedTable(section: section, index: index)
                                                                            openGameRoom = true
                                                                        }
                                                                    }
                                                                //                                                                }
                                                            }
                                                        }.id(tgTableListVm.reloadKey)
                                                    }
                                                }
                                            }
                                            .padding(.horizontal, 16)
                                        }
                                    } else {
                                        VStack(alignment: .center) {
                                            Image("no_data1")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 200, height: 200, alignment: .center)
                                                .cornerRadius(10)
                                                .padding(.top, 50)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .overlay(
                                    tgTableListVm.socketStatus != .connected ?
                                        Color.black.opacity(0.6)
                                            .overlay(
                                                SocketDisconnectView()
                                                    .environmentObject(tgTableListVm)
                                            )
                                            .frame(maxWidth: .infinity, maxHeight: .infinity) // <- Ensures VStack expands 
                                        : nil
                                )
                            } else if game.gameCategoriesId == 5 || game.gameCategoriesId == 3 { // MARK: Sub game list
                                VStack(spacing: 10) {
                                    if gameListVM.isSubgameLoading {
                                        ProgressView()
                                            .progressViewStyle(.circular)
                                    } else {
                                        if isSearching {
                                            ProgressView()
                                                .progressViewStyle(.circular)
                                        } else {
                                            DataView(isEmpty: gameListVM.subGameList.isEmpty, isHomeView: true) {
                                                VStack(spacing: 10) {
                                                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.gaps, alignment: .top),
                                                                             count: Constants.subgameRowCount),
                                                              spacing: Dimens.gaps) {
                                                        ForEach(gameListVM.subGameList) { item in
                                                            Button {
                                                                subgameCardTap(item: item)
                                                            } label: {
                                                                VStack {
                                                                    let url = item.gameIcon ?? ""
                                                                    let width = size/Double(Constants.subgameRowCount)
                                                                    GameCardView(title: item.gameName ?? "", url: url, width: width, height: width+20, isSubgame: true)
                                                                }
                                                            }
                                                        }
                                                    }
                                                    
                                                    if gameListVM.isPaginating {
                                                        HStack(spacing: 15) {
                                                            Spacer()
                                                            ProgressView()
                                                            CustomText("\(mobileLoading.localizable)...", textColor: Color.gray, font: .interRegular(size: 14))
                                                            Spacer()
                                                        }
                                                    } else if gameListVM.pageNum*Constants.pageSize >= gameListVM.subGameCount {
                                                        HStack(spacing: 15) {
                                                            Spacer()
                                                            CustomText(mobileNoMoreData.localizable, textColor: Color.gray, font: .interRegular(size: 14))
                                                            Spacer()
                                                        }
                                                    }
                                                }
                                                .padding(.horizontal, 16)
                                                
                                            }
                                        }
                                    }
                                    Spacer(minLength: 0)
                                }
                            } else {
                                VStack(spacing: 10) {
                                    let items = game.items
                                    if !items.isEmpty {
                                        VStack(spacing: 10) {
                                            if (items.count % 2) == 0 {
                                                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Dimens.gaps, alignment: .top), count: 2),
                                                          spacing: Dimens.gaps) {
                                                    ForEach(items) { item in
                                                        VStack {
                                                            Button {
                                                                handleCardTap(item: item)
                                                            } label: {
                                                                VStack {
                                                                    let url = item.appIconURL ?? ""
                                                                    GameCardView(title: item.platformName, url: url, width: size/2, height: size/2)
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
                                                                        handleCardTap(item: item)
                                                                    } label: {
                                                                        VStack {
                                                                            let url = item.appIconURL ?? ""
                                                                            GameCardView(title: item.platformName, url: url, width: size/2, height: size/2)
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                                
                                                if let lastItem = items.last {
                                                    VStack {
                                                        Button {
                                                            handleCardTap(item: lastItem)
                                                        } label: {
                                                            VStack {
                                                                let url = lastItem.appIconURL ?? ""
                                                                GameCardView(title: lastItem.platformName, url: url, width: size, height: size)
                                                            }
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
                        }
                        .tag(index+1)
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(width: UIScreen.screenWidth, height: 100000, alignment: .top)
        }
        .frame(height: dragOffset, alignment: .top)
        .clipped()
   // }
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
            UserPreference.shared.saveLastWalletSelectedName(name: item.gameVenueCode)
            homeViewModel.titleGame = item.platformName
            homeViewModel.selectedGame = item
            if item.gameMode {
                mainViewModel.showGameList = true
            } else {
                gameListVM.getGameOpenLink(gamePlatformId: item.id ?? 0, gameId: 0, isSubGameLlist: false) {
                    mainViewModel.allowedLandscape = item.allowedLandscape
                    mainViewModel.showWebView = true
                }
            }
        }
    }
    
    func subgameCardTap(item: SubGameModel) {
        if UserDataManager.shared.isUserLoggedIn() == false {
            if Configuration.authSettings != nil {
                userDataManager.presentLoginScreen = true
            } else {
                Toast.showNegativeMessage(message: mobileCurrentlyServiceNotAvailable.localizable)
            }
        } else {
            Configuration.isWmGame = (item.gameVenueCode == "WM")
            homeViewModel.selectedGame = gameListVM.gamePlaform[indexSelected].items[subCategoryIndex]
            homeViewModel.titleGame = item.gameName ?? ""
            UserPreference.shared.saveLastWalletSelectedName(name: homeViewModel.selectedGame?.gameVenueCode)
            gameListVM.getGameOpenLink(
                gamePlatformId: homeViewModel.selectedGame?.id ?? 0,
                gameId: item.id ?? 0,
                isSubGameLlist: true
            ) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    mainViewModel.allowedLandscape = item.allowedLandscape
                    mainViewModel.showWebView = true
                }
            }
        }
    }
}
//
struct BaccaratCard: View {
    @Binding var selectedMode: SwitchViewMode
    @ObservedObject var model: PBTableWrapper
    let size: CGFloat
    let timerObject: TimerObject
    let isBaccarat: Bool
    let gameName: String
    let onTap: () -> Void
    var body: some View {
        switch selectedMode {
        case .live:
//            EmptyView()
            BaccartLiveModeCard(timer: timerObject, isBaccarat: isBaccarat, gameName: gameName, isLiveMode: selectedMode == .live,
                model: model,
                width: selectedMode == .live ? size : size/2,
                height: size/2
            ).onTapGesture {
                onTap()
            }
        case .bigRoad:

//            EmptyView()
            BaccaratBigRoadModeCard(model: model, timerObject: timerObject, cardHeight: (size)/2, isBaccarat: isBaccarat, gameName: gameName)
                .onTapGesture {
                    onTap()
                }

        case .dealerRoad:
//            EmptyView()
            BaccartLiveModeCard(timer: timerObject, isBaccarat: isBaccarat, gameName: gameName, isLiveMode: selectedMode == .live,
                model: model,
                width: selectedMode == .live ? size : size/2,
               height: size/2
            ).onTapGesture {
                onTap()
            }
        case .light:
//            EmptyView()
            BaccaratLightMode(model: model, timerObject: timerObject, cardHeight: (size + 20)/2, isBaccarat: isBaccarat, gameName: gameName)
                .onTapGesture {
                    onTap()
                }

        }
    }
}
