//
//  BetChipsView.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 6/27/25.
//

import SwiftUI

struct AnimatingCoin: Identifiable {
    let id = UUID()
    let chip: CasinoChip
    var currentPosition: CGPoint
    let targetPosition: CGPoint
    var showLabel: Bool = false
    var totalValue: Int = 0
}

// MARK: - Bet‑chip picker
struct BetChipsView: View {
    @ObservedObject var gameRoomVM: GameRoomViewModel
    @Binding var showCoinSetting: Bool
    @Binding var chipPositions: [CasinoChip.ID: CGPoint]
    @State var isSelected: Bool = false
    
    private let totalHeight = UIScreen.main.bounds.height * 0.12
    private var chipsAreaHeight: CGFloat { totalHeight * 0.60 }
    private var chipHeight: CGFloat { chipsAreaHeight * 0.80 }
    private var selectedHeight: CGFloat { chipHeight * 1.10 }
    private var buttonsHeight: CGFloat { totalHeight - chipsAreaHeight }
    var currency: String
    var cancelAction: () -> Void
    var confirmAction: () -> Void
    var repeatAction: () -> Void
    
    var body: some View {
        ZStack {
            Color.betAreaBG.frame(height: totalHeight)
            
            VStack(spacing: 3) {
                HStack(spacing: 0) {
                    Button { showCoinSetting = true } label: {
                        Image("icon_settings_chips_btn")
                            .resizable()
                            .scaledToFill()
                            .frame(width: chipHeight, height: chipHeight)
                    }
                    .padding(.trailing, 6)
                    
                    ScrollViewReader { proxy in
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(alignment: .center, spacing: 16) {
                                ForEach(gameRoomVM.selectedChips, id: \.id) { chip in
                                    let isSelected = gameRoomVM.selectedChip?.id == chip.id
                                    
                                    GeometryReader { geo in
                                        let frame = geo.frame(in: .named("ROOT"))
                                        
                                        if let image = chip.image {
                                            Image(image)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(
                                                    width: isSelected ? selectedHeight : chipHeight,
                                                    height: isSelected ? selectedHeight : chipHeight
                                                )
                                                .clipShape(Circle())
                                                .shadow(
                                                    color: isSelected ? Color.yellow : .clear,
                                                    radius: isSelected ? 3 : 0
                                                )
                                                .onTapGesture {
                                                    guard let tappedIndex = gameRoomVM.selectedChips.firstIndex(of: chip) else { return }
                                                    
                                                    if gameRoomVM.selectedChip?.id != chip.id {
                                                        gameRoomVM.selectedChip = chip
                                                        gameRoomVM.selectedChipIndex = tappedIndex
                                                        
                                                        let selectedKey = "\(currency)_selectedChipValues"
                                                        let indexKey = "\(currency)_coinSelectedIndex"
                                                        
                                                        let chipValues = gameRoomVM.selectedChips.map { $0.value }
                                                        
                                                        // Save updated chip values and selected index
                                                        UserDefaults.standard.set(chipValues, forKey: selectedKey)
                                                        UserDefaults.standard.set(tappedIndex, forKey: indexKey)
                                                        UserDefaults.standard.synchronize()
                                                    }
                                                    
                                                    chipPositions[chip.id] = CGPoint(x: frame.midX, y: frame.midY)
                                                }
                                            
                                                .onAppear {
                                                    chipPositions[chip.id] = CGPoint(x: frame.midX, y: frame.midY)
                                                }
                                                .onChange(of: frame) { _ in
                                                    chipPositions[chip.id] = CGPoint(x: frame.midX, y: frame.midY)
                                                }
                                        }
                                    }
                                    .frame(width: chipHeight, height: chipsAreaHeight, alignment: .center)
                                    .id(chip.id)
                                }
                            }
                            .padding(EdgeInsets(top: 12, leading: 6, bottom: 2, trailing: 16))
                        }
                        .onChange(of: gameRoomVM.selectedChips) { newChips in
                            guard !gameRoomVM.isChipSelectionSet else { return }
                            if !newChips.isEmpty {
                                gameRoomVM.isChipSelectionSet = true
                                DispatchQueue.main.async {
                                    if let existing = gameRoomVM.selectedChip,
                                       newChips.contains(where: { $0.id == existing.id }) {
                                        proxy.scrollTo(existing.id, anchor: .center)
                                    } else if newChips.indices.contains(gameRoomVM.selectedChipIndex) {
                                        let fallbackChip = newChips[gameRoomVM.selectedChipIndex]
                                        gameRoomVM.selectedChip = fallbackChip
                                        proxy.scrollTo(fallbackChip.id, anchor: .center)
                                    }
                                }
                            }
                            
                        }
                    }
                }
                .frame(height: chipsAreaHeight)
                
                HStack(spacing: 12) {
                    BetChipsButtonView(totalHeight: buttonsHeight - 7, totalWidth: UIScreen.main.bounds.width / 3 - 6, btnName: mobileCancel.localizable,
                                       btnImage: .iconCancel,
                                       btnBg: gameRoomVM.statusEnum == .startBetting && gameRoomVM.isCofirmEnabled ? .cancelEnable : .cancelDisable,
                                       isDisable: gameRoomVM.statusEnum == .startBetting && gameRoomVM.isCofirmEnabled ? false : true) {
                        if gameRoomVM.statusEnum == .startBetting && gameRoomVM.isCofirmEnabled {
                            cancelAction()
                        }
                    }
                    BetChipsButtonView(totalHeight: buttonsHeight - 7, totalWidth: UIScreen.main.bounds.width / 3 - 6, btnName: "Repeat".localizable,
                                       btnImage: .iconRepeat,
                                       btnBg: gameRoomVM.isRepeatEnable ? .repeatEnable : .repeatDisable,
                                       isDisable: gameRoomVM.isRepeatEnable ? false : true) { repeatAction() }
                    BetChipsButtonView(totalHeight: buttonsHeight - 7, totalWidth: UIScreen.main.bounds.width / 3 - 6, btnName: "Confirm".localizable,
                                       btnImage: .iconConfirm,
                                       btnBg: gameRoomVM.statusEnum == .startBetting && gameRoomVM.isCofirmEnabled ? .confirmEnable : .confirmDisable,
                                       isDisable: gameRoomVM.statusEnum == .startBetting && gameRoomVM.isCofirmEnabled ? false : true ) {
                        if gameRoomVM.statusEnum == .startBetting && gameRoomVM.isCofirmEnabled {
                            confirmAction()
                        }
                    }
                }
                .frame(height: buttonsHeight)
            }
            .frame(height: totalHeight)
            .padding(.horizontal, 6)
        }
        .onDisappear {
            gameRoomVM.isChipSelectionSet = false
        }
        
    }
//    private func setInitialChipSelection(proxy: ScrollViewProxy) {
//        guard !gameRoomVM.isChipSelectionSet else { return }
//        gameRoomVM.isChipSelectionSet = true
//        
//        if let existing = gameRoomVM.selectedChip,
//           gameRoomVM.selectedChips.contains(where: { $0.id == existing.id }) {
//            print("Scrolling to existing selected chip: \(existing.value)")
//            proxy.scrollTo(existing.id, anchor: .center)
//        } else if gameRoomVM.selectedChips.indices.contains(2) {
//            print("No existing chip, defaulting to 3rd chip")
//            let defaultChip = gameRoomVM.selectedChips[2]
//            gameRoomVM.selectedChip = defaultChip
//            
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                proxy.scrollTo(defaultChip.id, anchor: .center)
//            }
//        } else if !gameRoomVM.selectedChips.isEmpty {
//            print("No existing chip, defaulting to first chip")
//            let defaultChip = gameRoomVM.selectedChips[0]
//            gameRoomVM.selectedChip = defaultChip
//            
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                proxy.scrollTo(defaultChip.id, anchor: .center)
//            }
//        } else {
//            print("No chips available to select")
//        }
//    }
}
