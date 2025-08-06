//
//  MessageDetailView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 2/9/23.
//

import SwiftUI

struct MessageDetailView: View {
    @State var announeInfo: AnnouncementModel
    @State private var attributedTitle: AttributedString?
    @State private var attributedContent: AttributedString?
    @State var height: CGFloat = .zero
    
    var body: some View {
        ZStack {
            Color.commonBg.ignoresSafeArea()
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 5) {
                    if let title = announeInfo.title {
                        Text(title)
                            .font(.interBold(size: 16))
                    }
                    CustomText(announeInfo.createdTime ?? "", font: .interRegular(size: 14))
                        .padding(.top, 5)
                        .padding(.bottom, 10)
                    if let content = announeInfo.content {
                        TextWebView(htmlString: content, height: $height)
                            .frame(height: height)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Dimens.largePadding)
                .background(Color.cardBg)
                .cornerRadius(Dimens.cornerRadius)
                .padding(Dimens.largePadding)
            }
        }
        .titleNav(title: mobileSystemAnnouncement.localizable)
        .onAppear {
            if let content = announeInfo.content?.htmlToAttributedString(isDarkMode: UserPreference.shared.getIsDarkMode()) {
                let mutableAttributedString = NSMutableAttributedString(attributedString: content)
                attributedContent = AttributedString(mutableAttributedString)
            }
        }
    }
}
