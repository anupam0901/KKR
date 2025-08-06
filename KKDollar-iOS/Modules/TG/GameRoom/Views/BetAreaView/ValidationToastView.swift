//
//  ValidationToastView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 16/07/25.
//

import SwiftUI

struct ValidationToastView: View {
    @ObservedObject var gameroomVM: GameRoomViewModel
    var body: some View {
        CustomText(gameroomVM.toastMessage, textColor: .white, font: .interMedium(size: 15)).padding(.vertical, 6).padding(.horizontal, 10)
            .background(RoundedRectangle(cornerRadius: 7).fill(.black.opacity(0.8)) .frame(minHeight: 38))
    }
}
