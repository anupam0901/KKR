//
//  SocketDisconnectView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 30/07/25.
//

import SwiftUI

struct SocketDisconnectView: View {
    @EnvironmentObject var tGTableVm: TGTableListViewModel
    var isGameRoomView: Bool = false
    var onTabButtonAction: (() -> Void)?
    var body: some View {
        ZStack {
            if tGTableVm.wsIsAutoConnectLimitReached == false {
                Color.black.opacity(0.6)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                VStack(spacing: 16) {
                    RotatingImageView()
                        .padding(.top, 30)
                    CustomText("Reconnecting",
                               textColor: .white,
                               font: .interBold(size: 18))
                    Spacer()
                }
                .padding(20)
            } else {
                if isGameRoomView {
                    Color.black.opacity(0.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    Color.white.opacity(1.0)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                SocketRetryConnectionView(isGameRoomView: isGameRoomView, onTabButtonAction: onTabButtonAction)
                    .padding(.top, 20)
            }
        }
    }
}

struct SocketRetryConnectionView: View {
    var isGameRoomView: Bool = false
    var onTabButtonAction: (() -> Void)?
    var body: some View {
        VStack {
            VStack(spacing: 20) {
                if isGameRoomView {
                    ZStack {
                        Color(hex: "335DBF").opacity(0.25)
                            .frame(width: 75, height: 75)
                            .cornerRadius(8)
                        Image("ic_wifi")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: 30, height: 30)
                            .foregroundColor(Color(hex: "335DBF"))
                    }
                    .padding(.top, 30)
                    CustomText("Connection lost",
                               font: .interBold(size: 18))
                    CustomText("You will be redirected to the home page",
                               font: .interRegular(size: 14), align: .center)
                    .frame(width: 250)
                    CustomButton(
                        title: "OK",
                        isOutline: false,
                        font: .interSemiBold(size: 16),
                        height: 46,
                        bgColor: Color(hex: "335DBF")
                    ) {
                        print("OK button taped")
                        onTabButtonAction?()
                    }
                    .frame(width: 200)
                } else {
                    ZStack {
                        Color(hex: "E43C16").opacity(0.25)
                            .frame(width: 75, height: 75)
                            .cornerRadius(8)
                        Image("ic_wifi")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: 30, height: 30)
                            .foregroundColor(Color(hex: "E43C16"))
                    }
                    .padding(.top, 30)
                    CustomText("No Internet Connection",
                               font: .interBold(size: 18))
                    CustomText("Please check your internet connection.",
                               font: .interRegular(size: 14), align: .center)
                    .frame(width: 250)
                    CustomButton(
                        title: "Retry",
                        isOutline: false,
                        font: .interSemiBold(size: 16),
                        height: 46
                    ) {
                        print("Retry button taped")
                        onTabButtonAction?()
                        TGWSProtoBufClient.shared.resetReconnectAttempts()
                    }
                    .frame(width: 200)
                }
            }
            .padding()
            .background(isGameRoomView ? Color.white : Color.clear)
            .cornerRadius(16)
            Spacer()
        }
    }
}

struct RotatingImageView: View {
    @State private var isAnimating = false
    var body: some View {
        Image("icLoader")
            .resizable()
            .renderingMode(.template)
            .frame(width: 50, height: 50)
            .foregroundColor(.white)
            .rotationEffect(Angle.degrees(isAnimating ? 360 : 0))
            .animation(
                Animation.linear(duration: 2.0).repeatForever(autoreverses: false),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
    }
}
