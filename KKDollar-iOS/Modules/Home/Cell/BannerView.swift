//
//  BannerView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 24/5/24.
//

import SwiftUI

struct BannerView: View {
    var banners: [BannerModel]?
    
    @State private var selectedNum: Int = 0
    @State private var timer: Timer?
    var onTapBanner: (BannerModel) -> Void
    var body: some View {
        HStack(spacing: 0) {
            if let banner = banners, !banner.isEmpty {
                ZStack(alignment: .bottom) {
                    TabView(selection: $selectedNum) {
                        ForEach(banner.indices, id: \.self) { i in
                            CustomImageView(
                                imageUrl: banner[i].carouselImagePath ?? "",
                                placeHolder: .bannerPlaceHolder,
                                imageSize: CGSize(width: (UIScreen.screenWidth-32), height: (UIScreen.screenWidth-32)/3),
                                cornerRadius: Dimens.cornerRadius)
                            .frame(height: (UIScreen.screenWidth-32)/3)
                            .padding(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                            .tag(i)
                            .onTapGesture {
                                onTapBanner(banner[i])
                            }
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .indexViewStyle(.page(backgroundDisplayMode: .never))
                    if banner.count > 1 {
                        HStack(spacing: 5) {
                            ForEach(0..<banner.count, id: \.self) { i in
                                Circle()
                                    .fill(selectedNum == i ? Color.white : Color.gray)
                                    .frame(width: 7, height: 7)
                            }
                        }
                        .padding(3)
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(Dimens.cornerRadius)
                        .padding(10)
                    }
                }
                .frame(height: (UIScreen.screenWidth-32)/3)
                .onAppear {
                    // Start the timer to auto-scroll
                    startAutoScroll()
                }
                .onDisappear {
                    // Stop the timer when the view disappears
                    stopAutoScroll()
                }
            } else {
                Image(.bannerPlaceHolder)
                    .resizable()
                    .frame(height: (UIScreen.screenWidth-32)/3)
                    .cornerRadius(Dimens.cornerRadius)
                    .padding(EdgeInsets(top: 20, leading: 16, bottom: 0, trailing: 16))
            }
        }
    }
    
    // Start a timer that updates the selection
    func startAutoScroll() {
        if let banner = banners, !banner.isEmpty {
            timer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { _ in
                withAnimation {
                    selectedNum = (selectedNum + 1) % banner.count // Wrap around when it reaches the end
                }
            }
        }
    }
    
    // Invalidate the timer
    func stopAutoScroll() {
        timer?.invalidate()
        timer = nil
    }
}
