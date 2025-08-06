//
//  ScreenHeaderView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 13/05/24.
//

import SwiftUI

struct ScreenHeaderView: View {
    var title: String
    var body: some View {
        VStack(spacing: 6) {
            Text(title.localizable)
                .foregroundColor(.primaryTextColor)
                .font(.system(size: 20, weight: .bold))
            Divider()
                .frame(width: 50, height: 2)
                .background(Color.primaryThemeColor)
                .cornerRadius(2, corners: .allCorners)
        }
    }
}

#Preview {
    ScreenHeaderView(title: "Login")
}
