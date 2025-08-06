//
//  PrizeClaimView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 25/09/24.
//

import SwiftUI

struct PrizeClaimView: View {
    @StateObject var viewModel = ActivityViewModel()
    
    var activityId: Int?
    var body: some View {
        ZStack {
            Color.commonBg.ignoresSafeArea()
            Image(.newHomeBackground)
                .resizable()
            VStack {
                if viewModel.isPrizeClaimLoading {
                    PrizeClaimViewShimmer()
                } else {
                    ScrollView(showsIndicators: false) {
                        if !viewModel.arrPrizeClaim.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(0..<viewModel.arrPrizeClaim.count, id: \.self) { i in
                                    let activity = viewModel.arrPrizeClaim[i]
                                    VStack {
                                        HStack {
                                            ZStack(alignment: .center) {
                                                Group {
                                                    RoundedRectangle(cornerRadius: 5)
                                                        .fill(Color(hex: "828492"))
                                                        .frame(width: 25, height: 25)
                                                    Image(.downExpand)
                                                        .resizable()
                                                        .scaledToFit()
                                                        .frame(width: 13, height: 13)
                                                    
                                                        .rotationEffect(activity.expanded ? .degrees(90) : .degrees(0))
                                                }.onTapGesture {
                                                    withAnimation {
                                                        toggleExpanded(at: i)
                                                    }
                                                }
                                            }.padding(.trailing, 12).padding(.leading, 16)
                                            if let activityType = activity.activityType {
                                                VStack(alignment: .leading) {
                                                    CustomText(activity.activityName ?? "", textColor: .commonText, font: .interBold(size: 14))
                                                   
                                                    switch activityType {
                                                    case 1:
                                                        CustomText(mobileFirstDeposit.localizable, textColor: .commonText, font: .interBold(size: 14))
                                                    case 2:
                                                        CustomText(mobileCompetition.localizable, textColor: .commonText, font: .interBold(size: 14))
                                                    case 3:
                                                        CustomText(mobileFlowing.localizable, textColor: .commonText, font: .interBold(size: 14))
                                                    case 4:
                                                        CustomText(mobileHotWheel.localizable, textColor: .commonText, font: .interBold(size: 14))
                                                    case 5:
                                                        CustomText(mobileTopUpBonus.localizable, textColor: .commonText, font: .interBold(size: 14))  
                                                    case 6:
                                                        CustomText(mobileRegistration.localizable, textColor: .commonText, font: .interBold(size: 14))
                                                    case 7:
                                                        CustomText(mobileRedPacketRain.localizable, textColor: .commonText, font: .interBold(size: 14))
                                                    case 8:
                                                        CustomText(mobileInvitations.localizable, textColor: .commonText, font: .interBold(size: 14))
                                                    default:
                                                        CustomText("N/A", textColor: .commonText, font: .interBold(size: 14))
                                                    }
                                                }
                                            }
                                            Spacer()
                                            CustomButton(
                                                title: mobileClaim.localizable,
                                                font: .interSemiBold(size: 16),
                                                width: 75,
                                                height: 30,
                                                radius: 30,
                                                bgColor: .main) {
                                                    if let id = viewModel.arrPrizeClaim[i].activityId {
                                                        viewModel.claimActivityAmount(activityId: id) { success in
                                                            if success {
                                                                Toast.showPositiveMessage(message: mobileClaimedSuccessfully.localizable)
                                                                viewModel.isPrizeClaimLoading = true
                                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
                                                                    viewModel.getPrizeClaimList {
                                                                        
                                                                    }
                                                                })
                                                            }
                                                        }
                                                    } else {
                                                        Toast.showPositiveMessage(message: mobilePleaseTryAgainLater.localizable)
                                                    }
                                                }.padding(.trailing, 16)
                                            
                                        }.frame( height: 60)
                                            .background(.inviteCodeCardBG)
                                        if let detail = activity.details {
                                            ForEach(0..<(activity.expanded ? detail.count : 0), id: \.self) { detailIndex in
                                                VStack(spacing: 8) {
                                                    HStack {
                                                        CustomText("\(mobileAwardAmount.localizable):", textColor: .commonText, font: .interRegular(size: 14))
                                                        Spacer()
                                                        CustomText(
                                                            Utilize.formatToCurrency(detail[detailIndex].awardAmount ?? 0.00),
                                                            textColor: .commonText,
                                                            font: .interBold(size: 14))
                                                    }
                                                    if let id = detail[detailIndex].recordId {
                                                        HStack {
                                                            CustomText("\(mobileRecordId.localizable):", textColor: .commonText, font: .interRegular(size: 14))
                                                            Spacer()
                                                            CustomText(
                                                               "\(id)",
                                                                textColor: .commonText,
                                                                font: .interBold(size: 14))
                                                        }
                                                    }
                                                    if let awardType = detail[detailIndex].awardType {
                                                        HStack {
                                                            CustomText("\(mobileRewardType.localizable):", textColor: .commonText, font: .interRegular(size: 14))
                                                            Spacer()
                                                            switch awardType {
                                                            case 1:
                                                                CustomText("\(mobileBonus.localizable)", textColor: .commonText, font: .interBold(size: 14))
                                                            case 2:
                                                                CustomText("\(mobileVipStreams.localizable)", textColor: .commonText, font: .interBold(size: 14))
                                                            default:
                                                                CustomText("N/A", textColor: .commonText, font: .interBold(size: 14))
                                                            }
                                                        }
                                                    }
                                                    if let level = detail[detailIndex].level {
                                                        HStack {
                                                            CustomText("\(mobileVipLevel.localizable):", textColor: .commonText, font: .interRegular(size: 14))
                                                            Spacer()
                                                            CustomText(
                                                                "\(level)",
                                                                textColor: .commonText,
                                                                font: .interBold(size: 14))
                                                        }
                                                    }
                                                    if let timeline = detail[detailIndex].timeLine {
                                                        HStack {
                                                            CustomText("\(mobileActivityTimeSpin.localizable):", textColor: .commonText, font: .interRegular(size: 14))
                                                            Spacer()
                                                            CustomText(
                                                               timeline,
                                                                textColor: .commonText,
                                                                font: .interBold(size: 14))
                                                        }
                                                    }
                                                    if let code = detail[detailIndex].gameVenueCode {
                                                        HStack {
                                                            CustomText("\(mobileGameVenue.localizable):", textColor: .commonText, font: .interRegular(size: 14))
                                                            Spacer()
                                                            CustomText(
                                                                "\(code)",
                                                                textColor: .commonText,
                                                                font: .interBold(size: 14))
                                                        }
                                                    }
                                                    if let index = detail[detailIndex].dayIndex {
                                                        HStack {
                                                            CustomText("\(mobileDay.localizable):", textColor: .commonText, font: .interRegular(size: 14))
                                                            Spacer()
                                                            CustomText(
                                                               "\(index)",
                                                                textColor: .commonText,
                                                                font: .interBold(size: 14))
                                                        }
                                                    }
                                                    if let rechargeAmount = detail[detailIndex].rechargeAmount {
                                                        HStack {
                                                            CustomText("\(mobileRechargeAmount.localizable):", textColor: .commonText, font: .interRegular(size: 14))
                                                            Spacer()
                                                            CustomText(
                                                                Utilize.formatToCurrency(rechargeAmount),
                                                                textColor: .commonText,
                                                                font: .interBold(size: 14))
                                                        }
                                                    }
                                                    if detailIndex != detail.count - 1 {
                                                        Divider()
                                                    }
                                                } .padding(.horizontal, 16).padding(.bottom, 12)
                                            }
                                        }
                                    }
                                    .background(.prizeClaimCard)
                                    .cornerRadius(8)
                                    .shadow(color: Color.black.opacity(0.3), radius: 5)
                                    .padding(16)
                                    
                                }
                            }
                        } else {
                            DataView(isEmpty: true, content: {})
                                .padding(.top, UIScreen.screenHeight/5)
                        }
                    }
                    .refreshable {
                        viewModel.isPrizeClaimLoading = true
                        viewModel.getPrizeClaimList {
                            
                        }
                    }
                }
            }
        }
        .titleNav(title: "\(mobilePrizeClaim.localizable)")
        .onAppear {
            viewModel.isPrizeClaimLoading = true
            viewModel.getPrizeClaimList {
            }
        }
    }
    func toggleExpanded(at index: Int) {
        var activity = viewModel.arrPrizeClaim[index]
        activity.expanded.toggle()
        viewModel.arrPrizeClaim[index] = activity
    }
}
struct PrizeClaimViewShimmer: View {
    var body: some View {
        GeometryReader { proxy in
            VStack {
                ForEach(0..<20, id: \.self) { _ in
                    ShimmerView()
                        .padding(.horizontal, 16)
                        .frame(width: UIScreen.screenWidth, height: 60)
                }
            }
            .padding(.top, Dimens.largePadding)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
    }
    
}
