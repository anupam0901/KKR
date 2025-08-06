//
//  SpinButtonView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 24/9/24.
//

import SwiftUI

struct SpinButtonView: View {
    var text: String
    var isLeft: Bool
    var isDisbled: Bool
    var onTap: () -> Void
    var onTapWhenNotLogin: () -> Void
    
    @State private var scale: Bool = false
    var body: some View {
        ZStack {
            Image(isLeft ? .paidSpinBtn : .freeSpinBtn)
                .resizable()
                .scaledToFit()
                .frame(width: 130, height: 50)
            CustomText(text, textColor: .white, font: .robotoBold(size: 16), lineLimit: 1).padding(.horizontal, 4).frame(width: 130)
        }
        .scaleEffect(scale ? 1.2 : 1)
        .onTapGesture {
            
            if !isDisbled {
                onTap()
                withAnimation(.smooth) {
                    scale = true
                    DispatchQueue.main.asyncAfter(deadline: .now()+0.1) {
                        scale = false
                    }
                }
            } else if isDisbled && UserDataManager.shared.isUserLoggedIn() == false {
                onTapWhenNotLogin()
            }
        }
    }
}
