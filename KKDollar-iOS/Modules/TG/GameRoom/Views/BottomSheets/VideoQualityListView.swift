//
//  VideoQualityList.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 20/06/25.
//

import SwiftUI

struct VideoQualityListView: View {
    @EnvironmentObject var gameRoomVM: GameRoomViewModel
    @Binding var isOpen: Bool
    
    @State private var qualities: [PBResolution] = []
    @State private var selectedResolution: PBResolution?

    var body: some View {
        VStack(spacing: 0) {
            CommonBottomSheetHeader(title: "Video Quality".localizable, leadingIcon: nil, trailingIcon: .crossWithoutBg, leftIconAction: {}, rightIconAction: {
                isOpen = false
            })

            Divider().frame(height: 1.5).background(Color.goldenBright).padding(.horizontal, 14)

            ForEach(Array(qualities.enumerated()), id: \.0) { index, quality in
                HStack {
                    if selectedResolution == quality {
                            Image(.goldenTick)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                        } else {
                            Color.clear
                                .frame(width: 24, height: 24)
                        }
                    CustomText(quality.resolution, textColor: .white, font: .interBold(size: 14))
                    Spacer()
                }
                .padding(.horizontal, 14)
                .frame(width: UIScreen.screenWidth - 20, height: 40)
                .background(.sheetsBg)
                .onTapGesture {
                    selectedResolution = quality // show for list selection
                    gameRoomVM.startVideo(resolution: quality)
                    isOpen = false
                }

                if index != qualities.count - 1 {
                    Divider().background(Color.gray).padding(.horizontal, 14)
                }
            }

        }
        .padding(.bottom, 20)
        .background(.sheetsBg)
        .onAppear {
            qualities = gameRoomVM.selectedtable?.info.resolutions ?? []
            selectedResolution = gameRoomVM.selectedQuality
            if selectedResolution == nil {
                selectedResolution = qualities.first(where: { $0.resolution == "480" }) ?? qualities.first
            }
        }
    }
}
