//
//  TableVideoPlayerView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 18/06/25.
//

import SwiftUI
import Kingfisher

struct TableVideoPlayerView: View {
    @EnvironmentObject var gameRoomVm: GameRoomViewModel
    @Binding var showQualitySheet: Bool
    @Binding var shouldVideoLoad: Bool
    var commText: String = ""
    var commImg: ImageResource = .noComm
    let roomId: String
    let placeId: Int
    let userSign: PBUserSignatureResponse?

    var onClickComm: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Color.black
                if let selectedQuality = gameRoomVm.selectedQuality,
                   let userSign = userSign, gameRoomVm.shouldVideoLoad == true,
                   gameRoomVm.selectedtable?.info.videoType.lowercased() == "rtc" {
                    TRTCVideoView(shouldStartTRTC: $shouldVideoLoad,
                                  roomId: selectedQuality.roomName,
                                  placeId: placeId,
                                  userSign: userSign,
                                  resolutionKey: selectedQuality)
                    .mask(
                        Rectangle()
                            .padding(.bottom, placeId == 2 ? 0 : 65)
                            .padding(.leading, placeId == 2 ? 0 : 60)
                            .padding(.trailing, placeId == 2 ? 0 : 50)
                    )
                    .scaleEffect(y: placeId == 2 ? 1.05 : 1.35, anchor: .top)
                    .scaleEffect(x: placeId == 2 ? 1 : 1.4, anchor: .center)
                    .frame(height: (UIScreen.screenHeight*0.38) - 35)
                } else {
                    GIFImageView(gifName: "videoLoading", size: CGSize(width: placeId == 2 ? 80 : 60, height: placeId == 2 ? 100 : 80))
                        .padding(.top, 20)
                }
            } .frame(height: (UIScreen.screenHeight*0.38) - 35)
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    CustomText(updateTableBootNo(), textColor: .white, font: .interSemiBold(size: 9), lineLimit: 1)
                    CustomText("\("Round No.".localizable) : \(gameRoomVm.selectedtable?.roundNo ?? "")", textColor: .white, font: .interSemiBold(size: 9))
                } .padding(.leading, 6)
                Spacer()
                HStack(spacing: 6) {
                    if gameRoomVm.selectedtable?.table.gameID == GameType.baccarat.rawValue {
                        ZStack {
                            Color.boxBtnBg
                            CustomText(commText, textColor: .goldenOutline, font: .interRegular(size: 12))
                                .padding(.leading, 10)
                                .padding(.trailing, 5)
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(.goldenOutline, lineWidth: 1).frame(height: 26)
                        }
                        .frame(height: 26)
                        .fixedSize()
                        .overlay(
                            GeometryReader { geo in
                                Image(commImg)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 15, height: 15)
                                    .position(x: 0, y: geo.size.height / 2)
                            }
                        )
                        .onTapGesture {
                            onClickComm()
                        }
                    }
                    ZStack {
                        Color.boxBtnBg
                        HStack {
                            Image(gameRoomVm.internetPing?.icon ?? . wifiGreen)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 14, height: 12)
                            CustomText(gameRoomVm.internetPing?.text ?? "-", textColor: gameRoomVm.internetPing?.color ?? .green, font: .interRegular(size: 12))
                        }
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(.goldenOutline, lineWidth: 1) .frame(width: 75, height: 26)
                    }
                    .frame(width: 75, height: 26)
                    ZStack {
                        Color.boxBtnBg
                        HStack {
                            CustomText(gameRoomVm.selectedQuality?.resolution ?? "-", textColor: .goldenOutline, font: .interRegular(size: 12))
                            
                            Image(.goldenDownArrow)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 14, height: 8)
                        }
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(.goldenOutline, lineWidth: 1) .frame(width: 60, height: 26)
                    }
                    .frame(width: 60, height: 26)
                    .onTapGesture {
                        if let list = gameRoomVm.selectedtable?.info.resolutions, list.count > 0 {
                            showQualitySheet = true
                        } else {
                            print("resolutions list not available")
                        }
                    }
                }
                .padding(.trailing, 6)
            }.frame(height: 35)
                .background(Color(hex: "373737"))
        }
        .onAppear {
//            gameRoomVm.shouldStartTRTC = true
        }
    }
    func updateTableBootNo(bootNo: String = "") -> String {
        let tableNoTtl = "Table/Shoe No.".localizable
        let tNumber = "\(gameRoomVm.selectedtable?.tableNo.capitalized ?? "")"
        let sNumber = "\(gameRoomVm.selectedtable?.bootNo ?? "")"
        if bootNo.count > 0 {
            return "\(tableNoTtl): \(tNumber)/\(bootNo)"
        } else {
            return "\(tableNoTtl): \(tNumber)/\(sNumber.count > 0 ? sNumber : "-")"
        }
    }
}
