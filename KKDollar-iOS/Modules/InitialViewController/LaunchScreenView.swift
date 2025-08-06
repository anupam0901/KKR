//
//  LaunchScreenView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 20/12/24.
//

import SwiftUI

struct LaunchScreenView: View {
    @Binding var isLoadMainApp: Bool
    @StateObject var launchViewModel = LaunchScreenViewModel()
    @State private var isApiLoading = true
    
    var body: some View {
        ZStack(alignment: .bottom) {
            if isApiLoading {
                // Show image while loading
                Image("LaunchImage")
                    .resizable()
                    .scaledToFill()
                    .edgesIgnoringSafeArea(.all)
            } else {
                // Fallback background after loading
                Color.commonBg
                    .edgesIgnoringSafeArea(.all)
            }
        }
        .onAppear {
            launchViewModel.getAppVersionDetails { isAvailbleAppUpdate in
                isApiLoading = false
                if isAvailbleAppUpdate {
                    launchViewModel.isShowAppUpdateView = isAvailbleAppUpdate
                } else {
                    isLoadMainApp = true
                }
            }
        }
        .fullScreenCover(isPresented: $launchViewModel.isShowAppUpdateView) {
            AppUpdateView(isPresented: $launchViewModel.isShowAppUpdateView,
                          isLoadMainApp: $isLoadMainApp,
                          appUpdateData: launchViewModel.appUpdateData)
        }
    }
}
