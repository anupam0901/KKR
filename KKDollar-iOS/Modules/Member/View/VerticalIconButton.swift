//
//  VerticalIconButton.swift
//  KKDollar-iOS
//
//  Created by lyborey on 2/8/24.
//

import SwiftUI

struct VerticalIconButton: View {
    var icon: ImageResource
    var title: String
    var isHidden: Bool = false
    var onTap: () -> Void
    var body: some View {
        if !isHidden {
            Button {
                onTap()
            } label: {
                VStack(spacing: 10) {
                    Image(icon)
                        .resizable()
                        .frame(width: 42, height: 42)
                    Text(title)
                        .font(.robotoMedium(size: 14))
                        .foregroundColor(Color.main)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}
