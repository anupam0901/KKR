//
//  HomeCategoryView.swift
//  KKDollar-iOS
//
//  Created by Brilliant Dev on 23/7/24.
//

import SwiftUI
import UniformTypeIdentifiers
extension HomeView {
    @ViewBuilder
    var homeCategoryView: some View {
        Group {
            if !gameListVM.gamePlaform.isEmpty {
                VStack {
                    HStack(alignment: .bottom, spacing: 0) {
                        // MARK: TG Category index is 0
                        CategoryItemCard(
                            imageUrl: "tgNewLogo",
                            name: mobileTg.localizable,
                            isSelected: indexGameViewTab == 0) {
                                indexGameViewTab = 0
                            }
                        let gamePlatform = gameListVM.gamePlaform
                        ScrollViewReader { proxy in
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(alignment: .bottom, spacing: 0) {
                                    // MARK: Game Platform Category List
                                    ForEach(Array(gamePlatform.enumerated()), id: \.element) { index, game in
                                        if index < gameListVM.queryMerchantGame.count {
                                            CategoryItemCard(
                                                imageUrl: game.icon?.addingPercentEncoding() ?? "",
                                                name: game.name?.localizable ?? "",
                                                isSelected: indexSelected == index && indexGameViewTab != 0
                                            ) {
                                                if indexGameViewTab != index+1 {
                                                    indexGameViewTab = index+1
                                                    Configuration.selectedHomeViewLastGameIndex = indexGameViewTab
                                                }
                                            }
                                        } else {
                                            CategoryItemCard(
                                                imageUrl: game.icon?.addingPercentEncoding() ?? "",
                                                name: game.name?.localizable ?? "",
                                                isSelected: indexSelected == index && indexGameViewTab != 0
                                            ) {
                                                indexGameViewTab = index+1
                                                Configuration.selectedHomeViewLastGameIndex = indexGameViewTab
                                            }
                                            .onDrag {
                                                homeViewModel.draggedPlatform = game
                                                return NSItemProvider(object: NSString(string: game.name ?? ""))
                                            }
                                            .onDrop(of: [UTType.text],
                                                    delegate: DropViewDelegate(
                                                        platform: game,
                                                        selectedIndex: $indexSelected,
                                                        platforms: $gameListVM.gamePlaform,
                                                        draggedPlatform: $homeViewModel.draggedPlatform
                                                    ))
                                        }
                                    }
                                }
                            }
                            .onChange(of: indexGameViewTab) { index in
                                indexSelected = index == 0 ? 0 : index-1
                                Configuration.selectedHomeViewLastGameIndex = index // Manage for view lavel
                              
                                triggerTabSelectionApiCall = true
                                isTGSectionSelected = 0
                                contentOffset = nil // reset it to make action scroll to offset work
                                if index == 0 {
                                    tgTableListVm.selectLobby("TG", currency: "USD")
                                    tgTableListVm.currency = "USD"
                                } else if let name = gameListVM.gamePlaform[indexSelected].name, let cur = gameListVM.gamePlaform[indexSelected].currency {
                                    tgTableListVm.selectLobby(name, currency: cur)
                                    tgTableListVm.currency = cur
                                }
                                subCategoryIndex = 0
                                searchText = ""
                                if index > 0 && (!gameListVM.gamePlaform.isEmpty && gameListVM.gamePlaform[indexSelected].currency == nil) {
                                    if gameListVM.gamePlaform[indexSelected].gameCategoriesId == 5 || gameListVM.gamePlaform[indexSelected].gameCategoriesId == 3 {
                                        gameListVM.isSubgameLoading = true
                                        gameListVM.subGameList = []
                                        gameListVM.subGameCount = 0
                                        gameListVM.pageNum = 1
                                        gameVenueCode = gameListVM.gamePlaform[indexSelected].items[0].gameVenueCode
                                        gameVenueId = gameListVM.gamePlaform[indexSelected].items[0].gameVenueID ?? 0
                                        if !gameListVM.gamePlaform[indexSelected].items.isEmpty {
                                            gameListVM.getSubGameList(
                                                gameVenueCode: gameListVM.gamePlaform[indexSelected].items[0].gameVenueCode,
                                                gameVenueId: gameListVM.gamePlaform[indexSelected].items[0].gameVenueID ?? 0,
                                                pageNum: 1
                                            ) {
                                                dragOffset = calculateHeight(count: gameListVM.subGameList.count, isSubgame: true) + 30
                                                gameListVM.isSubgameLoading = false
                                            }
                                        }
                                    } else {
                                        dragOffset = calculateHeight(count: gameListVM.gamePlaform[indexSelected].items.count)
                                    }
                                    
                                    withAnimation {
                                        proxy.scrollTo(gameListVM.gamePlaform[indexSelected], anchor: .center)
                                    }
                                }
                            }
                        }
                    }
                    .background(Color.categoryBg
                    .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2))
                    
                    // MARK: SUB Category list
                    if !gameListVM.gamePlaform.isEmpty && indexGameViewTab > 1 {
                        let gamePlatform = gameListVM.gamePlaform
                        if gamePlatform[indexSelected].gameCategoriesId == 5 || gamePlatform[indexSelected].gameCategoriesId == 3 {
                            let items = gamePlatform[indexSelected].items
                            if !items.isEmpty {
                                HStack(spacing: 5) {
                                    Button(action: {
                                        isShowSearchBar = !isShowSearchBar
                                        if !searchText.isEmpty {
                                            reloadSubGamesAfterSearchBarHide()
                                        }
                                    }, label: {
                                        Image(.searchIcon)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 22, height: 22)
                                            .padding(3)
                                            .background(
                                                Circle()
                                                    .fill(.white)
                                                    .frame(width: 31, height: 31)
                                                    .shadow(color: Color.black.opacity(0.3), radius: 3, x: 2, y: 4)
                                            )
                                    }).padding(.trailing, 8)
                                    
                                    ScrollViewReader { proxy in
                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack {
                                                ForEach(items.indices, id: \.self) { index in
                                                    Text(items[index].platformName)
                                                        .font(.system(size: 12, weight: .bold))
                                                        .foregroundColor(subCategoryIndex == index ? Color.white : Color.main)
                                                        .frame(height: 35)
                                                        .padding(.horizontal, 20)
                                                        .background(
                                                            RoundedRectangle(cornerRadius: 10)
                                                                .inset(by: 0.5)
                                                                .stroke(Color.main, lineWidth: 2)
                                                        )
                                                        .background(subCategoryIndex == index ? Color.main : Color.subCategoryBg)
                                                        .cornerRadius(10)
                                                        .onTapGesture {
                                                            subCategoryIndex = index
                                                            withAnimation {
                                                                proxy.scrollTo(index, anchor: .center)
                                                            }
                                                            gameListVM.isSubgameLoading = true
                                                            gameListVM.subGameList = []
                                                            gameListVM.subGameCount = 0
                                                            gameListVM.pageNum = 1
                                                            gameVenueCode = items[index].gameVenueCode
                                                            searchText = ""
                                                            gameVenueId = items[index].gameVenueID ?? 0
                                                            gameListVM.getSubGameList(
                                                                gameVenueCode: items[index].gameVenueCode,
                                                                gameVenueId: items[index].gameVenueID ?? 0,
                                                                pageNum: 1
                                                            ) {
                                                                dragOffset = calculateHeight(count: gameListVM.subGameList.count, isSubgame: true) + 30
                                                                gameListVM.isSubgameLoading = false
                                                            }
                                                            
                                                        }
                                                }
                                            }
                                        }
                                    }
                                    .background(Color.categoryBg)
                                    
                                }
                                .padding(.horizontal, 16)
                                .padding(.bottom, isShowSearchBar ? 3 : 8)
                                
                                if isShowSearchBar {
                                    HStack(spacing: Dimens.gaps) {
                                        Image(.searchIcon)
                                            .resizable()
                                            .frame(width: 24, height: 24)
                                        TextField("", text: $searchText)
                                            .textInputAutocapitalization(.sentences)
                                            .keyboardType(.asciiCapable)
                                            .placeholder(when: searchText.isEmpty) {
                                                CustomText("\(mobileSearch.localizable)...".localizable, textColor: .placeHolderText, font: .interRegular(size: 16))
                                            }
                                            .autocorrectionDisabled()
                                            .onChange(of: searchText) { _ in
                                                
                                                isSearching = true
                                                gameListVM.subGameList = []
                                                gameListVM.subGameCount = 0
                                                gameListVM.pageNum = 1
                                                gameListVM.getSubGameList(
                                                    gameVenueCode: gameVenueCode,
                                                    gameVenueId: gameVenueId,
                                                    gameName: searchText,
                                                    pageNum: 1
                                                ) {
                                                    withAnimation {
                                                        isSearching = false
                                                        if gameListVM.subGameCount == 0 {
                                                            dragOffset = 220
                                                        } else {
                                                            dragOffset = calculateHeight(count: gameListVM.subGameList.count, isSubgame: true) + 30
                                                        }
                                                    }
                                                }
                                            }
                                        Button {
                                            reloadSubGamesAfterSearchBarHide()
                                        } label: {
                                            Image(.closeIcon)
                                                .resizable()
                                                .frame(width: 24, height: 24)
                                        }
                                        
                                    }
                                    .frame(height: 45)
                                    .padding(.horizontal, Dimens.largePadding)
                                    .background(Color.searchTFBg)
                                    .cornerRadius(Dimens.cornerRadius)
                                    .padding(.horizontal, Dimens.largePadding)
                                    .padding(.bottom, 8)
                                    .shadow(color: .shadow.opacity(0.2), radius: 2)
                                }
                            }
                        }
                    }
                    
                    // MARK: TG Section
                    if !tgTableListVm.isBaccaratLoading {
                        if gameListVM.gamePlaform[indexSelected].currency != nil || indexGameViewTab == 0 {
                            if UserDataManager.shared.isUserLoggedIn() == true {
                                let minAmount = indexGameViewTab == 0 ? 0.01 : 0.01 * Double(gameListVM.gamePlaform[indexSelected].integrationRate ?? 1)
                                HStack(spacing: 5) {
                                    Spacer()
                                    HStack(spacing: 3) {
                                        CustomText(mobileTg.localizable, textColor: .main, font: .interBold(size: 12))
                                        CustomText(mobileWallet.localizable, textColor: .main)
                                    }
                                    let balance = (tgTableListVm.userBalance?.balance ?? 0) < minAmount
                                        ? 0 : (tgTableListVm.userBalance?.balance ?? 0)

                                    Group {
                                        if tgTableListVm.isLoadUserBalance {
                                            ShimmerView()
                                                .frame(width: 70, height: 15)
                                                .cornerRadius(5)
                                        } else {
                                            CustomText("\(tgTableListVm.userBalance?.symbol ?? "$")", textColor: Color.commonBg, font: .interBold(size: 12))
                                                .frame(width: 18, height: 18)
                                                .background(Color.commonText)
                                                .cornerRadius(10)
                                            CustomText("\(Utilize.formatWalletAmount(balance, isTwoDigit: indexGameViewTab == 0))",
                                                       textColor: .commonText, font: .interBold(size: 12))
                                        }
                                    }
                                    
                                    Button(action: {
                                        recoverWalletBalance(gameVenueCode: "TG", showMessage: true)
                                    }, label: {
                                        HStack(spacing: 5) {
                                            Image(.restoreAllIc)
                                                .resizable()
                                                .frame(width: 18, height: 18)
                                            CustomText(mobileRestore.localizable, textColor: Color.white, font: .interSemiBold(size: 12))
                                        }
                                        .padding(.horizontal, 8)
                                        .frame(height: 26)
                                        .background((tgTableListVm.userBalance?.balance ?? 0) < minAmount ? Color.disableBtn : Color.main)
                                        .cornerRadius(5)
                                    })
                                    .disabled((tgTableListVm.userBalance?.balance ?? 0) < minAmount)
                                }
                                .padding(.horizontal, 16)
                                Divider()
                                    .padding(.horizontal, 16)
                            }
                            HStack {
                                if !tgTableListVm.allTables.isEmpty {
                                    ScrollViewReader { proxy in
                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack {
                                                ForEach(0..<tgTableListVm.filteredTables.count, id: \.self) { section in
                                                    TGTitleChip(
                                                        gameId: "\(tgTableListVm.filteredTables[section].gameId)",
                                                        isSelected: isTGSectionSelected == section)
                                                    .onTapGesture {
                                                        withAnimation {
                                                            isTGSectionSelected = section
                                                            contentOffset = gameListVM.getScrollToOffset(
                                                                isBigRoadMode: selectedMode == .bigRoad,
                                                                isLightRoadMode: selectedMode == .light,
                                                                section: section,
                                                                sectionListArr: tgTableListVm.filteredTables
                                                            )
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                        .background(Color.categoryBg)
                                        .onChange(of: isTGSectionSelected) { _ in
                                            withAnimation {
                                                proxy.scrollTo(isTGSectionSelected, anchor: .center)
                                            }
                                        }
                                    }
                                    Spacer()
                                    Button {
                                        openTgSwitchView = true
                                    } label: {
                                        HStack {
                                            CustomText("Switch View".localizable, textColor: .commonText, font: .interRegular(size: 12))
                                            Image("switchViewIcon")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 30, height: 30)
                                        }
                                    }
                                }
                            }.padding(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                                .overlay {
                                    if tgTableListVm.socketStatus != .connected {
                                        if tgTableListVm.wsIsAutoConnectLimitReached == false {
                                            Color.black.opacity(0.6)
                                                .padding(.bottom, -8)
                                        } else {
                                            Color.white
                                                .padding(.bottom, -8)
                                        }
                                    }
                                }
                        }
                    }
                }
            }
            
            if gameListVM.gamePlaform.isEmpty && indexGameViewTab != 0 {
                VStack {
                    CustomText(mobileSomethingWentWrong.localizable, font: .interRegular(size: 20))
                    Image(.sthWentWrongImg)
                }
            }
        }
        .background(Color.categoryBg)
    }
    func reloadSubGamesAfterSearchBarHide() {
        if !searchText.isEmpty {
            searchText = ""
            isShowSearchBar = false
            
            isSearching = true
            gameListVM.subGameList = []
            gameListVM.subGameCount = 0
            gameListVM.pageNum = 1
            gameListVM.getSubGameList(
                gameVenueCode: gameVenueCode,
                gameVenueId: gameVenueId,
                gameName: searchText,
                pageNum: 1
            ) {
                withAnimation {
                    isSearching = false
                    dragOffset = calculateHeight(count: gameListVM.subGameList.count, isSubgame: true) + 30
                }
            }
        } else {
            isShowSearchBar = false
        }
    }

    func calculateHeight(count: Int, isSubgame: Bool = false) -> CGFloat {
        let width = (UIScreen.screenWidth-(Dimens.largePadding*2)-10)
        if isSubgame {
            let row = CGFloat(Constants.subgameRowCount)
            let itemSize = (width / row) + 20
            let numberOfRows = ceil(CGFloat(count) / row)

            return (numberOfRows * itemSize) + ((numberOfRows - 1) * 10)
        } else {
            if count%2 == 0 {
                return (CGFloat((count / 2)) *  width/2) + (CGFloat((count / 2) - 1) * 10)
            } else {
                return (floor(CGFloat(count / 2) * width/2)) + (floor(CGFloat(count / 2) * 10)) + width
            }
        }
    }
    // Store this in your ViewModel or @State somewhere
    func calculateBaccaratHeight(_ sectionListArr: [PBGameTableListWrapper]) -> CGFloat {
        guard !sectionListArr.isEmpty else {
            if tgTableListVm.isBaccaratLoading || tgTableListVm.socketStatus != .connected {
                return (((UIScreen.screenWidth-42)/2) * 2) + 80 // Height for socket reconnecting UI
            } else {
                return 300 // Height for No data view
            }
        }
        var totalHeight: CGFloat = 0
        let screenWidth = UIScreen.screenWidth
        let isLightCard: Bool =  selectedMode == .light
        let cardItemHeight: CGFloat = isLightCard  ? (screenWidth - 22) / 2 : (screenWidth - 42) / 2
        // UIScreen.screenWidth-(Dimens.largePadding*2) - 10
        let spacing: CGFloat = 10
        for (index, item) in sectionListArr.enumerated() {
            let itemCount = sectionListArr[index].tableWrappers.count
            let rows: CGFloat = selectedMode == .bigRoad
                ? CGFloat(itemCount)  // One card per row
                : ceil(CGFloat(itemCount) / 2)  // Two cards per row

            let sectionHeight = rows * (cardItemHeight + spacing)
            if index > 0 {
                totalHeight += 50 // Section header height
            }
            totalHeight += sectionHeight
        }
        return totalHeight
    }
}

struct CategoryItemCard: View {
    var imageUrl: String
    var name: String
    var isSelected: Bool
    var onTap: () -> Void
    
    @State private var scale = 1.0
    var body: some View {
        VStack(spacing: 3) {
            Group {
                if imageUrl.contains("/") {
                    CustomImageView(imageUrl: imageUrl, placeHolder: .placeHolder, imageSize: CGSize(width: 1, height: 1))
                } else {
                    Image(imageUrl)
                        .resizable()
                }
            }
            .frame(width: 34, height: 34, alignment: .center)
            .scaleEffect(scale)
            .animation(.linear(duration: 0.3), value: self.scale)
            
            CustomText(name,
                       textColor: isSelected ? Color.main : Color.commonText,
                       font: .interBold(size: 13),
                       lineLimit: 1)
            .padding(.bottom, 10)
            if isSelected {
                Image(.categoryIndicator)
                    .resizable()
                    .frame(width: 60, height: 3)
            }
        }
        .frame(width: 75, height: 80, alignment: .bottom)
        .onTapGesture {
            withAnimation(.easeOut(duration: 0.3)) {
                self.scale = 1.2
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeIn(duration: 0.3)) {
                    self.scale = 1.0
                }
            }
            
            onTap()
        }
    }
}
