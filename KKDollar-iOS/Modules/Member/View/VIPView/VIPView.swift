//
//  VIPView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 14/9/23.
//

import SwiftUI

struct VIPView: View {    
    @StateObject var memberViewModel = MemberViewModel()
    @EnvironmentObject var mainViewmodel: MainViewModel
    @Environment(\.presentationMode) var presentationMode
    @State var isLoading: Bool = false
    @SceneStorage("isRedDotVIP") var isRedDotVIP: Bool = false
    @AppStorage("isDarkMode") private var isDarkMode = false
    let tableColumn = [
        mobileVipLevel,
        mobilePromotionValidTurnover,
        mobileRelegationValidTurnover,
        mobileDailyReward,
        mobilePromotionAward
    ]
    
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
            if isLoading {
                GeometryReader { proxy in
                    VStack(alignment: .leading, spacing: Dimens.largePadding) {
                        ShimmerView()
                            .frame(height: 200)
                        ShimmerView()
                            .frame(height: 65)
                        ShimmerView()
                            .frame(height: 500)
                    }
                    .padding(Dimens.largePadding)
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
                }
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: Dimens.largePadding) {
                        currentLevelCard
                        dailyReward
                        levelTable
                        rules
                    }
                    .padding(.vertical, Dimens.largePadding)
                }
            }
        }
        .titleNav(title: mobileVip.localizable)
        .onAppear {
            isLoading = true
            memberViewModel.getVipLevelInfo { res in
                if let data = res {
                    self.isRedDotVIP = memberViewModel.getLevelInfoWithShowtip(type: 0, data: data)
                    if let rule = data.vipConfiguration?.descriptions {
                        var desc: [NSAttributedString] = []
                     
                        desc.append(rule.htmlToAttributedString(isDarkMode: isDarkMode) ?? NSAttributedString(string: ""))
                        memberViewModel.vipDescription = desc
                        
                        memberViewModel.vipDescription = desc
                    }
                }
                isLoading = false
            }
        }
    }
}

extension VIPView {
    @ViewBuilder
    var currentLevelCard: some View {
        VStack {
            if let data = memberViewModel.levelinfo {
                VStack(alignment: .leading, spacing: 5) {
                    CustomText(mobileVipLevel.localizable, textColor: .vipText, font: .interMedium(size: 14))
                    HStack {
                        Image(.vipLabelImg)
                        CustomText(String(data.level ?? 0), textColor: .vipText, font: .interBold(size: 40))
                    }
                    Spacer()
                    HStack(spacing: 0) {
                        CustomText(data.currentWater, textColor: .vipText, font: .interBold(size: 14))
                        CustomText(" / \(data.riseWater)", textColor: .vipText, font: .interBold(size: 14))
                    }
                    ZStack(alignment: .leading) {
                        Color.white
                        ZStack(alignment: .leading) {
                            ZStack(alignment: .trailing) {
                                Color.vipLinearGradient
                                Image(.vipSparkle)
                            }
                            .clipped()
                          
                        }
                        .frame(width: memberViewModel.valueProgressBar(data: data) * (UIScreen.screenWidth-64), height: 16)
                        .cornerRadius(20)
                        .clipped()
                        .padding(2)
                        CustomText(data.currentWater, textColor: data.currentWater == "0.00" ? .black : .white, font: .interBold(size: 10))
                            .padding(.leading, 5)
                    }
                    .frame(height: 20)
                    .cornerRadius(20)
                    .clipped()
                    
                    HStack(alignment: .top) {
                            (Text(mobileRelegationNeed.localizable)
                                .font(.interRegular(size: 14)) +
                            Text(" \(UserPreference.shared.getUserCurrencty())\(data.keepNeedBet) ")
                                .font(.interBold(size: 14)) +
                            Text(mobileTurnover.localizable)
                                .font(.interRegular(size: 14))
                             )
                            .lineLimit(nil)
                        .foregroundColor(.vipText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(minHeight: 35)
                            (Text(mobilePromotionNeed.localizable)
                                .font(.interRegular(size: 14)) +
                            Text(" \(UserPreference.shared.getUserCurrencty())\(data.riseNeedWater) ")
                                .font(.interBold(size: 14)) +
                            Text(mobileTurnover.localizable)
                                .font(.interRegular(size: 14))
                            )
                            .lineLimit(nil)
                        .foregroundColor(.vipText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(minHeight: 35)
                        }
                }
                .padding(Dimens.largePadding)
                .frame(width: UIScreen.screenWidth-32, height: 200)
                .background(
                    Image(.bankCardBgImg)
                        .resizable()
                        .scaledToFill()
                )
                .clipped()
                .cornerRadius(Dimens.largeCornerRadius)
                .padding(.horizontal, Dimens.largePadding)
            }
        }
    }
    
}

extension VIPView {
    @ViewBuilder
    var dailyReward: some View {
        VStack {
            if let data = memberViewModel.levelinfo {
                HStack {
                    CustomText("\(UserPreference.shared.getUserCurrencty())\((data.riseAward.isEmpty ? "0.00" : data.todayAward))",
                               font: .interBold(size: 24))
                    CustomText("(\(mobileDailyReward.localizable))", font: .interRegular(size: 12))
                    Spacer()
                    CustomButton(
                        title: mobileReceive.localizable,
                        width: 120,
                        height: 33,
                        radius: 20,
                        isDisabled: data.todayAwardFlag ? false : true) {
                            memberViewModel.requestReceiveAward(type: 1, level: memberViewModel.levelinfo?.level ?? 0) {
                                memberViewModel.getVipLevelInfo { res in
                                    if let data = res {
                                        let isRedDotVIP = memberViewModel.getLevelInfoWithShowtip(type: 0, data: data)
                                        let passwordStatus = UserDataManager.shared.getUserData()?.passwordStatus
                                        if isRedDotVIP || passwordStatus == 0 {
                                            self.isRedDotVIP = true
                                        } else {
                                            self.isRedDotVIP = false
                                        }
                                    }
                                }
                                memberViewModel.getUserMoneyData { _ in }
                                self.isRedDotVIP = memberViewModel.getLevelInfoWithShowtip(type: 0, data: data)
                            }
                        }
                }
                .padding(.horizontal, 20)
                .frame(height: 65)
                .background(Color.cardBg)
                .cornerRadius(Dimens.cornerRadius)
                .padding(.horizontal, Dimens.largePadding)
            }
        }
    }
}

extension VIPView {
    @ViewBuilder
    var levelTable: some View {
        VStack(spacing: 0) {
            if let data = memberViewModel.levelinfo {
                if let levelInfo = data.vipConfiguration?.configurations {
                    ScrollView(.horizontal) {
                        VStack(spacing: 0) {
                            HStack {
                                ForEach(0..<tableColumn.count, id: \.self) { i in
                                    CustomText(tableColumn[i].localizable, font: .interMedium(size: 12), align: .center)
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            .frame(width: 85 * CGFloat(tableColumn.count), height: 55)
                            .padding(.horizontal, 5)
                            .background(Color.zebra1)
                            ForEach(0..<levelInfo.count, id: \.self) { i in
                                HStack(spacing: 0) {
                                    let turnoverPromotion = checkVisibility(levelInfo[i].turnoverPromotionVisibility, levelInfo[i].turnoverPromotion)
                                    let flowRelegation = checkVisibility(levelInfo[i].flowRelegationVisibility, levelInfo[i].flowRelegation)
                                    let dailyRewards = checkVisibility(levelInfo[i].dailyRewardsVisibility, levelInfo[i].dailyRewards)
                                    let promotionRewards = checkVisibility(levelInfo[i].promotionRewardsVisibility, levelInfo[i].promotionRewards)
                                    
                                    CustomText(levelInfo[i].vipLevelName, font: .interMedium(size: 12))
                                        .frame(maxWidth: .infinity)
                                    CustomText(turnoverPromotion)
                                        .frame(maxWidth: .infinity)
                                    CustomText(flowRelegation)
                                        .frame(maxWidth: .infinity)
                                    CustomText(dailyRewards)
                                        .frame(maxWidth: .infinity)
                                    Group {
                                        if levelInfo[i].hasRiseFlag != nil, levelInfo[i].promotionRewardsVisibility == 1 {
                                            VStack(spacing: 0) {
                                                CustomText(promotionRewards)
                                                CustomButton(
                                                    title: "\(levelInfo[i].hasRiseFlag ?? 0 == 2 ? mobileReceive.localizable : mobileReceived.localizable)",
                                                    font: .interRegular(size: 10),
                                                    height: 20,
                                                    radius: 20,
                                                    isDisabled: levelInfo[i].hasRiseFlag ?? 0 == 1) {
                                                        memberViewModel.requestReceiveAward(type: 2, level: levelInfo[i].vipLevel ?? 0) {
                                                            memberViewModel.getVipLevelInfo { res in
                                                                if let data = res {
                                                                    let isRedDotVIP = memberViewModel.getLevelInfoWithShowtip(type: 0, data: data)
                                                                    let passwordStatus = UserDataManager.shared.getUserData()?.passwordStatus
                                                                    if isRedDotVIP || passwordStatus == 0 {
                                                                        self.isRedDotVIP = true
                                                                    } else {
                                                                        self.isRedDotVIP = false
                                                                    }
                                                                }
                                                            }
                                                            memberViewModel.getUserMoneyData { _ in }
                                                            memberViewModel.levelinfo?.vipConfiguration?.configurations?[i].claimingPromotionRewards = false
                                                            self.isRedDotVIP = memberViewModel.getLevelInfoWithShowtip(type: 2, data: data)
                                                        }
                                                    }
                                            }
                                        } else {
                                            CustomText(promotionRewards)
                                        }
                                    }
                                    .frame(minWidth: 60, maxWidth: .infinity)
                                }
                                .padding(.horizontal, 5)
                                .frame(height: 45)
                                .background(i % 2 == 1 ? Color.zebra1 : Color.zebra2)
                            }
                        }
                        .overlay(
                            RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                                .stroke(Color.textFieldBorder, lineWidth: 1)
                        )
                        .cornerRadius(Dimens.cornerRadius)
                        .padding(.horizontal, Dimens.largePadding)
                    }
                }
            }
        }
    }
    
    private func checkVisibility(_ visibility: Int, _ amount: Double) -> String {
        if visibility == 0 {
            return "-"
        } else {
            return Utilize.formatToCurrency(amount, withFractionZero: false)
        }
        
    }
}

extension VIPView {
    @ViewBuilder
    var rules: some View {
        VStack(alignment: .leading, spacing: Dimens.gaps) {
            CustomText(mobileRule.localizable, font: .interBold(size: 18))
            var contentText: AttributedString {
                let combinedNSAttributedString = NSMutableAttributedString()
                
                for nsAttrString in memberViewModel.vipDescription {
                    combinedNSAttributedString.append(nsAttrString)
                }
                
                var result = AttributedString(combinedNSAttributedString)
                result.foregroundColor = .commonText
                return result
            }
            Text(contentText)
                .lineSpacing(10)
                .font(.interRegular(size: 14))
                .foregroundColor(Color.commonText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Dimens.largePadding)
    }
}
