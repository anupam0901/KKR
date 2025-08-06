//
//  InformationCenterView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 13/9/23.
//

import SwiftUI

struct InformationCenterView: View {
   @Binding var annouceumentList: [AnnouncementModel]?
    @StateObject var viewModel = HomeViewModel()
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea()
            if viewModel.isAnnoucementLoading {
                PrizeClaimViewShimmer()
            } else {
                if let announcement = annouceumentList, !announcement.isEmpty {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: Dimens.gaps) {
                            ForEach(0..<announcement.count, id: \.self) { i in
                                NavigationLink(destination: {
                                    MessageDetailView(announeInfo: announcement[i])
                                }, label: {
                                    HStack {
                                        Image(.systemAnnouncementIc)
                                            .resizable()
                                            .frame(width: 45, height: 45)
                                        VStack(alignment: .leading, spacing: 5) {
                                            CustomText(announcement[i].title ?? "",
                                                       font: .interBold(size: 16),
                                                       lineLimit: 1,
                                                       isScaleText: false)
                                            CustomText(announcement[i].createdTime ?? "",
                                                       font: .interRegular(size: 14),
                                                       lineLimit: 1)
                                        }
                                        Spacer(minLength: 0)
                                    }
                                    .padding(Dimens.extraLargePadding)
                                    .background(Color.cardBg)
                                    .cornerRadius(Dimens.cornerRadius)
                                }).buttonStyle(.plain)
                            }
                        }.padding(Dimens.largePadding)
                    }.refreshable {
                        viewModel.getAnnouncement {
                            annouceumentList = viewModel.announcement ?? []
                        }
                    }
                } else {
                    DataView(isEmpty: true, content: {})
                }
            }
        }
        .titleNav(title: mobileSystemAnnouncement.localizable)
    }
}
