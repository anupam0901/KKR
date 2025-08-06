//
//  ChipSelectionSheetView.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 6/27/25.
//

import SwiftUI

struct ChipSelectionSheetView: View {
    @State private var tempSelectedChips: [CasinoChip] = []
    @ObservedObject var gameRoomVM: GameRoomViewModel
    @Binding var showCoinSetting: Bool
    let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 4)
    let maxChipCount: Int = 10
    let minChipCount: Int = 5
    var currency: String
    var body: some View {
        VStack(spacing: 16) {
            CommonBottomSheetHeader(title: "Chip setting".localizable, leadingIcon: nil, trailingIcon: .noComm, leftIconAction: {}, rightIconAction: {
                showCoinSetting = false
            })
            Divider().frame(height: 1.5).background(Color.goldenBright).padding(.horizontal, 14)

            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(gameRoomVM.chips, id: \.id) { chip in
                        ChipItemView(chip: chip, isSelected: tempSelectedChips.contains(where: { $0.id == chip.id }))
                            .onTapGesture {
                                if let index = tempSelectedChips.firstIndex(where: { $0.id == chip.id }) {
                                    if tempSelectedChips.count <= minChipCount {
                                        AlertMessage.shared.showAlertTopOnView(
                                            title: "Alert".localizable,
                                            message: "Customized chips number 5-10".localizable,
                                            isTg: true,
                                            action: { _ in
                                            })
                                    } else {
                                        tempSelectedChips.remove(at: index)
                                    }
                                } else {
                                    if tempSelectedChips.count >= maxChipCount {
                                        AlertMessage.shared.showAlertTopOnView(
                                            title: "Alert".localizable,
                                            message: "Customized chips number 5-10".localizable,
                                            isTg: true,
                                            action: { _ in
                                            })
                                    } else {
                                        tempSelectedChips.append(chip)
                                    }
                                }
                            }
                    }

                }
                .padding(.horizontal)
                .padding(.top, 16)
            }
            
            HStack(spacing: 16) {
                BetChipsButtonView(btnName: "Cancel".localizable, btnImage: .iconCancel, btnBg: .cancelEnable, action: {
                    showCoinSetting = false
                })
                
                BetChipsButtonView(btnName: "Confirm".localizable, btnImage: .iconConfirm, btnBg: .confirmEnable, action: {
                    let previousSelectedValue = gameRoomVM.selectedChip?.value
                    let previousSelectedIndex = gameRoomVM.selectedChipIndex

                    let uniqueChips = Array(Set(tempSelectedChips)).sorted(by: { $0.value < $1.value })
                    gameRoomVM.selectedChips = uniqueChips

                    let newIndex: Int
                    if let selectedValue = previousSelectedValue,
                       let matchedIndex = uniqueChips.firstIndex(where: { $0.value == selectedValue }) {
                        newIndex = matchedIndex
                    } else if uniqueChips.indices.contains(previousSelectedIndex) {
                        newIndex = previousSelectedIndex
                    } else {
                        newIndex = 0
                    }

                    gameRoomVM.selectedChipIndex = newIndex
                    gameRoomVM.selectedChip = uniqueChips[safe: newIndex]

                    let chipValues: [Int32] = uniqueChips.compactMap {
                        guard let intValue = $0.value else { return nil }
                        return Int32(exactly: intValue)
                    }
                    gameRoomVM.saveChipsPB(currency: currency, chipList: chipValues)
                    gameRoomVM.saveChips(currency: currency, chips: tempSelectedChips, selectedIndex: newIndex)

                    showCoinSetting = false
                    gameRoomVM.sortSelectedChips(gameRoomVM.selectedChips)
})
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(.sheetsBg)
        .onAppear {
            tempSelectedChips = gameRoomVM.selectedChips
        }
    }
}

struct ChipItemView: View {
    let chip: CasinoChip
    let isSelected: Bool

    var body: some View {
        ZStack(alignment: .bottom) {
            if let image = chip.image {
                        Image(image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 65, height: 65)
                            .clipShape(Circle())
                            .shadow(color: isSelected ? Color.goldenBright : .clear,
                                    radius: isSelected ? 5 : 0,
                                    x: 0, y: 0)
                    }
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(isSelected ? Color.yellow : Color.sheetsBg)

                // Border stroke
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isSelected ? Color.green : Color.commonDarkGray, lineWidth: 1)

                if isSelected {
                    Image("confirm_1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 12, height: 12)
                }
            }
            .frame(width: 20, height: 20)
            .offset(y: 10)
        }
    }
}
