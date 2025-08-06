//
//  LuckyWheelDetailView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 21/9/24.
//

import SwiftUI

struct LuckyWheelDetailView: View {
    @Binding var isShowDatail: Bool
    var detail: ActivityDetailsModel?
    
    @State private var activityContent: AttributedString?
    var body: some View {
        if isShowDatail {
            ZStack {
                Color.commonText.opacity(0.01).ignoresSafeArea()
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            isShowDatail = false
                        } label: {
                            Image(.closeCard)
                        }
                    }
                    .frame(height: 45)
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: Dimens.gaps) {
                            CustomImageView(
                                imageUrl: detail?.appListPic ?? "",
                                placeHolder: .bannerPlaceHolder,
                                imageSize: CGSize(width: (UIScreen.screenWidth-64), height: (UIScreen.screenWidth-64)/3),
                                cornerRadius: Dimens.cornerRadius)
                            .frame(height: (UIScreen.screenWidth-64)/3)
                            CustomText(mobileActivityDescription.localizable, textColor: .white, font: .interBold(size: 16))
                            let activityTime = "\(Utilize.formatActivityTime(start: detail?.activityTimeStart ?? "", end: detail?.activityTimeEnd ?? ""))"
                            CustomText("\(mobileActivityTimeSpin.localizable): \(activityTime)",
                                       textColor: .white)
                            CustomText(mobileActivityRules.localizable, textColor: .white, font: .interBold(size: 16))
                            if let content = activityContent {
                                VStack(alignment: .leading) {
                                    Text(content)
                                }
                            }
                        }
                    }
                }
                .padding(Dimens.largePadding)
                .background(Color(hex: "BA3F24"))
                .cornerRadius(Dimens.cornerRadius)
                .padding(Dimens.extraLargePadding)
            }
            .onAppear {
                if let content = detail?.activeDetail?.htmlToAttributedString(isDarkMode: true) {
                    let mutableAttributedString = NSMutableAttributedString(attributedString: content)
                    mutableAttributedString.addAttribute(.foregroundColor, value: UIColor.white,
                                                         range: NSRange(location: 0, length: mutableAttributedString.length))
                    self.activityContent = AttributedString(mutableAttributedString)
                }
            }
        }
    }
}
