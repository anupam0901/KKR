//
//  SettingCell.swift
//  KKDollar-iOS
//
//  Created by lyborey on 12/9/23.
//

import SwiftUI

struct SettingCell<Content: View>: View {
    var icon: ImageResource
    var title: String
    var titleColor: Color = .commonText
    var subtitle: String = ""
    var isLast: Bool? = false
    var isRedDot: Bool = false
    var destination: Content
    var onTap: (() -> Void)?
    
    var body: some View {
        if onTap == nil {
            NavigationLink {
                destination
            } label: {
                cell
            }
        } else {
            Button {
                onTap?()
            } label: {
                cell
            }
        }
        
    }
    
    @ViewBuilder
    private var cell: some View {
        VStack(spacing: 0) {
            HStack(spacing: 15) {
                Image(icon)
                    .resizable()
                    .frame(width: 24, height: 24)
                Text(title)
                    .font(.robotoMedium(size: 16))
                    .foregroundColor(titleColor)
                if isRedDot {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 8, height: 8)
                }
                Spacer(minLength: 0)
                HStack {
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.roboto(size: 12))
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(Color.settingSubtitle)
                            .lineLimit(2)
                    }
                    Image(.arrowRight)
                        .resizable()
                        .frame(width: 24, height: 24)
                }
            }
            .padding(.vertical, 15)
            if let isLast = isLast, !isLast {
                Color.panelDivider
                    .frame(height: 1)
            }
        }
    }
}
