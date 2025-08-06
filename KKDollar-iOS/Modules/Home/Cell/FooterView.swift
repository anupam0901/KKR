//
//  FooterView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 16/8/23.
//

import SwiftUI

struct HomeFooterView: View {
    var rechargesImages: [String]?
    var gamePlatformsImages: [String]?
    var contactsInfoImages: [Contact]?
    var body: some View {
        VStack(alignment: .center, spacing: 15) {
//            if let bottom = bottomImages {
                // MARK: Recharge
                if let recharges = rechargesImages, !recharges.isEmpty {
                    VStack(alignment: .center, spacing: 10) {
                        CustomText(mobileRechargeMethod.localizable,
                                   textColor: .commonText,
                                   font: .robotoBold(size: 14))
                        FlowLayout(items: recharges) { url in
                            CustomImageDynamicView(
                                imageUrl: url.addingPercentEncoding(),
                                placeHolder: .placeHolder)
                            .frame(height: 30)
                        }
                    }
                }
                
                // MARK: Game Platform
                if let gamePlatforms = gamePlatformsImages, !gamePlatforms.isEmpty {
                    VStack(alignment: .center, spacing: 10) {
                        CustomText(mobileGamingPlatform.localizable,
                                   textColor: .commonText,
                                   font: .robotoBold(size: 14))
                        FlowLayout(items: gamePlatforms) { url in
                            CustomImageDynamicView(
                                imageUrl: url.addingPercentEncoding(),
                                placeHolder: .placeHolder)
                            .frame(height: 26)
                        }
                    }
                }
                
//                // MARK: Contact
                if let contacts = contactsInfoImages, !contacts.isEmpty {
                    VStack(alignment: .center, spacing: 10) {
                        CustomText(mobileContactInformation.localizable,
                                   textColor: .commonText,
                                   font: .robotoBold(size: 14))
                        CustomGridView(itemCount: contacts.count, cellCount: 7) { i in
                                Button {
                                    if let link = contacts[i].link, let url = URL(string: link) {
                                        if UIApplication.shared.canOpenURL(url) {
                                            if #available(iOS 10.0, *) {
                                                UIApplication.shared.open(url, options: [:], completionHandler: nil)
                                            } else {
                                                UIApplication.shared.openURL(url)
                                            }
                                        } else {
                                            Toast.showNegativeMessage(message: mobileInvalidWebLink.localizable)
                                        }
                                    }
                                } label: {
                                    CustomImageView(
                                        imageUrl: contacts[i].logo?.addingPercentEncoding() ?? "",
                                        placeHolder: .placeHolder,
                                        imageSize: CGSize(width: 26, height: 26),
                                        cornerRadius: 0)
                                    .frame(width: 26, height: 26)
                                }
                        }
                    }
                }
                
            // MARK: All right reserved
            VStack {
                CustomText(mobileAllRightsReserved.localizable,
                           textColor: .commonText,
                           font: .robotoBold(size: 14))
                Image(.allRightReserved)
                    .resizable()
                    .scaledToFit()
                    .frame(minWidth: 26)
                    .frame(height: 26)
            }
            //            }
        }
        .padding(EdgeInsets(top: 0, leading: 16, bottom: 20, trailing: 16))
    }
}
